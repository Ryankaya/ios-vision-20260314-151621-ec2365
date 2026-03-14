import CoreGraphics
import ImageIO

protocol TextRecognizing {
    func recognizeText(in image: CGImage, orientation: CGImagePropertyOrientation) async throws -> [RecognizedTextLine]
}
