import Foundation
import SwiftData

@Model
final class RunEntry {
    var id: UUID
    var distanceKm: Double
    var durationMinutes: Double
    var date: Date
    var isCompleted: Bool
    var notes: String?

    @Relationship(deleteRule: .nullify, inverse: \FuelLog.associatedRun)
    var fuelLogs: [FuelLog]?

    init(
        distanceKm: Double,
        durationMinutes: Double,
        date: Date = Date(),
        isCompleted: Bool = false,
        notes: String? = nil
    ) {
        self.id = UUID()
        self.distanceKm = distanceKm
        self.durationMinutes = durationMinutes
        self.date = date
        self.isCompleted = isCompleted
        self.notes = notes
        self.fuelLogs = []
    }

    var paceMinPerKm: Double {
        guard distanceKm > 0 else { return 0 }
        return durationMinutes / distanceKm
    }

    var paceFormatted: String {
        let pace = paceMinPerKm
        let minutes = Int(pace)
        let seconds = Int((pace - Double(minutes)) * 60)
        return String(format: "%d:%02d /km", minutes, seconds)
    }

    var durationFormatted: String {
        let hours = Int(durationMinutes) / 60
        let mins = Int(durationMinutes) % 60
        if hours > 0 {
            return String(format: "%dh %02dm", hours, mins)
        }
        return "\(mins)m"
    }

    var distanceFormatted: String {
        if distanceKm == distanceKm.rounded() {
            return String(format: "%.0f km", distanceKm)
        }
        return String(format: "%.1f km", distanceKm)
    }

    var totalLoggedCarbs: Double {
        (fuelLogs ?? []).reduce(0) { $0 + $1.totalCarbs }
    }
}
