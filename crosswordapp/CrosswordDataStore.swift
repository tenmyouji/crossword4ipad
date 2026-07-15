import Foundation

/// Describes where the app's crossword data is published.
///
/// The word list and seed puzzles live in the `tenmyouji/crossword-data`
/// repository so they can be edited without shipping a new app build. See that
/// repo's README for the file formats.
enum CrosswordDataSource {
    static let repository = "tenmyouji/crossword-data"
    static let branch = "main"
    static let entriesFile = "crossword_entries.json"
    static let seedPuzzlesFile = "crossword_seed_puzzles.json"

    static func rawURL(for file: String) -> URL? {
        URL(string: "https://raw.githubusercontent.com/\(repository)/\(branch)/\(file)")
    }
}

/// Single source of truth for the puzzle word list and seed puzzles.
///
/// Data is served from `crossword-data` at runtime and cached on device. On
/// launch the store reads the most recent copy it has synchronously (downloaded
/// cache, else the files bundled in the app, else a small built-in fallback) so
/// puzzle generation never blocks on the network, then refreshes from the
/// remote source in the background. Freshly downloaded data is used the next
/// time a puzzle is generated.
final class CrosswordDataStore {
    static let shared = CrosswordDataStore()

    private let lock = NSLock()
    private var cachedEntries: [CrosswordEntry]
    private var cachedDictionary: CrosswordDictionary
    private var cachedSeedPuzzles: [CrosswordSeedPuzzle]

    private let session: URLSession

    private init() {
        let entries = Self.loadCachedEntries() ?? CrosswordDictionary.loadBundledEntries()
        let seeds = Self.loadCachedSeeds() ?? CrosswordSeedLibrary.loadBundledSeeds()

        cachedEntries = entries
        cachedDictionary = CrosswordDictionary(entries: entries)
        cachedSeedPuzzles = seeds

        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = 15
        configuration.waitsForConnectivity = false
        session = URLSession(configuration: configuration)
    }

    /// The current word/clue dictionary. Thread-safe.
    var dictionary: CrosswordDictionary {
        lock.lock()
        defer { lock.unlock() }
        return cachedDictionary
    }

    /// The current seed puzzles. Thread-safe.
    var seedPuzzles: [CrosswordSeedPuzzle] {
        lock.lock()
        defer { lock.unlock() }
        return cachedSeedPuzzles
    }

    /// Downloads the latest data from `crossword-data` and, when it decodes
    /// successfully, updates the in-memory copy and the on-device cache. Any
    /// failure leaves the current data untouched.
    func refresh() async {
        async let entriesUpdate: Void = refreshEntries()
        async let seedsUpdate: Void = refreshSeedPuzzles()
        _ = await (entriesUpdate, seedsUpdate)
    }

    private func refreshEntries() async {
        guard let url = CrosswordDataSource.rawURL(for: CrosswordDataSource.entriesFile),
              let data = try? await session.data(from: url).0,
              let entries = try? JSONDecoder().decode([CrosswordEntry].self, from: data),
              !entries.isEmpty else {
            return
        }

        let dictionary = CrosswordDictionary(entries: entries)
        lock.lock()
        cachedEntries = entries
        cachedDictionary = dictionary
        lock.unlock()

        Self.writeCache(data, fileName: CrosswordDataSource.entriesFile)
    }

    private func refreshSeedPuzzles() async {
        guard let url = CrosswordDataSource.rawURL(for: CrosswordDataSource.seedPuzzlesFile),
              let data = try? await session.data(from: url).0,
              let seeds = try? JSONDecoder().decode([CrosswordSeedPuzzle].self, from: data),
              !seeds.isEmpty else {
            return
        }

        lock.lock()
        cachedSeedPuzzles = seeds
        lock.unlock()

        Self.writeCache(data, fileName: CrosswordDataSource.seedPuzzlesFile)
    }

    // MARK: - On-device cache

    private static func loadCachedEntries() -> [CrosswordEntry]? {
        guard let url = cacheURL(for: CrosswordDataSource.entriesFile),
              let data = try? Data(contentsOf: url),
              let entries = try? JSONDecoder().decode([CrosswordEntry].self, from: data),
              !entries.isEmpty else {
            return nil
        }

        return entries
    }

    private static func loadCachedSeeds() -> [CrosswordSeedPuzzle]? {
        guard let url = cacheURL(for: CrosswordDataSource.seedPuzzlesFile),
              let data = try? Data(contentsOf: url),
              let seeds = try? JSONDecoder().decode([CrosswordSeedPuzzle].self, from: data),
              !seeds.isEmpty else {
            return nil
        }

        return seeds
    }

    private static func writeCache(_ data: Data, fileName: String) {
        guard let directory = cacheDirectory else { return }

        try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
        try? data.write(to: directory.appendingPathComponent(fileName), options: .atomic)
    }

    private static func cacheURL(for fileName: String) -> URL? {
        cacheDirectory?.appendingPathComponent(fileName)
    }

    private static var cacheDirectory: URL? {
        FileManager.default
            .urls(for: .cachesDirectory, in: .userDomainMask)
            .first?
            .appendingPathComponent("crossword-data", isDirectory: true)
    }
}
