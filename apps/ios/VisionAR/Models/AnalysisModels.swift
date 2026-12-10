import Foundation

struct NormalizedRegion: Codable, Equatable {
    var x: Double
    var y: Double
    var width: Double
    var height: Double

    static func around(x: Double, y: Double, radius: Double = 0.18) -> Self {
        let left = max(0, min(1, x - radius))
        let top = max(0, min(1, y - radius))
        let right = max(left + 0.02, min(1, x + radius))
        let bottom = max(top + 0.02, min(1, y + radius))
        return .init(x: left, y: top, width: right - left, height: bottom - top)
    }
}

struct NormalizedBoundingBox: Codable, Equatable {
    let x: Double
    let y: Double
    let width: Double
    let height: Double
}

struct MainObject: Codable, Equatable {
    let name: String
    let category: String
    let confidenceScore: Double
    let visibleEvidence: String
    let inferenceStatus: String
}

struct ComponentAnalysis: Codable, Identifiable, Equatable {
    let componentId: String
    let componentName: String
    let componentDescription: String
    let componentFunction: String
    let normalizedBoundingBox: NormalizedBoundingBox?
    let segmentationReference: String?
    let confidenceScore: Double
    let visibleEvidence: String
    let inferenceStatus: String
    let trackingStatus: String
    let additionalInformation: [String]
    let uncertaintyNotes: String

    var id: String { componentId }
}

struct AnalysisResponse: Codable, Equatable {
    let sceneSummary: String
    let mainObject: MainObject
    let detectedComponents: [ComponentAnalysis]
    let uncertaintyNotes: [String]
    let requestId: String?
}

struct AnswerResponse: Codable, Equatable {
    let answer: String
    let visibleEvidence: String
    let inferenceStatus: String
    let uncertaintyNotes: [String]
    let requestId: String?
}

struct ScanRecord: Codable, Identifiable {
    let id: String
    let objectName: String
    let summary: String
    let confidence: Double
    let date: Date

    init(analysis: AnalysisResponse) {
        id = UUID().uuidString
        objectName = analysis.mainObject.name
        summary = analysis.sceneSummary
        confidence = analysis.mainObject.confidenceScore
        date = Date()
    }
}

struct ImageAnalysisRequest: Encodable {
    let imageData: String
    let mimeType: String
    let language: String
    let region: NormalizedRegion?
}

struct AskQuestionRequest: Encodable {
    let question: String
    let context: String
    let language: String
    let imageData: String?
    let mimeType: String?
}
