import SwiftUI

/// Saisie d'une mesure lue sur le tensiomètre, avec la Digital Crown.
struct EntryView: View {
    @EnvironmentObject private var health: HealthStore
    @Environment(\.dismiss) private var dismiss

    @State private var systolic = 120
    @State private var diastolic = 80
    @State private var pulse = 70
    @State private var saving = false
    @State private var saved: BloodPressureReading?

    var body: some View {
        Group {
            if let saved {
                ResultView(reading: saved) { dismiss() }
            } else {
                form
            }
        }
        .navigationTitle("Mesure")
    }

    private var form: some View {
        VStack(spacing: 4) {
            HStack(spacing: 2) {
                column("SYS", value: $systolic, range: 70...250)
                column("DIA", value: $diastolic, range: 40...150)
                column("Pouls", value: $pulse, range: 30...200)
            }
            Button {
                Task { await save() }
            } label: {
                if saving { ProgressView() } else { Text("Enregistrer") }
            }
            .tint(.red)
            .disabled(saving || diastolic >= systolic)
        }
        .task {
            if let first = health.readings.first {
                systolic = first.systolic
                diastolic = first.diastolic
            }
            await health.refresh()
            if let hr = health.latestHeartRate { pulse = hr }
        }
    }

    private func column(_ title: String, value: Binding<Int>, range: ClosedRange<Int>) -> some View {
        VStack(spacing: 0) {
            Text(title).font(.caption2).foregroundStyle(.secondary)
            Picker(title, selection: value) {
                ForEach(range, id: \.self) { Text("\($0)").tag($0) }
            }
            .pickerStyle(.wheel)
            .labelsHidden()
        }
    }

    private func save() async {
        saving = true
        defer { saving = false }
        do {
            try await health.save(systolic: systolic, diastolic: diastolic, pulse: pulse)
            saved = BloodPressureReading(id: UUID(), date: .now,
                                         systolic: systolic, diastolic: diastolic, pulse: pulse)
        } catch {
            health.errorMessage = error.localizedDescription
        }
    }
}

private struct ResultView: View {
    let reading: BloodPressureReading
    let onDone: () -> Void

    var body: some View {
        ScrollView {
            VStack(spacing: 6) {
                Image(systemName: "checkmark.circle.fill").foregroundStyle(.green)
                Text(reading.text)
                    .font(.system(size: 36, weight: .bold, design: .rounded))
                    .foregroundStyle(reading.category.color)
                Text(reading.category.label).font(.headline)
                if let advice = reading.category.advice {
                    Text(advice).font(.footnote).multilineTextAlignment(.center)
                }
                Button("OK", action: onDone)
            }
        }
    }
}
