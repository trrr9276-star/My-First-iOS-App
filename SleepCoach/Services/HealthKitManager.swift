import Foundation
import HealthKit

/// Manages all HealthKit interactions for sleep data
@MainActor
class HealthKitManager: ObservableObject {

    static let shared = HealthKitManager()

    private let healthStore = HKHealthStore()

    @Published var isAuthorized = false
    @Published var lastNightSleep: SleepData?
    @Published var isLoading = false
    @Published var errorMessage: String?

    private init() {}

    // MARK: - Authorization

    /// Check if HealthKit is available on this device
    var isHealthKitAvailable: Bool {
        return HKHealthStore.isHealthDataAvailable()
    }

    /// Request authorization to read sleep data
    func requestAuthorization() async -> Bool {
        guard isHealthKitAvailable else {
            errorMessage = "HealthKit is not available on this device"
            return false
        }

        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        let typesToRead: Set<HKObjectType> = [sleepType]

        do {
            try await healthStore.requestAuthorization(toShare: [], read: typesToRead)
            isAuthorized = true
            return true
        } catch {
            errorMessage = "Failed to request HealthKit authorization: \(error.localizedDescription)"
            return false
        }
    }

    /// Check current authorization status
    func checkAuthorizationStatus() {
        guard isHealthKitAvailable else {
            isAuthorized = false
            return
        }

        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!
        let status = healthStore.authorizationStatus(for: sleepType)

        // Note: .sharingAuthorized only applies to write access
        // For read access, we can't definitively know if user granted permission
        // We'll assume authorized if not denied and HealthKit is available
        isAuthorized = status != .sharingDenied
    }

    // MARK: - Sleep Data Fetching

    /// Fetch last night's sleep data
    func fetchLastNightSleep() async {
        guard isHealthKitAvailable else {
            errorMessage = "HealthKit is not available"
            return
        }

        isLoading = true
        errorMessage = nil

        let calendar = Calendar.current
        let now = Date()

        // Query from yesterday 6 PM to today 12 PM to capture typical sleep window
        var startComponents = calendar.dateComponents([.year, .month, .day], from: now)
        startComponents.day! -= 1
        startComponents.hour = 18
        startComponents.minute = 0

        var endComponents = calendar.dateComponents([.year, .month, .day], from: now)
        endComponents.hour = 12
        endComponents.minute = 0

        guard let startDate = calendar.date(from: startComponents),
              let endDate = calendar.date(from: endComponents) else {
            errorMessage = "Failed to calculate date range"
            isLoading = false
            return
        }

        do {
            let sleepData = try await querySleepData(from: startDate, to: endDate)
            lastNightSleep = sleepData
        } catch {
            errorMessage = "Failed to fetch sleep data: \(error.localizedDescription)"
        }

        isLoading = false
    }

    /// Query sleep data from HealthKit
    private func querySleepData(from startDate: Date, to endDate: Date) async throws -> SleepData? {
        let sleepType = HKObjectType.categoryType(forIdentifier: .sleepAnalysis)!

        let predicate = HKQuery.predicateForSamples(
            withStart: startDate,
            end: endDate,
            options: .strictStartDate
        )

        let sortDescriptor = NSSortDescriptor(key: HKSampleSortIdentifierStartDate, ascending: true)

        return try await withCheckedThrowingContinuation { continuation in
            let query = HKSampleQuery(
                sampleType: sleepType,
                predicate: predicate,
                limit: HKObjectQueryNoLimit,
                sortDescriptors: [sortDescriptor]
            ) { _, samples, error in
                if let error = error {
                    continuation.resume(throwing: error)
                    return
                }

                guard let sleepSamples = samples as? [HKCategorySample], !sleepSamples.isEmpty else {
                    continuation.resume(returning: nil)
                    return
                }

                let sleepData = self.processSleepSamples(sleepSamples)
                continuation.resume(returning: sleepData)
            }

            healthStore.execute(query)
        }
    }

    /// Process raw HealthKit samples into SleepData
    private func processSleepSamples(_ samples: [HKCategorySample]) -> SleepData {
        var totalAsleep: TimeInterval = 0
        var totalInBed: TimeInterval = 0
        var deepSleep: TimeInterval = 0
        var lightSleep: TimeInterval = 0
        var remSleep: TimeInterval = 0
        var awake: TimeInterval = 0

        var sleepStart: Date?
        var sleepEnd: Date?

        for sample in samples {
            let duration = sample.endDate.timeIntervalSince(sample.startDate)

            // Track overall sleep window
            if sleepStart == nil || sample.startDate < sleepStart! {
                sleepStart = sample.startDate
            }
            if sleepEnd == nil || sample.endDate > sleepEnd! {
                sleepEnd = sample.endDate
            }

            // Categorize by sleep stage
            if #available(iOS 16.0, *) {
                switch sample.value {
                case HKCategoryValueSleepAnalysis.asleepCore.rawValue:
                    lightSleep += duration
                    totalAsleep += duration
                case HKCategoryValueSleepAnalysis.asleepDeep.rawValue:
                    deepSleep += duration
                    totalAsleep += duration
                case HKCategoryValueSleepAnalysis.asleepREM.rawValue:
                    remSleep += duration
                    totalAsleep += duration
                case HKCategoryValueSleepAnalysis.awake.rawValue:
                    awake += duration
                case HKCategoryValueSleepAnalysis.inBed.rawValue:
                    totalInBed += duration
                case HKCategoryValueSleepAnalysis.asleepUnspecified.rawValue:
                    totalAsleep += duration
                default:
                    break
                }
            } else {
                // Fallback for older iOS versions
                switch sample.value {
                case HKCategoryValueSleepAnalysis.inBed.rawValue:
                    totalInBed += duration
                case HKCategoryValueSleepAnalysis.asleep.rawValue:
                    totalAsleep += duration
                case HKCategoryValueSleepAnalysis.awake.rawValue:
                    awake += duration
                default:
                    break
                }
            }
        }

        // If no inBed data, use sleep window
        if totalInBed == 0, let start = sleepStart, let end = sleepEnd {
            totalInBed = end.timeIntervalSince(start)
        }

        return SleepData(
            date: Date(),
            totalSleepDuration: totalAsleep,
            inBedDuration: totalInBed,
            sleepStartTime: sleepStart,
            sleepEndTime: sleepEnd,
            deepSleepDuration: deepSleep > 0 ? deepSleep : nil,
            lightSleepDuration: lightSleep > 0 ? lightSleep : nil,
            remSleepDuration: remSleep > 0 ? remSleep : nil,
            awakeDuration: awake > 0 ? awake : nil
        )
    }
}
