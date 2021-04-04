// This file was generated from JSON Schema using quicktype, do not modify it directly.
// To parse the JSON, add this file to your project and do:
//
//   let instagramModel = try? newJSONDecoder().decode(InstagramModel.self, from: jsonData)

import Foundation

// MARK: - InstagramModel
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
