import XCTest
@testable import SecureStoragePlugin

class SecureStorageTests: XCTestCase {
    func testDefaultKeyPrefix() {
        let storage = SecureStorage()
        XCTAssertEqual(storage.getKeyPrefix(), SecureStorage.defaultPrefix)
    }

    func testSetAndGetKeyPrefix() {
        let storage = SecureStorage()
        storage.setKeyPrefix("custom_prefix_")
        XCTAssertEqual(storage.getKeyPrefix(), "custom_prefix_")
    }

    func testAccessibilityMapping() {
        XCTAssertEqual(
            KeychainAccessibility(rawValue: "afterFirstUnlock")?.secAttrValue,
            kSecAttrAccessibleAfterFirstUnlock
        )
        XCTAssertEqual(
            KeychainAccessibility(rawValue: "afterFirstUnlockThisDeviceOnly")?.secAttrValue,
            kSecAttrAccessibleAfterFirstUnlockThisDeviceOnly
        )
        XCTAssertEqual(
            KeychainAccessibility(rawValue: "whenUnlocked")?.secAttrValue,
            kSecAttrAccessibleWhenUnlocked
        )
        XCTAssertEqual(
            KeychainAccessibility(rawValue: "whenUnlockedThisDeviceOnly")?.secAttrValue,
            kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        )
        XCTAssertEqual(
            KeychainAccessibility(rawValue: "whenPasscodeSetThisDeviceOnly")?.secAttrValue,
            kSecAttrAccessibleWhenPasscodeSetThisDeviceOnly
        )
        XCTAssertNil(KeychainAccessibility(rawValue: "invalid"))
    }
}
