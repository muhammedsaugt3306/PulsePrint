import Observation

enum CameraAccessPresentationState: Equatable {
    case notStarted
    case requesting
    case authorized
    case denied
    case restricted
    case authorizedUITestFixture
}

enum SensingReadinessPresentationState: Equatable {
    case notConnected
    case starting
    case ready
    case failed(SensingFailureCode)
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
        let cameraReady =
            cameraAccess == .authorized
            || cameraAccess == .authorizedUITestFixture
        let sensingReady =
            sensing == .ready
            || sensing == .readyUITestFixture
        return cameraReady && sensingReady
    }

    var usesUITestFixture: Bool {
        cameraAccess == .authorizedUITestFixture
            || sensing == .readyUITestFixture
    }

    var isStarting: Bool {
        cameraAccess == .requesting || sensing == .starting
    }
}


enum ReadinessEntryPolicy {
    static func canEnterSensingJam(
        state: ReadinessPresentationState,
        sensingPhase: SensingServicePhase,
        isCaptureActive: Bool
    ) -> Bool {
        if state.usesUITestFixture {
            return state.canContinue
        }

        return state.canContinue
            && sensingPhase == .running
            && isCaptureActive
    }
}

@MainActor
@Observable
final class ReadinessStore {
    private(set) var state: ReadinessPresentationState

    init(initialState: ReadinessPresentationState = .integrationPending) {
        state = initialState
    }

    func setCameraAccess(_ cameraAccess: CameraAccessPresentationState) {
        guard !state.usesUITestFixture else { return }
        state = ReadinessPresentationState(
            cameraAccess: cameraAccess,
            sensing: state.sensing
        )
    }

    func setSensing(_ sensing: SensingReadinessPresentationState) {
        guard !state.usesUITestFixture else { return }
        state = ReadinessPresentationState(
            cameraAccess: state.cameraAccess,
            sensing: sensing
        )
    }

    func resetProductionState() {
        guard !state.usesUITestFixture else { return }
        state = .integrationPending
    }
}
