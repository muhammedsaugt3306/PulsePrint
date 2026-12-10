import Foundation

enum AppRoute: Hashable {
    case soundKit(sessionID: UUID)
    case savedLoop(loopID: UUID)
    case settings
    case controlGuide

    var isJamSetupRoute: Bool {
        if case .soundKit = self { return true }
        return false
    }
}
