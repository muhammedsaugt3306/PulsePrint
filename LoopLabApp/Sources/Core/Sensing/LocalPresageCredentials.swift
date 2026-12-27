import Foundation
import Security

/// Keychain-only user credentials. No network client, logs, UserDefaults,
/// analytics, exported files or shared/synchronizable Keychain access groups.
protocol LocalPresageCredentialStoring {
    func load() throws -> String?
    func save(_ value: String) throws
    func remove() throws
}

enum LocalPresageCredentialError: Error {
    case invalidInput
    case storageUnavailable
}

enum LocalPresageCredentialInput {
    static func normalized(_ value: String) -> String? {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty, trimmed.utf8.count <= 8192,
              !trimmed.unicodeScalars.contains(where: {
                  CharacterSet.whitespacesAndNewlines.contains($0)
                    || CharacterSet.controlCharacters.contains($0)
              }) else { return nil }
        return trimmed
    }
}

struct PresageKeychainStore: LocalPresageCredentialStoring {
    private let service: String
    private let account = "smartspectra-api-key"

    init(service: String = "com.looplab.ios.presage.local") {
        self.service = service
    }

    private var query: [String: Any] {
        [kSecClass as String: kSecClassGenericPassword,
         kSecAttrService as String: service,
         kSecAttrAccount as String: account,
         kSecAttrSynchronizable as String: false]
    }

    func load() throws -> String? {
        var request = query
        request[kSecMatchLimit as String] = kSecMatchLimitOne
        request[kSecReturnData as String] = true
        var result: CFTypeRef?
        let status = SecItemCopyMatching(request as CFDictionary, &result)
        if status == errSecItemNotFound { return nil }
        guard status == errSecSuccess,
              let data = result as? Data,
              let value = String(data: data, encoding: .utf8),
              let normalized = LocalPresageCredentialInput.normalized(value)
        else { throw LocalPresageCredentialError.storageUnavailable }
        return normalized
    }

    func save(_ value: String) throws {
        guard let value = LocalPresageCredentialInput.normalized(value),
              let data = value.data(using: .utf8)
        else { throw LocalPresageCredentialError.invalidInput }
        let changes: [String: Any] = [
            kSecValueData as String: data,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let status = SecItemUpdate(query as CFDictionary, changes as CFDictionary)
        if status == errSecSuccess { return }
        guard status == errSecItemNotFound else {
            throw LocalPresageCredentialError.storageUnavailable
        }
        var item = query
        changes.forEach { item[$0.key] = $0.value }
        guard SecItemAdd(item as CFDictionary, nil) == errSecSuccess else {
            throw LocalPresageCredentialError.storageUnavailable
        }
    }

    func remove() throws {
        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw LocalPresageCredentialError.storageUnavailable
        }
    }
}

#if DEBUG
/// Isolated, explicitly test-only storage; never used by release builds.
final class TestOnlyPresageCredentialStore: LocalPresageCredentialStoring {
    private var value: String?
    func load() throws -> String? { value }
    func save(_ value: String) throws {
        guard let normalized = LocalPresageCredentialInput.normalized(value) else {
            throw LocalPresageCredentialError.invalidInput
        }
        self.value = normalized
    }
    func remove() throws { value = nil }
}
#endif
