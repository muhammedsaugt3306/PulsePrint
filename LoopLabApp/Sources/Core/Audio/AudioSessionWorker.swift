import AVFoundation
import Foundation

/// Serializes potentially blocking AVAudioSession mutations away from the main actor.
///
/// LoopAudioEngine and AVAudioPlayerNode ownership stay on the main actor. Only
/// category/activation work is dispatched here so iOS 17+ does not block UI while
/// waiting for the shared audio session.
final class AudioSessionWorker: @unchecked Sendable {
    private let queue = DispatchQueue(label: "com.looplab.audio-session")

    func activatePlayback() async throws {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                do {
                    let session = AVAudioSession.sharedInstance()
                    try session.setCategory(.playback, mode: .default, options: [])
                    try session.setActive(true)
                    continuation.resume()
                } catch {
                    continuation.resume(throwing: error)
                }
            }
        }
    }

    func deactivate() async {
        await withCheckedContinuation { continuation in
            queue.async {
                try? AVAudioSession.sharedInstance().setActive(
                    false,
                    options: [.notifyOthersOnDeactivation]
                )
                continuation.resume()
            }
        }
    }

    /// Enqueues deactivation after any activation already in flight.
    ///
    /// A later activation is enqueued behind this operation on the same serial
    /// queue, which prevents a stale Stop from deactivating a newer playback.
    func scheduleDeactivation() {
        queue.async {
            try? AVAudioSession.sharedInstance().setActive(
                false,
                options: [.notifyOthersOnDeactivation]
            )
        }
    }
}
