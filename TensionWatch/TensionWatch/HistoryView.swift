import SwiftUI

struct HistoryView: View {
    @EnvironmentObject private var health: HealthStore

    var body: some View {
        List {
            if health.readings.isEmpty {
                Text("Aucune mesure sur les 30 derniers jours.")
                    .foregroundStyle(.secondary)
            }
            ForEach(health.readings) { reading in
                HStack {
                    Circle().fill(reading.category.color).frame(width: 8, height: 8)
                    VStack(alignment: .leading) {
                        Text(reading.text).font(.headline)
                        Text(reading.date.formatted(date: .abbreviated, time: .shortened))
                            .font(.caption2).foregroundStyle(.secondary)
                    }
                    Spacer()
                    if let pulse = reading.pulse {
                        Label("\(pulse)", systemImage: "heart.fill")
                            .font(.caption2).foregroundStyle(.pink)
                    }
                }
            }
        }
        .navigationTitle("Historique")
    }
}

struct GuideView: View {
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 8) {
                Text("Règle des 3").font(.headline)
                Text("3 mesures le matin et 3 le soir, à 1 min d'intervalle, pendant 3 jours.")
                Text("Avant de mesurer").font(.headline)
                Text("• Assis, au calme, depuis 5 min\n• Dos appuyé, jambes non croisées\n• Brassard au niveau du cœur\n• Pas de café ni de tabac 30 min avant")
                Text("La montre ne mesure pas la tension : saisissez les valeurs de votre tensiomètre.")
                    .font(.footnote).foregroundStyle(.secondary)
            }
        }
        .navigationTitle("Bien mesurer")
    }
}
