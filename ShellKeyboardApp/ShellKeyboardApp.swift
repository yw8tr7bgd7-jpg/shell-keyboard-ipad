import SwiftUI

@main
struct ShellKeyboardHostApp: App {
    var body: some Scene {
        WindowGroup {
            MainContentView()
        }
    }
}

enum AppTab: String, CaseIterable, Identifiable {
    case install = "Install"
    case tryIt = "Try it"
    case reference = "Reference"

    var id: String { rawValue }
}

struct MainContentView: View {
    @State private var selectedTab: AppTab = .tryIt
    @AppStorage("shellkeyboard.app.appearance") private var appAppearanceRaw: String = AppearanceOption.dark.rawValue

    private var appAppearance: AppearanceOption {
        AppearanceOption(rawValue: appAppearanceRaw) ?? .dark
    }

    private var preferredScheme: ColorScheme? {
        switch appAppearance {
        case .system: return nil
        case .light: return .light
        case .dark: return .dark
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            topTabBar
                .padding(.top, 14)
                .padding(.bottom, 10)

            Group {
                switch selectedTab {
                case .install:
                    InstallTabView()
                case .tryIt:
                    TryItTabView(appearanceRaw: $appAppearanceRaw)
                case .reference:
                    ReferenceTabView()
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .background(Color(uiColor: .systemBackground).ignoresSafeArea())
        .preferredColorScheme(preferredScheme)
    }

    private var topTabBar: some View {
        HStack(spacing: 4) {
            ForEach(AppTab.allCases) { tab in
                let isSelected = (selectedTab == tab)
                Button {
                    withAnimation(.easeInOut(duration: 0.16)) {
                        selectedTab = tab
                    }
                } label: {
                    Text(tab.rawValue)
                        .font(.system(size: 14, weight: isSelected ? .semibold : .medium))
                        .foregroundStyle(isSelected ? Color(red: 0.25, green: 0.85, blue: 0.60) : .secondary)
                        .padding(.horizontal, 16)
                        .padding(.vertical, 8)
                        .background(
                            Capsule()
                                .fill(isSelected ? Color.primary.opacity(0.12) : Color.clear)
                        )
                }
                .buttonStyle(.plain)
            }
        }
        .padding(4)
        .background(
            Capsule()
                .fill(Color(uiColor: .secondarySystemBackground))
        )
    }
}
