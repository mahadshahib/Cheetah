// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let instagramResponse = try? newJSONDecoder().decode(InstagramResponse.self, from: jsonData)

import Foundation

// MARK: - InstagramResponse
class InstagramResponse: Codable {
    var items: [Item]?
  

    enum CodingKeys: String, CodingKey {
        case items
       
    }

    init(items: [Item]?) {
        self.items = items
        
    }
}

// MARK: - Item
class Item: Codable {
 
    var carouselMediaCount: Int?
    var carouselMedia: [CarouselMedia]?
    var mediaType: Int?
    var imageVersions2: ImageVersions2?
    var videoVersions: [VideoVersion]?


    enum CodingKeys: String, CodingKey {

        case carouselMediaCount = "carousel_media_count"
        case carouselMedia = "carousel_media"
        case mediaType = "media_type"
        case imageVersions2 = "image_versions2"
        case videoVersions = "video_versions"
        
    }

    init( carouselMediaCount: Int?, carouselMedia: [CarouselMedia]? , mediaType: Int?, imageVersions2: ImageVersions2?, videoVersions: [VideoVersion]?) {
  
        self.carouselMediaCount = carouselMediaCount
        self.carouselMedia = carouselMedia
        self.mediaType = mediaType
        self.imageVersions2 = imageVersions2
        self.videoVersions = videoVersions
       
    }
}
// MARK: - CarouselMedia
class CarouselMedia: Codable {
 
    var mediaType: Int?
    var imageVersions2: ImageVersions2?
    var videoVersions: [VideoVersion]?


    enum CodingKeys: String, CodingKey {
        case mediaType = "media_type"
        case imageVersions2 = "image_versions2"
        case videoVersions = "video_versions"
    }

    init(mediaType: Int?, imageVersions2: ImageVersions2?, videoVersions: [VideoVersion]?) {
        self.mediaType = mediaType
        self.imageVersions2 = imageVersions2
        self.videoVersions = videoVersions
     
    }
}


// MARK: - ImageVersions2
class ImageVersions2: Codable {
    var candidates: [Candidate]?

    init(candidates: [Candidate]?) {
        self.candidates = candidates
    }
}

// MARK: - Candidate
class Candidate: Codable {
    var width, height: Int?
    var url: String?

    init(width: Int?, height: Int?, url: String?) {
        self.width = width
        self.height = height
        self.url = url
    }
}



// MARK: - VideoVersion
class VideoVersion: Codable {
    var type, width, height: Int?
    var url: String?
    var id: String?

    init(type: Int?, width: Int?, height: Int?, url: String?, id: String?) {
        self.type = type
        self.width = width
        self.height = height
        self.url = url
        self.id = id
    }
}
/////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////////
// MARK: - InstagramModel For diffrent jsonModel
class InstagramModel: Codable {
    var graphql: Graphql?

    init(graphql: Graphql?) {
        self.graphql = graphql
    }
}

// MARK: - Graphql
class Graphql: Codable {
    var shortcodeMedia: ShortcodeMedia?

    enum CodingKeys: String, CodingKey {
        case shortcodeMedia = "shortcode_media"
    }

    init(shortcodeMedia: ShortcodeMedia?) {
        self.shortcodeMedia = shortcodeMedia
    }
}

// MARK: - Edge
class Edge: Codable {
    var node: ShortcodeMedia?

    init(node: ShortcodeMedia?) {
        self.node = node
    }
}

// MARK: - EdgeSidecarToChildren
class EdgeSidecarToChildren: Codable {
    var edges: [Edge]?

    init(edges: [Edge]?) {
        self.edges = edges
    }
}

// MARK: - ShortcodeMedia
class ShortcodeMedia: Codable {
    var displayURL: String?
    var videoURL: String?
    var edgeSidecarToChildren: EdgeSidecarToChildren?

    enum CodingKeys: String, CodingKey {
        case displayURL = "display_url"
        case videoURL = "video_url"

        case edgeSidecarToChildren = "edge_sidecar_to_children"
    }

    init(displayURL: String?, videoURL: String?, edgeSidecarToChildren: EdgeSidecarToChildren?) {
        self.displayURL = displayURL
        self.videoURL = videoURL
        self.edgeSidecarToChildren = edgeSidecarToChildren
    }
}
