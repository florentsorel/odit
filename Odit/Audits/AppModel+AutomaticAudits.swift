import AppKit
import Observation
import OditCore

extension AppModel {
    var status: AuditStatus {
        auditConditions.status(at: auditStatusDate, lastChange: auditConditionsDate)
    }

    func startAutomaticAudits() {
        onSystemEvent(NSWorkspace.willSleepNotification) {
            $0.isMacAsleep = true
            $0.nextAuditTask?.cancel()
        }
        onSystemEvent(NSWorkspace.didWakeNotification) {
            $0.isMacAsleep = false
            $0.planNextAuditAfterChange()
        }
        onEach(.NSProcessInfoPowerStateDidChange) {
            $0.isLowPowerModeEnabled = ProcessInfo.processInfo.isLowPowerModeEnabled
        }
        onEach(.NSSystemClockDidChange) { $0.planNextAuditAfterChange() }
        onEach(.NSCalendarDayChanged) { $0.planNextAudit() }
        onEach(.NSSystemTimeZoneDidChange) { $0.planNextAudit() }
        followAuditConditions()
    }

    private var auditConditions: AuditConditions {
        AuditConditions(
            gitHubSignIn: gitHubSignIn,
            isSetUp: isSetUp,
            canAgentAudit: canAgentAudit,
            isAgentInstalled: agents.contains { $0.id == selectedAgentID && $0.isInstalled },
            hasRepository: workspace.hasNextRepository,
            isAuditing: currentAudit != nil,
            isFixing: currentFix != nil,
            isPaused: isPaused,
            isLowPowerModeEnabled: isLowPowerModeEnabled,
            schedule: schedule,
            pace: auditPace
        )
    }

    private func followAuditConditions() {
        Task {
            var last: AuditConditions?
            for await conditions in Observations({ self.auditConditions }) where conditions != last {
                last = conditions
                planNextAuditAfterChange()
            }
        }
    }

    private func planNextAuditAfterChange() {
        auditConditionsDate = .now
        planNextAudit()
    }

    /// The Mac can wake for a moment without its person, and the app runs then: nothing starts until the real wake.
    private func planNextAudit() {
        nextAuditTask?.cancel()
        guard !isMacAsleep else { return }
        auditStatusDate = .now
        if status.startsAudit(at: auditStatusDate) {
            startAutomaticAudit()
        } else if let date = status.nextDate {
            nextAuditTask = Task {
                try? await Task.sleep(for: .seconds(date.timeIntervalSinceNow), tolerance: .seconds(5))
                if !Task.isCancelled { planNextAudit() }
            }
        }
    }
}
