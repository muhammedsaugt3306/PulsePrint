import CoreFoundation
import Foundation

enum SmartSpectraAuthentication: Equatable, Sendable {
    case oauth
    case apiKey(String)
    case missingCredential
    case configurationFailed
}

struct SmartSpectraRuntimeConfiguration: Equatable, Sendable {
    let authentication: SmartSpectraAuthentication

    static func resolve(
        bundle: Bundle = .main,
        environment: [String: String] = ProcessInfo.processInfo.environment,
        localAPIKey: String? = nil
    ) -> Self {
        let apiKey = normalized(environment["LOOPLAB_SMARTSPECTRA_API_KEY"])
            ?? normalized(localAPIKey)
            ?? normalized(
                bundle.object(forInfoDictionaryKey: "LoopLabSmartSpectraAPIKey") as? String
            )

        guard let oauthURL = bundle.url(
            forResource: "PresageService-Info",
            withExtension: "plist"
        ) else {
            return Self(authentication: apiKey.map(SmartSpectraAuthentication.apiKey)
                ?? .missingCredential)
        }

        guard let data = try? Data(contentsOf: oauthURL),
              let propertyList = try? PropertyListSerialization.propertyList(
                from: data,
                options: [],
                format: nil
              ),
              let oauthConfiguration = propertyList as? [String: Any] else {
            return Self(authentication: .configurationFailed)
        }

        return resolve(
            oauthConfiguration: oauthConfiguration,
            bundleIdentifier: bundle.bundleIdentifier,
            apiKey: apiKey
        )
    }

    static func resolve(
        oauthConfiguration: [String: Any]?,
        bundleIdentifier: String?,
        apiKey: String?
    ) -> Self {
        let apiKey = normalized(apiKey)

        guard let oauthConfiguration else {
            return Self(authentication: apiKey.map(SmartSpectraAuthentication.apiKey)
                ?? .missingCredential)
        }

        guard let oauthEnabled = oauthEnabled(
            from: oauthConfiguration["IS_OAUTH_ENABLED"]
        ) else {
            return Self(authentication: .configurationFailed)
        }

        guard oauthEnabled else {
            return Self(authentication: apiKey.map(SmartSpectraAuthentication.apiKey)
                ?? .missingCredential)
        }

        guard nonblankString(oauthConfiguration["CLIENT_ID"]) != nil,
              nonblankString(oauthConfiguration["SUB"]) != nil else {
            return Self(authentication: .configurationFailed)
        }

        if let configuredBundleID = oauthConfiguration["BUNDLE_ID"] {
            guard let configuredBundleID = nonblankString(configuredBundleID),
                  let bundleIdentifier = normalized(bundleIdentifier),
                  configuredBundleID == bundleIdentifier else {
                return Self(authentication: .configurationFailed)
            }
        }

        // OAuth deliberately takes precedence over any development API key.
        return Self(authentication: .oauth)
    }

    private static func oauthEnabled(from value: Any?) -> Bool? {
        // An absent flag is an older Presage plist revision and means OAuth is off.
        guard let value else { return false }
        guard let number = value as? NSNumber else { return nil }

        if CFGetTypeID(number) == CFBooleanGetTypeID() {
            return number.boolValue
        }

        // Presage accepts legacy integer 0/1, but not strings such as "true".
        switch number.doubleValue {
        case 0: return false
        case 1: return true
        default: return nil
        }
    }

    private static func nonblankString(_ value: Any?) -> String? {
        guard let value = value as? String else { return nil }
        return normalized(value)
    }

    private static func normalized(_ value: String?) -> String? {
        guard let value else { return nil }
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        return trimmed.isEmpty ? nil : trimmed
    }
}
