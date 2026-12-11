import Foundation

/// Corral normally uses 1 to 3% of one core. One copy, after 37 days of running, used about
/// half a core with no Terminal window to manage, and WindowServer used about 45% of a core
/// more while it ran: enough to make a full-screen game stutter. A fresh copy of the same build
/// on the same Mac used almost nothing. Until the cause of that build-up is known, a copy that
/// stays busy hands over to a fresh one (see `Corral.checkSelf`).
final class SelfCheck {
    /// Busy means every one of the last `minutes` one-minute readings was above `percent`.
    let percent: Double
    let minutes: Int
    private(set) var readings: [Double] = []
    private var last: (cpu: Double, at: Date)?
    private let started = Date()

    init(percent: Double, minutes: Int = 5) {
        self.percent = percent
        self.minutes = minutes
    }

    var uptime: TimeInterval { Date().timeIntervalSince(started) }

    /// CPU seconds this process has used, user and system time together.
    static func cpuSeconds() -> Double {
        var u = rusage()
        getrusage(RUSAGE_SELF, &u)
        func seconds(_ t: timeval) -> Double { Double(t.tv_sec) + Double(t.tv_usec) / 1_000_000 }
        return seconds(u.ru_utime) + seconds(u.ru_stime)
    }

    /// Takes one reading (call it once a minute); true when the copy has been busy for `minutes`.
    func tick(cpu: Double = SelfCheck.cpuSeconds(), now: Date = Date()) -> Bool {
        defer { last = (cpu, now) }
        guard let last, now > last.at else { return false }
        readings.append((cpu - last.cpu) / now.timeIntervalSince(last.at) * 100)
        if readings.count > minutes { readings.removeFirst(readings.count - minutes) }
        return readings.count == minutes && readings.allSatisfy { $0 > percent }
    }

    func reset() { readings = [] }
}
