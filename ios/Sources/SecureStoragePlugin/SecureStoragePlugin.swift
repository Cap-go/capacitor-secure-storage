import Foundation
import Capacitor

@objc(SecureStoragePlugin)
public class SecureStoragePlugin: CAPPlugin, CAPBridgedPlugin {
    private let pluginVersion: String = "9.0.0"

    public let identifier = "SecureStoragePlugin"
    public let jsName = "SecureStorage"
    public let pluginMethods: [CAPPluginMethod] = [
        CAPPluginMethod(name: "set", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "get", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "remove", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "clear", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "keys", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "setKeyPrefix", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getKeyPrefix", returnType: CAPPluginReturnPromise),
        CAPPluginMethod(name: "getPluginVersion", returnType: CAPPluginReturnPromise)
    ]

    private let implementation = SecureStorage()

    @objc func set(_ call: CAPPluginCall) {
        guard let key = call.getString("key"), !key.isEmpty else {
            call.reject("Missing or empty required parameter: key")
            return
        }
        guard let value = call.getString("value") else {
            call.reject("Missing required parameter: value")
            return
        }

        let prefix = call.getString("prefix")
        let sync = call.getBool("sync") ?? false
        let accessibility: KeychainAccessibility
        if let accessibilityRaw = call.getString("accessibility") {
            guard let parsed = KeychainAccessibility(rawValue: accessibilityRaw) else {
                call.reject("Invalid accessibility value: \(accessibilityRaw)")
                return
            }
            accessibility = parsed
        } else {
            accessibility = .afterFirstUnlock
        }

        do {
            try implementation.set(
                key: key,
                value: value,
                prefix: prefix,
                sync: sync,
                accessibility: accessibility
            )
            call.resolve()
        } catch {
            call.reject(error.localizedDescription, nil, error)
        }
    }

    @objc func get(_ call: CAPPluginCall) {
        guard let key = call.getString("key"), !key.isEmpty else {
            call.reject("Missing or empty required parameter: key")
            return
        }

        let prefix = call.getString("prefix")
        let sync = call.getBool("sync")

        do {
            if let value = try implementation.get(key: key, prefix: prefix, sync: sync) {
                call.resolve(["value": value])
            } else {
                call.resolve(["value": NSNull()])
            }
        } catch {
            call.reject(error.localizedDescription, nil, error)
        }
    }

    @objc func remove(_ call: CAPPluginCall) {
        guard let key = call.getString("key"), !key.isEmpty else {
            call.reject("Missing or empty required parameter: key")
            return
        }

        let prefix = call.getString("prefix")
        let sync = call.getBool("sync")

        do {
            try implementation.remove(key: key, prefix: prefix, sync: sync)
            call.resolve()
        } catch {
            call.reject(error.localizedDescription, nil, error)
        }
    }

    @objc func clear(_ call: CAPPluginCall) {
        let prefix = call.getString("prefix")
        let sync = call.getBool("sync")

        do {
            try implementation.clear(prefix: prefix, sync: sync)
            call.resolve()
        } catch {
            call.reject(error.localizedDescription, nil, error)
        }
    }

    @objc func keys(_ call: CAPPluginCall) {
        let prefix = call.getString("prefix")
        let sync = call.getBool("sync")

        do {
            let storedKeys = try implementation.keys(prefix: prefix, sync: sync)
            call.resolve(["keys": storedKeys])
        } catch {
            call.reject(error.localizedDescription, nil, error)
        }
    }

    @objc func setKeyPrefix(_ call: CAPPluginCall) {
        guard let prefix = call.getString("prefix") else {
            call.reject("Missing required parameter: prefix")
            return
        }

        implementation.setKeyPrefix(prefix)
        call.resolve()
    }

    @objc func getKeyPrefix(_ call: CAPPluginCall) {
        call.resolve([
            "prefix": implementation.getKeyPrefix()
        ])
    }

    @objc func getPluginVersion(_ call: CAPPluginCall) {
        call.resolve([
            "version": self.pluginVersion
        ])
    }
}
