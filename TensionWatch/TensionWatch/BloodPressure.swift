import SwiftUI

/// Une mesure de tension saisie depuis un tensiomètre.
struct BloodPressureReading: Identifiable, Hashable {
    let id: UUID
    let date: Date
    let systolic: Int
    let diastolic: Int
    let pulse: Int?

    var category: BPCategory { BPCategory(systolic: systolic, diastolic: diastolic) }
    var text: String { "\(systolic)/\(diastolic)" }
}

/// Classification ESC/ESH 2018 (mesure au cabinet), à titre indicatif.
enum BPCategory: Int, Comparable {
    case optimal, normal, highNormal, grade1, grade2, grade3

    init(systolic: Int, diastolic: Int) {
        self = max(BPCategory.fromSystolic(systolic), BPCategory.fromDiastolic(diastolic))
    }

    private static func fromSystolic(_ v: Int) -> BPCategory {
        switch v {
        case ..<120: return .optimal
        case ..<130: return .normal
        case ..<140: return .highNormal
        case ..<160: return .grade1
        case ..<180: return .grade2
        default: return .grade3
        }
    }

    private static func fromDiastolic(_ v: Int) -> BPCategory {
        switch v {
        case ..<80: return .optimal
        case ..<85: return .normal
        case ..<90: return .highNormal
        case ..<100: return .grade1
        case ..<110: return .grade2
        default: return .grade3
        }
    }

    static func < (lhs: BPCategory, rhs: BPCategory) -> Bool { lhs.rawValue < rhs.rawValue }

    var label: String {
        switch self {
        case .optimal: return "Optimale"
        case .normal: return "Normale"
        case .highNormal: return "Normale haute"
        case .grade1: return "HTA grade 1"
        case .grade2: return "HTA grade 2"
        case .grade3: return "HTA grade 3"
        }
    }

    var color: Color {
        switch self {
        case .optimal, .normal: return .green
        case .highNormal: return .yellow
        case .grade1: return .orange
        case .grade2, .grade3: return .red
        }
    }

    var advice: String? {
        switch self {
        case .grade3:
            return "Tension très élevée. Reposez-vous 5 min et remesurez. Si elle reste ≥ 180/110 ou en cas de symptômes (douleur thoracique, maux de tête, trouble de la vue…), appelez le 15."
        case .grade2:
            return "Tension élevée : parlez-en rapidement à votre médecin."
        case .grade1:
            return "Valeur au-dessus de la normale : faites une série de mesures (règle des 3) et montrez-la à votre médecin."
        default:
            return nil
        }
    }
}

extension Array where Element == BloodPressureReading {
    /// Moyenne des mesures des `days` derniers jours.
    func average(lastDays days: Int) -> (systolic: Int, diastolic: Int, count: Int)? {
        let start = Calendar.current.date(byAdding: .day, value: -days, to: .now) ?? .distantPast
        let recent = filter { $0.date >= start }
        guard !recent.isEmpty else { return nil }
        let sys = Double(recent.map(\.systolic).reduce(0, +)) / Double(recent.count)
        let dia = Double(recent.map(\.diastolic).reduce(0, +)) / Double(recent.count)
        return (Int(sys.rounded()), Int(dia.rounded()), recent.count)
    }
}
