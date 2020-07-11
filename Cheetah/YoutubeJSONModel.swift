// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
  

import Foundation

// MARK: - Welcome
struct YoutubeJSONModel: Codable {
    let vcodec, formatNote: String
    let duration: Int
    let channelID: String
    let seasonNumber: JSONNull?
    let thumbnail: String
    let requestedSubtitles: JSONNull?
    let viewCount: Int
    let categories: JSONNull?
    let abr: Int
    let chapters, license, playlistIndex: JSONNull?
    let url: String
    let artist, playlist, album, playerURL: JSONNull?
    let channelURL: String
    let uploaderID, format: String
    let uploaderURL: String
    let endTime: JSONNull?
    let extractor: String
    let ext: EXT
    let releaseDate, episodeNumber: JSONNull?
    let extractorKey: String
    let httpHeaders: HTTPHeaders
    let displayID: String
    let tags: [String]
    let title: String
    let automaticCaptions: AutomaticCaptions
    let averageRating: Double
    let formatID, uploader: String
    let isLive: JSONNull?
    let ageLimit: Int
    let id: String
    let track: JSONNull?
    let welcomeProtocol: ProtocolEnum
    let subtitles: AutomaticCaptions
    let welcomeDescription: String
    let acodec: Acodec
    let thumbnails: [Thumbnail]
    let altTitle: JSONNull?
    let asr: Int
    let annotations: JSONNull?
    let fps: Int
    let creator, filesize: JSONNull?
    let width: Int
    let webpageURL: String
    let height: Int
    let tbr: Double
    let series: JSONNull?
    let formats: [Format]
    let releaseYear, likeCount, dislikeCount: JSONNull?
    let webpageURLBasename: String
    let startTime: JSONNull?
    let uploadDate: String

    enum CodingKeys: String, CodingKey {
        case vcodec
        case formatNote = "format_note"
        case duration
        case channelID = "channel_id"
        case seasonNumber = "season_number"
        case thumbnail
        case requestedSubtitles = "requested_subtitles"
        case viewCount = "view_count"
        case categories, abr, chapters, license
        case playlistIndex = "playlist_index"
        case url, artist, playlist, album
        case playerURL = "player_url"
        case channelURL = "channel_url"
        case uploaderID = "uploader_id"
        case format
        case uploaderURL = "uploader_url"
        case endTime = "end_time"
        case extractor, ext
        case releaseDate = "release_date"
        case episodeNumber = "episode_number"
        case extractorKey = "extractor_key"
        case httpHeaders = "http_headers"
        case displayID = "display_id"
        case tags, title
        case automaticCaptions = "automatic_captions"
        case averageRating = "average_rating"
        case formatID = "format_id"
        case uploader
        case isLive = "is_live"
        case ageLimit = "age_limit"
        case id, track
        case welcomeProtocol = "protocol"
        case subtitles
        case welcomeDescription = "description"
        case acodec, thumbnails
        case altTitle = "alt_title"
        case asr, annotations, fps, creator, filesize, width
        case webpageURL = "webpage_url"
        case height, tbr, series, formats
        case releaseYear = "release_year"
        case likeCount = "like_count"
        case dislikeCount = "dislike_count"
        case webpageURLBasename = "webpage_url_basename"
        case startTime = "start_time"
        case uploadDate = "upload_date"
    }
}

enum Acodec: String, Codable {
    case mp4A402 = "mp4a.40.2"
    case none = "none"
    case opus = "opus"
}

// MARK: - AutomaticCaptions
struct AutomaticCaptions: Codable {
}

enum EXT: String, Codable {
    case m4A = "m4a"
    case mp4 = "mp4"
    case webm = "webm"
}

// MARK: - Format
struct Format: Codable {
    let playerURL: JSONNull?
    let formatID, formatNote: String
    let height, fps: Int?
    let format: String
    let filesize: Int64?
    let abr: Int?
    let downloaderOptions: DownloaderOptions?
    let width: Int?
    let acodec: Acodec
    let url: String
    let httpHeaders: HTTPHeaders
    let vcodec: String
    let formatProtocol: ProtocolEnum
    let asr: Int?
    let ext: EXT
    let tbr: Double
    let container: String?

    enum CodingKeys: String, CodingKey {
        case playerURL = "player_url"
        case formatID = "format_id"
        case formatNote = "format_note"
        case height, fps, format, filesize, abr
        case downloaderOptions = "downloader_options"
        case width, acodec, url
        case httpHeaders = "http_headers"
        case vcodec
        case formatProtocol = "protocol"
        case asr, ext, tbr, container
    }
}

// MARK: - DownloaderOptions
struct DownloaderOptions: Codable {
    let httpChunkSize: Int

    enum CodingKeys: String, CodingKey {
        case httpChunkSize = "http_chunk_size"
    }
}

enum ProtocolEnum: String, Codable {
    case https = "https"
}

// MARK: - HTTPHeaders
struct HTTPHeaders: Codable {
    let accept: Accept
    let userAgent: String
    let acceptLanguage: AcceptLanguage
    let acceptEncoding: AcceptEncoding
    let acceptCharset: AcceptCharset

    enum CodingKeys: String, CodingKey {
        case accept = "Accept"
        case userAgent = "User-Agent"
        case acceptLanguage = "Accept-Language"
        case acceptEncoding = "Accept-Encoding"
        case acceptCharset = "Accept-Charset"
    }
}

enum Accept: String, Codable {
    case textHTMLApplicationXHTMLXMLApplicationXMLQ09Q08 = "text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8"
}

enum AcceptCharset: String, Codable {
    case iso88591UTF8Q07Q07 = "ISO-8859-1,utf-8;q=0.7,*;q=0.7"
}

enum AcceptEncoding: String, Codable {
    case gzipDeflate = "gzip, deflate"
}

enum AcceptLanguage: String, Codable {
    case enUsEnQ05 = "en-us,en;q=0.5"
}

// MARK: - Thumbnail
struct Thumbnail: Codable {
    let id: String
    let url: String
}

// MARK: - Encode/decode helpers

class JSONNull: Codable, Hashable {

    public static func == (lhs: JSONNull, rhs: JSONNull) -> Bool {
        return true
    }

    public var hashValue: Int {
        return 0
    }

    public init() {}

    public required init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if !container.decodeNil() {
            throw DecodingError.typeMismatch(JSONNull.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Wrong type for JSONNull"))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encodeNil()
    }
}
