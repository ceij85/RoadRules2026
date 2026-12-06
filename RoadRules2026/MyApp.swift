import SwiftUI

@main
struct MyApp: App {
    @AppStorage("roadRulesBackdrop") private var backdropRaw: String = RoadRulesBackdropStyle.cobaltHorizon.rawValue

    private var backdropStyle: RoadRulesBackdropStyle {
        RoadRulesBackdropStyle(rawValue: backdropRaw) ?? .cobaltHorizon
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(\.roadRulesBackdrop, backdropStyle)
                .tint(backdropStyle.accent)
                .preferredColorScheme(backdropStyle.prefersLightAppearance ? .light : .dark)
        }
    }
}
