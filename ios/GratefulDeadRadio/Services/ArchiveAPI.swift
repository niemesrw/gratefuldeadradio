import Foundation

class ArchiveAPI {
    static let shared = ArchiveAPI()
    private let baseURL = "https://archive.org"

    private init() {}

    func searchShows(yearStart: Int, yearEnd: Int, rows: Int = 20, start: Int = 0) async throws -> (items: [ArchiveItem], total: Int) {
        let dateQuery = "date:[\(yearStart)-01-01 TO \(yearEnd)-12-31]"
        let query = "collection:GratefulDead AND \(dateQuery) AND mediatype:etree"

        var components = URLComponents(string: "\(baseURL)/advancedsearch.php")!
        components.queryItems = [
            URLQueryItem(name: "q", value: query),
            URLQueryItem(name: "output", value: "json"),
            URLQueryItem(name: "rows", value: String(rows)),
            URLQueryItem(name: "start", value: String(start)),
            URLQueryItem(name: "fl", value: "identifier,title,date,coverage,venue,avg_rating"),
            URLQueryItem(name: "sort", value: "downloads desc")
        ]

        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let result = try JSONDecoder().decode(ArchiveSearchResult.self, from: data)

        return (result.response.docs, result.response.numFound)
    }

    func getShowMetadata(identifier: String) async throws -> Show {
        let url = URL(string: "\(baseURL)/metadata/\(identifier)")!
        let (data, _) = try await URLSession.shared.data(from: url)
        let metadata = try JSONDecoder().decode(ArchiveMetadata.self, from: data)

        let tracks = metadata.files
            .filter { $0.format == "VBR MP3" && $0.source == "derivative" && $0.name.hasSuffix(".mp3") }
            .map { Track(
                name: $0.name,
                title: $0.title ?? cleanTrackName($0.name),
                format: $0.format ?? "MP3",
                length: $0.length ?? "0"
            )}
            .sorted { extractTrackNumber($0.name) < extractTrackNumber($1.name) }

        return Show(
            identifier: identifier,
            title: metadata.metadata.title ?? "Unknown Show",
            date: metadata.metadata.date ?? "",
            venue: metadata.metadata.venue ?? "Unknown Venue",
            location: metadata.metadata.coverage ?? "Unknown Location",
            taper: metadata.metadata.taper,
            source: metadata.metadata.source,
            tracks: tracks
        )
    }

    func getRandomShow(yearStart: Int, yearEnd: Int) async throws -> Show {
        let (_, total) = try await searchShows(yearStart: yearStart, yearEnd: yearEnd, rows: 1)

        guard total > 0 else {
            throw NSError(domain: "ArchiveAPI", code: 404, userInfo: [NSLocalizedDescriptionKey: "No shows found"])
        }

        let randomOffset = Int.random(in: 0..<min(total, 5000))
        let (items, _) = try await searchShows(yearStart: yearStart, yearEnd: yearEnd, rows: 1, start: randomOffset)

        guard let item = items.first else {
            throw NSError(domain: "ArchiveAPI", code: 404, userInfo: [NSLocalizedDescriptionKey: "Failed to fetch show"])
        }

        return try await getShowMetadata(identifier: item.identifier)
    }

    func getStreamURL(identifier: String, filename: String) -> URL {
        let encoded = filename.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? filename
        return URL(string: "\(baseURL)/download/\(identifier)/\(encoded)")!
    }

    private func cleanTrackName(_ filename: String) -> String {
        var name = filename
            .replacingOccurrences(of: ".mp3", with: "", options: .caseInsensitive)
            .replacingOccurrences(of: "_", with: " ")
            .replacingOccurrences(of: "-", with: " ")

        // Remove common prefixes like "gd77-05-08" or "d1t01"
        if let range = name.range(of: #"^(gd)?\d{2,4}-?\d{2}-?\d{2}\.?"#, options: .regularExpression) {
            name.removeSubrange(range)
        }
        if let range = name.range(of: #"^d\d+t\d+\.?"#, options: .regularExpression) {
            name.removeSubrange(range)
        }

        return name.trimmingCharacters(in: .whitespaces).isEmpty ? "Unknown Track" : name.trimmingCharacters(in: .whitespaces)
    }

    private func extractTrackNumber(_ filename: String) -> Int {
        if let match = filename.range(of: #"t(\d+)"#, options: .regularExpression) {
            let numStr = filename[match].dropFirst()
            return Int(numStr) ?? 0
        }
        return 0
    }
}
