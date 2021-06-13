public struct Units {
  
  public let bytes: Int64
  
  public var kilobytes: Double {
    return Double(bytes) / 1_000
  }
  
  public var megabytes: Double {
    return kilobytes / 1_000
  }
  
  public var gigabytes: Double {
    return megabytes / 1_000
  }
  
  public init(bytes: Int64) {
    self.bytes = bytes
  }
  
  public func getReadableUnit() -> String {
    
    switch bytes {
    case 0..<1_000:
      return "\(bytes) bytes"
    case 1_000..<(1_024 * 1_000):
      return "\(String(format: "%.2f", kilobytes)) KB"
    case 1_000..<(1_000 * 1_000 * 1_000):
      return "\(String(format: "%.2f", megabytes)) MB"
    case (1_000 * 1_000 * 1_000)...Int64.max:
      return "\(String(format: "%.2f", gigabytes)) GB"
    default:
      return "\(bytes) bytes"
    }
  }
}


