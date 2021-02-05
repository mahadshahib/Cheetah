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

// MARK: - ShortcodeMedia
class ShortcodeMedia: Codable {
    var edgeSidecarToChildren: EdgeSidecarToChildren?

    enum CodingKeys: String, CodingKey {
        case edgeSidecarToChildren = "edge_sidecar_to_children"

    }

    init(edgeSidecarToChildren: EdgeSidecarToChildren?) {
    
    
        self.edgeSidecarToChildren = edgeSidecarToChildren
  
    }
}













// MARK: - NodeOwner
class NodeOwner: Codable {
    var id: String?
    var isVerified: Bool?
    var profilePicURL: String?
    var username: String?

    enum CodingKeys: String, CodingKey {
        case id
        case isVerified = "is_verified"
        case profilePicURL = "profile_pic_url"
        case username
    }

    init(id: String?, isVerified: Bool?, profilePicURL: String?, username: String?) {
        self.id = id
        self.isVerified = isVerified
        self.profilePicURL = profilePicURL
        self.username = username
    }
}



// MARK: - EdgeSidecarToChildren
class EdgeSidecarToChildren: Codable {
    var edges: [EdgeSidecarToChildrenEdge]?

    init(edges: [EdgeSidecarToChildrenEdge]?) {
        self.edges = edges
    }
}

// MARK: - EdgeSidecarToChildrenEdge
class EdgeSidecarToChildrenEdge: Codable {
    var node: TentacledNode?

    init(node: TentacledNode?) {
        self.node = node
    }
}

// MARK: - TentacledNode
class TentacledNode: Codable {
    
    var displayURL: String?

    var videoURL: String?
   
    var isVideo: Bool?
    

    enum CodingKeys: String, CodingKey {
     
        case displayURL = "display_url"

    
        case videoURL = "video_url"
   
        case isVideo = "is_video"
      
    }

    init(displayURL: String?, videoURL: String?, isVideo: Bool?) {
      
        self.displayURL = displayURL
    
     
        self.videoURL = videoURL
      
        self.isVideo = isVideo
        
        
    }
}

// MARK: - Encode/decode helpers

class JSONNull: Codable, Hashable {

    public static func == (lhs: JSONNull, rhs: JSONNull) -> Bool {
        return true
    }

    public var hashValue: Int {
        return 0
    }

    public func hash(into hasher: inout Hasher) {
        // No-op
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
