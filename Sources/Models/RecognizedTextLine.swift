import Foundation

struct RecognizedTextLine: Identifiable, Equatable {
    let id = UUID()
    let text: String
    let confidence: Float
}
