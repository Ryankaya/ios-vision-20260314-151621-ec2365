import Foundation

enum TextRecognitionError: LocalizedError {
    case invalidImage

    var errorDescription: String? {
        switch self {
        case .invalidImage:
            return "Could not load a valid image for text recognition."
        }
    }
}
