import SwiftUI

/// Main entry point for Sleep Coach app
@main
struct SleepCoachApp: App {
    @StateObject private var settings = UserSettings()
    @State private var showOnboarding = false

    var body: some Scene {
        WindowGroup {
            Group {
                if showOnboarding {
                    OnboardingView {
                        withAnimation {
                            showOnboarding = false
                        }
                    }
                    .environmentObject(settings)
                } else {
                    HomeView()
                        .environmentObject(settings)
                }
            }
            .onAppear {
                setupAppearance()
                checkOnboardingStatus()
            }
        }
    }

    private func setupAppearance() {
        // Configure navigation bar appearance for dark theme
        let appearance = UINavigationBarAppearance()
        appearance.configureWithOpaqueBackground()
        appearance.backgroundColor = UIColor(AppConstants.Colors.background)
        appearance.titleTextAttributes = [.foregroundColor: UIColor.white]
        appearance.largeTitleTextAttributes = [.foregroundColor: UIColor.white]

        UINavigationBar.appearance().standardAppearance = appearance
        UINavigationBar.appearance().scrollEdgeAppearance = appearance
        UINavigationBar.appearance().compactAppearance = appearance

        // Configure tab bar if needed in future
        let tabBarAppearance = UITabBarAppearance()
        tabBarAppearance.configureWithOpaqueBackground()
        tabBarAppearance.backgroundColor = UIColor(AppConstants.Colors.cardBackground)

        UITabBar.appearance().standardAppearance = tabBarAppearance
        UITabBar.appearance().scrollEdgeAppearance = tabBarAppearance
    }

    private func checkOnboardingStatus() {
        showOnboarding = !settings.hasCompletedOnboarding
    }
}
