import Foundation
import Security

public enum SecureStorageError: LocalizedError {
    case invalidKey
    case invalidAccessibility(String)
    case encodingFailed
    case decodingFailed
    case keychainError(OSStatus)

    public var errorDescription: String? {
        switch self {
        case .invalidKey:
            return "Missing or empty required parameter: key"
        case .invalidAccessibility(let value):
            return "Invalid accessibility value: \(value)"
        case .encodingFailed:
            return "Failed to encode value as UTF-8"
        case .decodingFailed:
            return "Failed to decode Keychain data as UTF-8"
        case .keychainError(let status):
            if let message = SecCopyErrorMessageString(status, nil) as String? {
                return "Keychain error (\(status)): \(message)"
            }
            return "Keychain error (\(status))"
        }
    }
}

public enum KeychainAccessibility: String {
    case afterFirstUnlock
    case afterFirstUnlockThisDeviceOnly
    case whenUnlocked
    case whenUnlockedThisDeviceOnly
    case whenPasscodeSetThisDeviceOnly

    var secAttrValue: CFString {
        switch self {
        case .afterFirstUnlock:
            return kSecAttrAccessibleAfterFirstUnlock
        case .afterFirstUnlockThisDeviceOnly:
            return kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        case .whenUnlocked:
            return kSecAttrAccessibleWhenUnlocked
        case .whenUnlockedThisDeviceOnly:
            return kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        case .whenPasscodeSetThisDeviceOnly:
            return kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly
        }
    }
}

@objc public class SecureStorage: NSObject {
    public static let defaultPrefix = "capgo_secure_storage_"

    private let lock = NSLock()
    private var keyPrefix: String = SecureStorage.defaultPrefix

    @objc public func setKeyPrefix(_ prefix: String) {
        lock.lock()
        defer { lock.unlock() }
        keyPrefix = prefix
    }

    @objc public func getKeyPrefix() -> String {
        lock.lock()
        defer { lock.unlock() }
        return keyPrefix
    }

    public func set(
        key: String,
        value: String,
        prefix: String? = nil,
        sync: Bool = false,
        accessibility: KeychainAccessibility = .afterFirstUnlock
    ) throws {
        guard !key.isEmpty else {
            throw SecureStorageError.invalidKey
        }
        guard let data = value.data(using: .utf8) else {
            throw SecureStorageError.encodingFailed
        }

        let service = resolveService(prefix)
        let syncAttr: CFBoolean = sync ? kCFBooleanTrue : kCFBooleanFalse

        let baseQuery: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecAttrSynchronizable as String: syncAttr
        ]

        var addQuery = baseQuery
        addQuery[kSecValueData as String] = data
        addQuery[kSecAttrAccessible as String] = accessibility.secAttrValue

        let addStatus = SecItemAdd(addQuery as CFDictionary, nil)
        if addStatus == errSecDuplicateItem {
            let attributesToUpdate: [String: Any] = [
                kSecValueData as String: data,
                kSecAttrAccessible as String: accessibility.secAttrValue
            ]
            let updateStatus = SecItemUpdate(baseQuery as CFDictionary, attributesToUpdate as CFDictionary)
            guard updateStatus == errSecSuccess else {
                throw SecureStorageError.keychainError(updateStatus)
            }
            return
        }

        guard addStatus == errSecSuccess else {
            throw SecureStorageError.keychainError(addStatus)
        }
    }

    public func get(key: String, prefix: String? = nil, sync: Bool? = nil) throws -> String? {
        guard !key.isEmpty else {
            throw SecureStorageError.invalidKey
        }

        let service = resolveService(prefix)
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key,
            kSecReturnData as String: kCFBooleanTrue as Any,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]
        query[kSecAttrSynchronizable as String] = synchronizableAttribute(for: sync)

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound {
            return nil
        }
        guard status == errSecSuccess else {
            throw SecureStorageError.keychainError(status)
        }
        guard let data = result as? Data, let value = String(data: data, encoding: .utf8) else {
            throw SecureStorageError.decodingFailed
        }
        return value
    }

    public func remove(key: String, prefix: String? = nil, sync: Bool? = nil) throws {
        guard !key.isEmpty else {
            throw SecureStorageError.invalidKey
        }

        let service = resolveService(prefix)
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: key
        ]
        query[kSecAttrSynchronizable as String] = synchronizableAttribute(for: sync)

        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SecureStorageError.keychainError(status)
        }
    }

    public func clear(prefix: String? = nil, sync: Bool? = nil) throws {
        let service = resolveService(prefix)
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service
        ]
        query[kSecAttrSynchronizable as String] = synchronizableAttribute(for: sync)

        let status = SecItemDelete(query as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw SecureStorageError.keychainError(status)
        }
    }

    public func keys(prefix: String? = nil, sync: Bool? = nil) throws -> [String] {
        let service = resolveService(prefix)
        var query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecReturnAttributes as String: kCFBooleanTrue as Any,
            kSecMatchLimit as String: kSecMatchLimitAll
        ]
        query[kSecAttrSynchronizable as String] = synchronizableAttribute(for: sync)

        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        if status == errSecItemNotFound {
            return []
        }
        guard status == errSecSuccess else {
            throw SecureStorageError.keychainError(status)
        }

        guard let items = result as? [[String: Any]] else {
            return []
        }

        var seen = Set<String>()
        var accounts: [String] = []
        for item in items {
            if let account = item[kSecAttrAccount as String] as? String, !seen.contains(account) {
                seen.insert(account)
                accounts.append(account)
            }
        }
        return accounts
    }

    private func resolveService(_ prefix: String?) -> String {
        if let prefix = prefix {
            return prefix
        }
        return getKeyPrefix()
    }

    private func synchronizableAttribute(for sync: Bool?) -> Any {
        guard let sync = sync else {
            return kSecAttrSynchronizableAny
        }
        return sync ? kCFBooleanTrue as Any : kCFBooleanFalse as Any
    }
}
