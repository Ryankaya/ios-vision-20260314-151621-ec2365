# Vision Text Lab (`ios-vision-20260314-151621-ec2365`)

A minimal, runnable SwiftUI iOS app that demonstrates **Vision** text recognition in an MVVM architecture.

## Feature Demonstrated
- Uses `VNRecognizeTextRequest` to detect text from a user-selected photo.
- Uses `VNImageRequestHandler` to run requests with proper image orientation.
- Surfaces recognized lines and confidence scores in a SwiftUI UI.

## Architecture (MVVM)
- `Models`: `RecognizedTextLine`
- `Services`: `VisionTextRecognitionService` behind `TextRecognizing` protocol
- `ViewModels`: `TextRecognitionViewModel` (state + orchestration)
- `Views`: `ContentView`, `StatusBanner`

## Apple Documentation Used
- https://developer.apple.com/documentation/vision
- https://developer.apple.com/documentation/vision/vnrecognizetextrequest
- https://developer.apple.com/documentation/vision/vnimagerequesthandler

## Run
1. Generate project files:
   ```bash
   xcodegen generate
   ```
2. Open `VisionTextLab.xcodeproj` in Xcode and run on an iOS simulator/device.

## Notes
- Text recognition runs on-device via Apple Vision APIs.
- The demo intentionally keeps state and business logic in the view model and service layer.
