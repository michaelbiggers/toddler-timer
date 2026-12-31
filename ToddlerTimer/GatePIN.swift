import Foundation
import Security

enum GatePIN {
    private static var query: [String: Any] {
        var account = "caregiver"
        #if DEBUG
        let arguments = ProcessInfo.processInfo.arguments
        if let flag = arguments.firstIndex(of: "-UITestPreferencesSuite"),
           arguments.indices.contains(flag + 1) {
            account = "test-" + arguments[flag + 1]
        }
        #endif
        return [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: "com.michaelbiggers.toddler-timer.gate",
            kSecAttrAccount as String: account
        ]
    }

    static func save(_ pin: String) -> Bool {
        let values: [String: Any] = [
            kSecValueData as String: Data(pin.utf8),
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]
        let status = SecItemUpdate(query as CFDictionary, values as CFDictionary)
        guard status == errSecItemNotFound else { return status == errSecSuccess }
        let item = query.merging(values) { _, value in value }
        return SecItemAdd(item as CFDictionary, nil) == errSecSuccess
    }

    static func matches(_ pin: String) -> Bool {
        var request = query
        request[kSecReturnData as String] = true
        var result: CFTypeRef?
        return SecItemCopyMatching(request as CFDictionary, &result) == errSecSuccess
            && result as? Data == Data(pin.utf8)
    }

    static func clear() -> Bool {
        let status = SecItemDelete(query as CFDictionary)
        return status == errSecSuccess || status == errSecItemNotFound
    }
}
