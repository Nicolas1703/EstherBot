import Foundation
import HealthKit

/// Lit et écrit les mesures de tension dans l'app Santé (HealthKit).
@MainActor
final class HealthStore: ObservableObject {
    @Published private(set) var readings: [BloodPressureReading] = []
    @Published private(set) var latestHeartRate: Int?
    @Published var errorMessage: String?

    private let store = HKHealthStore()
    private let systolicType = HKQuantityType(.bloodPressureSystolic)
    private let diastolicType = HKQuantityType(.bloodPressureDiastolic)
    private let heartRateType = HKQuantityType(.heartRate)
    private let bloodPressureType = HKCorrelationType(.bloodPressure)
    private let mmHg = HKUnit.millimeterOfMercury()
    private let bpm = HKUnit.count().unitDivided(by: .minute())
    private let pulseKey = "TensionWatchPulse"

    func requestAuthorization() async {
        guard HKHealthStore.isHealthDataAvailable() else {
            errorMessage = "L'app Santé n'est pas disponible sur cet appareil."
            return
        }
        let types: Set<HKSampleType> = [systolicType, diastolicType, heartRateType]
        do {
            try await store.requestAuthorization(toShare: types, read: types)
            await refresh()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    /// Recharge les mesures des 30 derniers jours et la dernière fréquence cardiaque.
    func refresh() async {
        await loadReadings()
        await loadLatestHeartRate()
    }

    func save(systolic: Int, diastolic: Int, pulse: Int?, date: Date = .now) async throws {
        var metadata: [String: Any] = [HKMetadataKeyWasUserEntered: true]
        if let pulse { metadata[pulseKey] = pulse }

        let sys = HKQuantitySample(type: systolicType,
                                   quantity: HKQuantity(unit: mmHg, doubleValue: Double(systolic)),
                                   start: date, end: date)
        let dia = HKQuantitySample(type: diastolicType,
                                   quantity: HKQuantity(unit: mmHg, doubleValue: Double(diastolic)),
                                   start: date, end: date)
        let correlation = HKCorrelation(type: bloodPressureType, start: date, end: date,
                                        objects: [sys, dia], metadata: metadata)

        var objects: [HKObject] = [correlation]
        if let pulse {
            objects.append(HKQuantitySample(type: heartRateType,
                                            quantity: HKQuantity(unit: bpm, doubleValue: Double(pulse)),
                                            start: date, end: date,
                                            metadata: [HKMetadataKeyWasUserEntered: true]))
        }
        try await store.save(objects)
        await loadReadings()
    }

    private func loadReadings() async {
        let start = Calendar.current.date(byAdding: .day, value: -30, to: .now)
        let predicate = HKQuery.predicateForSamples(withStart: start, end: nil)
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.correlation(type: bloodPressureType, predicate: predicate)],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)],
            limit: 200
        )
        do {
            let results = try await descriptor.result(for: store)
            readings = results.compactMap(makeReading)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func makeReading(_ correlation: HKCorrelation) -> BloodPressureReading? {
        guard
            let sys = correlation.objects(for: systolicType).first as? HKQuantitySample,
            let dia = correlation.objects(for: diastolicType).first as? HKQuantitySample
        else { return nil }
        let pulse = (correlation.metadata?[pulseKey] as? NSNumber)?.intValue
        return BloodPressureReading(
            id: correlation.uuid,
            date: correlation.endDate,
            systolic: Int(sys.quantity.doubleValue(for: mmHg).rounded()),
            diastolic: Int(dia.quantity.doubleValue(for: mmHg).rounded()),
            pulse: pulse
        )
    }

    /// Dernière fréquence cardiaque mesurée par la montre (si elle date de moins de 15 min).
    private func loadLatestHeartRate() async {
        let descriptor = HKSampleQueryDescriptor(
            predicates: [.quantitySample(type: heartRateType)],
            sortDescriptors: [SortDescriptor(\.endDate, order: .reverse)],
            limit: 1
        )
        guard let sample = try? await descriptor.result(for: store).first,
              sample.endDate > Date.now.addingTimeInterval(-15 * 60)
        else {
            latestHeartRate = nil
            return
        }
        latestHeartRate = Int(sample.quantity.doubleValue(for: bpm).rounded())
    }
}
