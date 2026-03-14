import SwiftUI
import UIKit

@MainActor
final class TextRecognitionViewModel: ObservableObject {
    @Published private(set) var selectedImage: UIImage?
    @Published private(set) var recognizedLines: [RecognizedTextLine] = []
    @Published private(set) var isRecognizing = false
    @Published var errorMessage: String?
    @Published var statusMessage: String?

    private let textRecognizer: TextRecognizing

    init(textRecognizer: TextRecognizing) {
        self.textRecognizer = textRecognizer
    }

    func processSelectedImageData(_ data: Data?) async {
        clearMessages()

        guard let data, let image = UIImage(data: data), let cgImage = image.cgImage else {
            errorMessage = TextRecognitionError.invalidImage.localizedDescription
            selectedImage = nil
            recognizedLines = []
            return
        }

        selectedImage = image
        recognizedLines = []

        await recognizeText(in: cgImage, orientation: image.imageOrientation.cgImagePropertyOrientation)
    }

    func handlePickerLoadingError(_ error: Error) {
        clearMessages()
        errorMessage = "Failed to load selected photo: \(error.localizedDescription)"
    }

    func reset() {
        selectedImage = nil
        recognizedLines = []
        isRecognizing = false
        clearMessages()
    }

    private func recognizeText(in cgImage: CGImage, orientation: CGImagePropertyOrientation) async {
        isRecognizing = true
        defer { isRecognizing = false }

        do {
            let lines = try await textRecognizer.recognizeText(in: cgImage, orientation: orientation)
            recognizedLines = lines
            statusMessage = lines.isEmpty ? "No text detected in the selected photo." : "Detected \(lines.count) text line(s)."
        } catch {
            errorMessage = "Text recognition failed: \(error.localizedDescription)"
        }
    }

    private func clearMessages() {
        errorMessage = nil
        statusMessage = nil
    }
}

private extension UIImage.Orientation {
    var cgImagePropertyOrientation: CGImagePropertyOrientation {
        switch self {
        case .up:
            return .up
        case .down:
            return .down
        case .left:
            return .left
        case .right:
            return .right
        case .upMirrored:
            return .upMirrored
        case .downMirrored:
            return .downMirrored
        case .leftMirrored:
            return .leftMirrored
        case .rightMirrored:
            return .rightMirrored
        @unknown default:
            return .up
        }
    }
}
