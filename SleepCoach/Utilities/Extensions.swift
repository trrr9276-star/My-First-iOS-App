import SwiftUI

// MARK: - Color Extensions
extension Color {
    /// Initialize Color from hex string
    init(hex: String) {
        let hex = hex.trimmingCharacters(in: CharacterSet.alphanumerics.inverted)
        var int: UInt64 = 0
        Scanner(string: hex).scanHexInt64(&int)
        let a, r, g, b: UInt64
        switch hex.count {
        case 3: // RGB (12-bit)
            (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)
        case 6: // RGB (24-bit)
            (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)
        case 8: // ARGB (32-bit)
            (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)
        default:
            (a, r, g, b) = (1, 1, 1, 0)
        }

        self.init(
            .sRGB,
            red: Double(r) / 255,
            green: Double(g) / 255,
            blue: Double(b) / 255,
            opacity: Double(a) / 255
        )
    }
}

// MARK: - Date Extensions
extension Date {
    /// Format time as HH:mm
    var timeString: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        return formatter.string(from: self)
    }

    /// Format time as h:mm a (12-hour)
    var time12String: String {
        let formatter = DateFormatter()
        formatter.dateFormat = "h:mm a"
        return formatter.string(from: self)
    }

    /// Format date as "Today" or weekday name
    var relativeDayString: String {
        let calendar = Calendar.current
        if calendar.isDateInToday(self) {
            return "Today"
        } else if calendar.isDateInTomorrow(self) {
            return "Tomorrow"
        } else if calendar.isDateInYesterday(self) {
            return "Yesterday"
        } else {
            let formatter = DateFormatter()
            formatter.dateFormat = "EEEE"
            return formatter.string(from: self)
        }
    }

    /// Get hour component
    var hour: Int {
        Calendar.current.component(.hour, from: self)
    }

    /// Get minute component
    var minute: Int {
        Calendar.current.component(.minute, from: self)
    }

    /// Start of day
    var startOfDay: Date {
        Calendar.current.startOfDay(for: self)
    }

    /// Check if date is between two other dates
    func isBetween(_ date1: Date, and date2: Date) -> Bool {
        return (min(date1, date2) ... max(date1, date2)).contains(self)
    }
}

// MARK: - TimeInterval Extensions
extension TimeInterval {
    /// Hours component
    var hours: Int {
        return Int(self) / 3600
    }

    /// Minutes component (remainder after hours)
    var minutes: Int {
        return (Int(self) % 3600) / 60
    }

    /// Seconds component (remainder after minutes)
    var seconds: Int {
        return Int(self) % 60
    }

    /// Format as "Xh Ym" or "Ym" if less than an hour
    var formattedDuration: String {
        if hours > 0 {
            return minutes > 0 ? "\(hours)h \(minutes)m" : "\(hours)h"
        }
        return "\(minutes)m"
    }

    /// Format as Chinese duration
    var formattedDurationChinese: String {
        if hours > 0 {
            return minutes > 0 ? "\(hours)小时\(minutes)分钟" : "\(hours)小时"
        }
        return "\(minutes)分钟"
    }

    /// Create from hours
    static func hours(_ hours: Double) -> TimeInterval {
        return hours * 3600
    }

    /// Create from minutes
    static func minutes(_ minutes: Double) -> TimeInterval {
        return minutes * 60
    }
}

// MARK: - View Extensions
extension View {
    /// Apply card styling
    func cardStyle() -> some View {
        self
            .padding(AppConstants.Spacing.md)
            .background(AppConstants.Colors.cardBackground)
            .cornerRadius(AppConstants.CornerRadius.large)
    }

    /// Apply accent gradient background
    func accentGradientBackground() -> some View {
        self.background(
            LinearGradient(
                colors: [
                    AppConstants.Colors.accent.opacity(0.3),
                    AppConstants.Colors.accentSecondary.opacity(0.1)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
        )
    }

    /// Conditional modifier
    @ViewBuilder
    func `if`<Content: View>(_ condition: Bool, transform: (Self) -> Content) -> some View {
        if condition {
            transform(self)
        } else {
            self
        }
    }

    /// Add shimmer loading effect
    func shimmer(isActive: Bool) -> some View {
        self.modifier(ShimmerModifier(isActive: isActive))
    }
}

// MARK: - Shimmer Effect
struct ShimmerModifier: ViewModifier {
    let isActive: Bool
    @State private var phase: CGFloat = 0

    func body(content: Content) -> some View {
        content
            .overlay(
                GeometryReader { geometry in
                    if isActive {
                        LinearGradient(
                            colors: [
                                .clear,
                                .white.opacity(0.2),
                                .clear
                            ],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                        .frame(width: geometry.size.width * 2)
                        .offset(x: -geometry.size.width + phase * geometry.size.width * 2)
                        .animation(
                            .linear(duration: 1.5).repeatForever(autoreverses: false),
                            value: phase
                        )
                        .onAppear { phase = 1 }
                    }
                }
            )
            .mask(content)
    }
}

// MARK: - Double Extensions
extension Double {
    /// Format as sleep hours (e.g., "7.5h" or "7h 30m")
    var formattedSleepHours: String {
        let hours = Int(self)
        let minutes = Int((self - Double(hours)) * 60)

        if minutes == 0 {
            return "\(hours)h"
        }
        return "\(hours)h \(minutes)m"
    }

    /// Round to decimal places
    func rounded(toPlaces places: Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

// MARK: - String Extensions
extension String {
    /// Localized string helper
    var localized: String {
        return NSLocalizedString(self, comment: "")
    }
}
