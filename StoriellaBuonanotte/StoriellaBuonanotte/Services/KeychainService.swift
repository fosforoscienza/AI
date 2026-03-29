import Foundation
import Security

enum KeychainService {
    private static let service = "com.storiellaBuonanotte.app"
    private static let account = "anthropic-api-key"

    static func save(_ value: String) throws {
        let data = Data(value.utf8)
        SecItemDelete(baseQuery() as CFDictionary)
        let query: [CFString: Any] = [
            kSecClass:                  kSecClassGenericPassword,
            kSecAttrService:            service,
            kSecAttrAccount:            account,
            kSecAttrAccessible:         kSecAttrAccessibleWhenUnlockedThisDeviceOnly,
            kSecValueData:              data
        ]
        let status = SecItemAdd(query as CFDictionary, nil)
        guard status == errSecSuccess else { throw AppError.keychainError(status) }
    }

    static func load() throws -> String {
        var query = baseQuery()
        query[kSecReturnData] = true
        query[kSecMatchLimit] = kSecMatchLimitOne
        var result: AnyObject?
        let status = SecItemCopyMatching(query as CFDictionary, &result)
        guard status == errSecSuccess,
              let data = result as? Data,
              let key = String(data: data, encoding: .utf8) else {
            throw AppError.keychainError(status)
        }
        return key
    }

    static func delete() throws {
        let status = SecItemDelete(baseQuery() as CFDictionary)
        guard status == errSecSuccess || status == errSecItemNotFound else {
            throw AppError.keychainError(status)
        }
    }

    private static func baseQuery() -> [CFString: Any] {
        [
            kSecClass:       kSecClassGenericPassword,
            kSecAttrService: service,
            kSecAttrAccount: account
        ]
    }
}
