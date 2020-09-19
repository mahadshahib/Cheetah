// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let youTube = try? newJSONDecoder().decode(YouTube.self, from: jsonData)

import Foundation

// MARK: - YouTube
class YouTube: Codable {
    let title: String?
    let formats: [Format]?

    init(title: String?, formats: [Format]?) {
        self.title = title
        self.formats = formats
    }
}

// MARK: - Format
class Format: Codable {
    let filesize: Int64?
    let formatNote: String?
    let url: String?
    let format: String?
    let ext: String?

    enum CodingKeys: String, CodingKey {
        case filesize
        case formatNote = "format_note"
        case url, format , ext
    }

    init(filesize: Int64?, formatNote: String?, url: String?, format: String?, ext: String?) {
        self.filesize = filesize
        self.formatNote = formatNote
        self.url = url
        self.format = format
        self.ext = ext
    }
}
