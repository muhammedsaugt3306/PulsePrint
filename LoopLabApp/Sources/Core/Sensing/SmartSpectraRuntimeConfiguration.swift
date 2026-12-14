import Foundation

struct SmartSpectraRuntimeConfiguration: Equatable, Sendable {
    let apiKey: String?

    static func resolve(
        bundle: Bundle = .main,
        environment: [String: String] = ProcessInfo.processInfo.environment
    ) -> Self {
        let environmentValue = normalized(environment["LOOPLAB_SMARTSPECTRA_API_KEY"])
        let bundleValue = normalized(
            bundle.object(forInfoDictionaryKey: "LoopLabSmartSpectraAPIKey") as? String
        )

        return Self(apiKey: environmentValue ?? bundleValue)
    }

    private static func normalized(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
