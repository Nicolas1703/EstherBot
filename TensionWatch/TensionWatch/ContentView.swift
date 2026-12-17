import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var health: HealthStore

    var body: some View {
        NavigationStack {
            List {
                if let last = health.readings.first {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Dernière mesure").font(.footnote).foregroundStyle(.secondary)
                        Text(last.text)
                            .font(.system(size: 34, weight: .bold, design: .rounded))
                            .foregroundStyle(last.category.color)
                        Text("\(last.category.label) · \(last.date.formatted(.relative(presentation: .named)))")
                            .font(.footnote)
                    }
                    .listRowBackground(Color.clear)
                }

                NavigationLink {
                    EntryView()
                } label: {
                    Label("Nouvelle mesure", systemImage: "plus.circle.fill")
                }
                .listItemTint(.red)

                if let avg = health.readings.average(lastDays: 7) {
                    VStack(alignment: .leading) {
                        Text("Moyenne 7 jours").font(.footnote).foregroundStyle(.secondary)
                        Text("\(avg.systolic)/\(avg.diastolic)")
                            .font(.title3.bold())
                            .foregroundStyle(avg.systolic >= 135 || avg.diastolic >= 85 ? .orange : .green)
                        Text("\(avg.count) mesure(s) · seuil automesure 135/85")
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                }

                NavigationLink {
                    HistoryView()
                } label: {
                    Label("Historique", systemImage: "list.bullet")
                }

                NavigationLink {
                    GuideView()
                } label: {
                    Label("Bien mesurer", systemImage: "info.circle")
                }

                if let error = health.errorMessage {
                    Text(error).font(.caption2).foregroundStyle(.red)
                }
            }
            .navigationTitle("Tension")
            .refreshable { await health.refresh() }
        }
    }
}
