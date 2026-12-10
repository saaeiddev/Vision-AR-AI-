Warning: truncated output (original token count: 8346)
Total output lines: 672

import AVFoundation
import ARKit
import PhotosUI
import SceneKit
import SwiftUI

private enum AppTab: Hashable {
    case scanner, image, ask, history, settings
}

struct RootView: View {
    @EnvironmentObject private var model: AppModel
    @State private var selection: AppTab = .scanner

    var body: some View {
        TabView(selection: $selection) {
            ScannerView()
                .tag(AppTab.scanner)
                .tabItem { Label(Copy.text("scan", fa: model.isPersian), systemImage: "viewfinder") }
            ImageAnalysisView()
                .tag(AppTab.image)
                .tabItem { Label(Copy.text("image", fa: model.isPersian), systemImage: "photo") }
            AskView()
                .tag(AppTab.ask)
                .tabItem { Label(Copy.text("nav-ask", fa: model.isPersian), systemImage: "sparkles") }
            HistoryView()
                .tag(AppTab.history)
                .tabItem { Label(Copy.text("history", fa: model.isPersian), systemImage: "clock.arrow.circlepath") }
            SettingsView()
                .tag(AppTab.settings)
                .tabItem { Label(Copy.text("settings", fa: model.isPersian), systemImage: "slider.horizontal.3") }
        }
        .tint(Theme.mint)
        .toolbarBackground(.visible, for: .tabBar)
        .toolbarBackground(Theme.background, for: .tabBar)
    }
}

struct ScannerView: View {
    @EnvironmentObject private var model: AppModel
    @StateObject private var scanner = CameraScanner()
    @State private var selectedRegion: CameraSelection?

    var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            CameraPreview(scanner: scanner, markerTitle: model.isPersian ? "نقطهٔ انتخاب‌شده" : "Selected point") { point, image in
                let region = NormalizedRegion.around(x: point.x, y: point.y)
                selectedRegion = CameraSelection(image: image, region: region)
            }
            .ignoresSafeArea()

            L…7346 tokens truncated…frame(maxWidth: .infinity, alignment: .leading).background(Theme.card, in: RoundedRectangle(cornerRadius: 18))
    }
}

private struct ErrorCard: View {
    let message: String
    var body: some View {
        Label(message, systemImage: "exclamationmark.triangle.fill")
            .font(.system(size: 12)).foregroundStyle(Theme.amber)
            .padding(14).frame(maxWidth: .infinity, alignment: .leading)
            .background(Theme.amber.opacity(0.09), in: RoundedRectangle(cornerRadius: 14))
    }
}

private enum Theme {
    static let background = Color(red: 0.035, green: 0.055, blue: 0.061)
    static let card = Color(red: 0.075, green: 0.102, blue: 0.110)
    static let surface = Color(red: 0.097, green: 0.126, blue: 0.132)
    static let stroke = Color.white.opacity(0.1)
    static let mint = Color(red: 0.38, green: 0.88, blue: 0.68)
    static let amber = Color(red: 0.93, green: 0.73, blue: 0.39)
    static let secondaryText = Color(red: 0.67, green: 0.74, blue: 0.74)
    static let tertiaryText = Color(red: 0.48, green: 0.56, blue: 0.57)
}

private struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 14, weight: .semibold))
            .foregroundStyle(Color(red: 0.025, green: 0.09, blue: 0.063))
            .background(Theme.mint.opacity(configuration.isPressed ? 0.75 : 1), in: RoundedRectangle(cornerRadius: 15))
            .scaleEffect(configuration.isPressed ? 0.985 : 1)
    }
}

private struct SecondaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .font(.system(size: 13, weight: .semibold))
            .foregroundStyle(.white.opacity(0.92))
            .background(Theme.surface.opacity(configuration.isPressed ? 0.8 : 1), in: RoundedRectangle(cornerRadius: 15))
            .overlay(RoundedRectangle(cornerRadius: 15).stroke(Theme.stroke, lineWidth: 1))
    }
}
