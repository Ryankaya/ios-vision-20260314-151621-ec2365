import CoreGraphics
import ImageIO
import Vision

final class VisionTextRecognitionService: TextRecognizing {
    func recognizeText(in image: CGImage, orientation: CGImagePropertyOrientation) async throws -> [RecognizedTextLine] {
        try await withCheckedThrowingContinuation { continuation in
            let request = VNRecognizeTextRequest { request, error in
                if let error {
                    continuation.resume(throwing: error)
                    return
                }

                let observations = (request.results as? [VNRecognizedTextObservation]) ?? []
                let lines = observations.compactMap { observation -> RecognizedTextLine? in
                    guard let candidate = observation.topCandidates(1).first else {
                        return nil
                    }
                    let trimmedText = candidate.string.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard trimmedText.isEmpty == false else {
                        return nil
                    }
                    return RecognizedTextLine(text: trimmedText, confidence: candidate.confidence)
                }

                continuation.resume(returning: lines)
            }

            request.recognitionLevel = .accurate
            request.usesLanguageCorrection = true
            request.recognitionLanguages = ["en-US"]

            let handler = VNImageRequestHandler(cgImage: image, orientation: orientation)

            do {
                try handler.perform([request])
            } catch {
                continuation.resume(throwing: error)
            }
        }
    }
}
