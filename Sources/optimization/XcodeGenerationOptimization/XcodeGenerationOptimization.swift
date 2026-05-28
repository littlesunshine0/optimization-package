import Foundation

public enum XcodeGenerationOptimization {
    public static let packageName = "XcodeGenerationOptimization"
    public static let role = "optimization"
}

public struct XcodeGenerationOptimizationSuggestion: Codable, Hashable, Sendable, Identifiable {
    public let id: String
    public let summary: String
    public let expectedImpact: String

    public init(id: String, summary: String, expectedImpact: String) {
        self.id = id
        self.summary = summary
        self.expectedImpact = expectedImpact
    }
}
