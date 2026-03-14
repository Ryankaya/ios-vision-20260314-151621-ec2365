import PhotosUI
import SwiftUI
import UIKit

struct ContentView: View {
    @StateObject private var viewModel: TextRecognitionViewModel
    @State private var selectedPickerItem: PhotosPickerItem?

    init(viewModel: TextRecognitionViewModel) {
        _viewModel = StateObject(wrappedValue: viewModel)
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    pickerCard
                    selectedImageCard
                    resultsCard
                    feedbackBanners
                }
                .padding()
            }
            .navigationTitle("Vision Text Lab")
        }
    }

    private var pickerCard: some View {
        card(title: "Input") {
            VStack(alignment: .leading, spacing: 12) {
                Text("Pick a photo to run on-device text recognition using Vision.")
                    .foregroundStyle(.secondary)

                PhotosPicker(selection: $selectedPickerItem, matching: .images, photoLibrary: .shared()) {
                    Label("Choose Photo", systemImage: "photo")
                        .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .onChange(of: selectedPickerItem) { _, newItem in
                    guard let newItem else {
                        return
                    }

                    Task {
                        do {
                            let data = try await newItem.loadTransferable(type: Data.self)
                            await viewModel.processSelectedImageData(data)
                        } catch {
                            viewModel.handlePickerLoadingError(error)
                        }
                    }
                }

                Button("Reset") {
                    selectedPickerItem = nil
                    viewModel.reset()
                }
                .buttonStyle(.bordered)
            }
        }
    }

    @ViewBuilder
    private var selectedImageCard: some View {
        if let selectedImage = viewModel.selectedImage {
            card(title: "Selected Photo") {
                Image(uiImage: selectedImage)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: .infinity)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
            }
        }
    }

    private var resultsCard: some View {
        card(title: "Recognized Text") {
            VStack(alignment: .leading, spacing: 12) {
                if viewModel.isRecognizing {
                    ProgressView("Recognizing text...")
                        .frame(maxWidth: .infinity, alignment: .leading)
                }

                if viewModel.recognizedLines.isEmpty, viewModel.isRecognizing == false {
                    Text("No results yet.")
                        .foregroundStyle(.secondary)
                } else {
                    ForEach(viewModel.recognizedLines) { line in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(line.text)
                                .font(.body)
                            Text("Confidence: \(line.confidence.formatted(.percent.precision(.fractionLength(0))))")
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .padding(10)
                        .background(Color(uiColor: .secondarySystemBackground))
                        .clipShape(RoundedRectangle(cornerRadius: 10))
                    }

                    Button("Copy All Text") {
                        UIPasteboard.general.string = viewModel.recognizedLines.map(\.text).joined(separator: "\n")
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
    }

    @ViewBuilder
    private var feedbackBanners: some View {
        if let statusMessage = viewModel.statusMessage {
            StatusBanner(message: statusMessage, style: .success)
        }

        if let errorMessage = viewModel.errorMessage {
            StatusBanner(message: errorMessage, style: .error)
        }
    }

    private func card<Content: View>(title: String, @ViewBuilder content: () -> Content) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text(title)
                .font(.headline)
            content()
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(16)
        .background(Color(uiColor: .systemBackground))
        .clipShape(RoundedRectangle(cornerRadius: 14))
        .overlay(
            RoundedRectangle(cornerRadius: 14)
                .stroke(Color.secondary.opacity(0.2), lineWidth: 1)
        )
    }
}

private struct StatusBanner: View {
    enum Style {
        case success
        case error

        var tint: Color {
            switch self {
            case .success:
                return .green
            case .error:
                return .red
            }
        }
    }

    let message: String
    let style: Style

    var body: some View {
        Text(message)
            .font(.subheadline)
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(12)
            .background(style.tint.opacity(0.12))
            .foregroundStyle(style.tint)
            .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}
