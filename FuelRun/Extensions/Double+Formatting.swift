import Foundation

extension Double {
    var cleanCarbs: String {
        if self == self.rounded() {
            return String(format: "%.0f", self)
        }
        return String(format: "%.1f", self)
    }

    var carbsWithUnit: String {
        "\(cleanCarbs)g"
    }

    func formatted(decimals: Int) -> String {
        String(format: "%.\(decimals)f", self)
    }

    var paceString: String {
        let minutes = Int(self)
        let seconds = Int((self - Double(minutes)) * 60)
        return String(format: "%d:%02d", minutes, seconds)
    }

    var durationString: String {
        let totalMinutes = Int(self)
        let hours = totalMinutes / 60
        let minutes = totalMinutes % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, 0)
        }
        return String(format: "%d:%02d", minutes, 0)
    }

    var timerString: String {
        let totalSeconds = Int(self)
        let hours = totalSeconds / 3600
        let minutes = (totalSeconds % 3600) / 60
        let seconds = totalSeconds % 60
        if hours > 0 {
            return String(format: "%d:%02d:%02d", hours, minutes, seconds)
        }
        return String(format: "%02d:%02d", minutes, seconds)
    }
}
