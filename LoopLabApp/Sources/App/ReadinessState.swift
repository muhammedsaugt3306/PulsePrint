import Observation

enum CameraAccessPresentationState: Equatable {
    case notStarted
    case authorizedUITestFixture
}

enum SensingReadinessPresentationState: Equatable {
    case notConnected
    case readyUITestFixture
}

struct ReadinessPresentationState: Equatable {
    let cameraAccess: CameraAccessPresentationState
    let sensing: SensingReadinessPresentationState

    static let integrationPending = Self(
        cameraAccess: .notStarted,
        sensing: .notConnected
    )

    static let uiTestReady = Self(
        cameraAccess: .authorizedUITestFixture,
        sensing: .readyUITestFixture
    )

    var canContinue: Bool {
        cameraAccess == .authorizedUITestFixture
            && sensing == .readyUITestFixture
    }

    var usesUITestFixture: Bool {
        cameraAccess == .authorizedUITestFixture
            || sensing == .readyUITestFixture
    }
}

@MainActor
@Observable
final class ReadinessStore {
    private(set) var state: ReadinessPresentationState

    init(initialState: ReadinessPresentationState = .integrationPending) {
        state = initialState
    }
}
