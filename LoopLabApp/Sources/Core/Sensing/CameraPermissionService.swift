import AVFoundation

enum CameraAuthorizationState: Equatable, Sendable {
    case notDetermined
    case authorized
    case denied
    case restricted
}

@MainActor
protocol CameraPermissionProviding: AnyObject {
    func authorizationState() -> CameraAuthorizationState
    func requestAuthorization() async -> CameraAuthorizationState
}

@MainActor
final class SystemCameraPermissionService: CameraPermissionProviding {
    func authorizationState() -> CameraAuthorizationState {
        map(AVCaptureDevice.authorizationStatus(for: .video))
    }

    func requestAuthorization() async -> CameraAuthorizationState {
        let current = authorizationState()
        guard current == .notDetermined else {
            return current
        }

        _ = await AVCaptureDevice.requestAccess(for: .video)
        return authorizationState()
    }

    private func map(_ status: AVAuthorizationStatus) -> CameraAuthorizationState {
        switch status {
        case .notDetermined:
            return .notDetermined
        case .authorized:
            return .authorized
        case .denied:
            return .denied
        case .restricted:
            return .restricted
        @unknown default:
            return .restricted
        }
    }
}
