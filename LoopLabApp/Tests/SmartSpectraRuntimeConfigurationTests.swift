import Foundation
import XCTest
@testable import LoopLab

final class SmartSpectraRuntimeConfigurationTests: XCTestCase {
    func testResolveLoadsOAuthPlistFromApplicationBundle() throws {
        let bundleURL = FileManager.default.temporaryDirectory
            .appendingPathComponent("LoopLabOAuth-\(UUID().uuidString).bundle")
        try FileManager.default.createDirectory(
            at: bundleURL,
            withIntermediateDirectories: true
        )
        defer {
            try? FileManager.default.removeItem(at: bundleURL)
        }

        let info: [String: Any] = [
            "CFBundleIdentifier": "com.looplab.ios",
            "CFBundleName": "LoopLabOAuthTest",
            "CFBundlePackageType": "BNDL"
        ]
        let infoData = try PropertyListSerialization.data(
            fromPropertyList: info,
            format: .xml,
            options: 0
        )
        try infoData.write(to: bundleURL.appendingPathComponent("Info.plist"))

        let oauth: [String: Any] = [
            "IS_OAUTH_ENABLED": true,
            "CLIENT_ID": "client-id",
            "SUB": "registered-subject",
            "BUNDLE_ID": "com.looplab.ios"
        ]
        let oauthData = try PropertyListSerialization.data(
            fromPropertyList: oauth,
            format: .xml,
            options: 0
        )
        try oauthData.write(
            to: bundleURL.appendingPathComponent("PresageService-Info.plist")
        )

        guard let bundle = Bundle(url: bundleURL) else {
            XCTFail("Temporary OAuth test bundle should load.")
            return
        }

        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            bundle: bundle,
            environment: [:]
        )

        XCTAssertEqual(configuration.authentication, .oauth)
    }

    func testAPIKeyEnvironmentFallbackIsUsedWhenOAuthPlistIsAbsent() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: nil,
            bundleIdentifier: "com.looplab.ios",
            apiKey: "  development-key  "
        )

        XCTAssertEqual(configuration.authentication, .apiKey("development-key"))
    }

    func testMissingOAuthPlistAndAPIKeyFailsClosed() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: nil,
            bundleIdentifier: "com.looplab.ios",
            apiKey: nil
        )

        XCTAssertEqual(configuration.authentication, .missingCredential)
    }

    func testValidOAuthConfigurationTakesPrecedenceOverAPIKey() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "IS_OAUTH_ENABLED": true,
                "CLIENT_ID": "client-id",
                "SUB": "registered-subject",
                "BUNDLE_ID": "com.looplab.ios"
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: "must-not-win"
        )

        XCTAssertEqual(configuration.authentication, .oauth)
    }

    func testLegacyIntegerOneEnablesOAuth() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "IS_OAUTH_ENABLED": 1,
                "CLIENT_ID": "client-id",
                "SUB": "registered-subject"
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: nil
        )

        XCTAssertEqual(configuration.authentication, .oauth)
    }

    func testDisabledOAuthUsesAPIKeyFallback() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "IS_OAUTH_ENABLED": false
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: "development-key"
        )

        XCTAssertEqual(configuration.authentication, .apiKey("development-key"))
    }

    func testOlderOAuthPlistWithoutModeFlagUsesAPIKeyFallback() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "CLIENT_ID": "old-client",
                "SUB": "old-subject"
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: "development-key"
        )

        XCTAssertEqual(configuration.authentication, .apiKey("development-key"))
    }

    func testInvalidStringOAuthFlagFailsWithoutAPIKeyFallback() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "IS_OAUTH_ENABLED": "true",
                "CLIENT_ID": "client-id",
                "SUB": "registered-subject"
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: "must-not-win"
        )

        XCTAssertEqual(configuration.authentication, .configurationFailed)
    }

    func testOAuthRequiresNonblankClientIDAndSubject() {
        let invalidConfigurations: [[String: Any]] = [
            ["IS_OAUTH_ENABLED": true, "SUB": "subject"],
            ["IS_OAUTH_ENABLED": true, "CLIENT_ID": "client"],
            ["IS_OAUTH_ENABLED": true, "CLIENT_ID": " ", "SUB": "subject"],
            ["IS_OAUTH_ENABLED": true, "CLIENT_ID": "client", "SUB": ""]
        ]

        for oauthConfiguration in invalidConfigurations {
            let configuration = SmartSpectraRuntimeConfiguration.resolve(
                oauthConfiguration: oauthConfiguration,
                bundleIdentifier: "com.looplab.ios",
                apiKey: "must-not-win"
            )

            XCTAssertEqual(configuration.authentication, .configurationFailed)
        }
    }

    func testOAuthBundleIdentifierMustMatchRunningTarget() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "IS_OAUTH_ENABLED": true,
                "CLIENT_ID": "client-id",
                "SUB": "registered-subject",
                "BUNDLE_ID": "com.example.other"
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: "must-not-win"
        )

        XCTAssertEqual(configuration.authentication, .configurationFailed)
    }

    func testPresentButBlankBundleIdentifierFailsOAuthValidation() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "IS_OAUTH_ENABLED": true,
                "CLIENT_ID": "client-id",
                "SUB": "registered-subject",
                "BUNDLE_ID": "  "
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: "must-not-win"
        )

        XCTAssertEqual(configuration.authentication, .configurationFailed)
    }

    func testInvalidNumericOAuthFlagFailsClosed() {
        let configuration = SmartSpectraRuntimeConfiguration.resolve(
            oauthConfiguration: [
                "IS_OAUTH_ENABLED": 2,
                "CLIENT_ID": "client-id",
                "SUB": "registered-subject"
            ],
            bundleIdentifier: "com.looplab.ios",
            apiKey: "must-not-win"
        )

        XCTAssertEqual(configuration.authentication, .configurationFailed)
    }
}
