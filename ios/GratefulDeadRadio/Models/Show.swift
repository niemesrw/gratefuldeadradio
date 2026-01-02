import Foundation

struct Show: Identifiable, Codable {
    let identifier: String
    let title: String
    let date: String
    let venue: String
    let location: String
    let taper: String?
    let source: String?
    var tracks: [Track]

    var id: String { identifier }

    var formattedDate: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd"
        if let date = formatter.date(from: String(date.prefix(10))) {
            formatter.dateStyle = .long
            return formatter.string(from: date)
        }
        return date
    }
}

struct Track: Identifiable, Codable {
    let name: String
    let title: String
    let format: String
    let length: String

    var id: String { name }

    var durationSeconds: Double {
        Double(length) ?? 0
    }
}

struct ArchiveSearchResult: Codable {
    let response: ArchiveResponse
}

struct ArchiveResponse: Codable {
    let numFound: Int
    let docs: [ArchiveItem]
}

struct ArchiveItem: Codable, Identifiable {
    let identifier: String
    let title: String?
    let date: String?
    let coverage: String?
    let venue: String?
    let avgRating: Double?

    var id: String { identifier }

    enum CodingKeys: String, CodingKey {
        case identifier, title, date, coverage, venue
        case avgRating = "avg_rating"
    }
}

struct ArchiveMetadata: Codable {
    let metadata: MetadataInfo
    let files: [ArchiveFile]
}

struct MetadataInfo: Codable {
    let identifier: String
    let title: String?
    let date: String?
    let venue: String?
    let coverage: String?
    let taper: String?
    let source: String?
}

struct ArchiveFile: Codable {
    let name: String
    let title: String?
    let format: String?
    let length: String?
    let source: String?
}
