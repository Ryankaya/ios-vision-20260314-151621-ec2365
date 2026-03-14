import SwiftUI

@main
struct VisionTextLabApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView(
                viewModel: TextRecognitionViewModel(
                    textRecognizer: VisionTextRecognitionService()
                )
            )
        }
    }
}
