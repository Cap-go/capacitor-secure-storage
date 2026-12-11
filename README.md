# @capgo/capacitor-secure-storage

<a href="https://capgo.app/?ref=plugin_secure_storage"><img src="https://capgo.app/readme-banner.svg?repo=Cap-go/capacitor-secure-storage" alt="Capgo - Build Capacitor apps with AI, ship updates instantly" /></a>

<div align="center">
  <p><b>Capgo</b>: push fixes to your Capacitor users in minutes, build signed iOS and Android apps without a Mac, and roll back in one click.</p>
  <h2><a href="https://capgo.app/register/?ref=plugin_secure_storage">➡️ Get started for free</a></h2>
  <p>14-day unlimited free trial. No credit card required</p>
</div>

> 🤖 **Building with an AI coding agent?** Install [Capgo skills](https://capgo.app/skills/?ref=plugin_secure_storage) so Claude Code, Codex, Cursor, Copilot, or Gemini CLI know how to install and use `@capgo/capacitor-secure-storage` in your Capacitor app: `npx skills add Cap-go/capgo-skills`. Then ask your agent: *"Add @capgo/capacitor-secure-storage to my Capacitor app and wire it up."* [Agent setup guides](https://capgo.app/agents/?ref=plugin_secure_storage) · [Hosted MCP](https://capgo.app/docs/ai/mcp/?ref=plugin_secure_storage)

## Built and maintained with AI

We build, improve and fix our plugins with heavy use of AI, so issues usually get fixed in under a day and pull requests get feedback the same day. A human still reviews, tests and merges 50+ pull requests daily.

- Most plugin issues get a fix pull request the same day, often within a couple of hours, and are usually resolved in one to two days.
- Every pull request goes through our AI review system, usually within minutes.
- Our AI pre-checks tests, code review, conventions and security, then a human reviews, tests and merges.
- A human, Martin, reviews, tests and merges 50+ pull requests every day.
- In the last 90 days, 95% of plugin issues were resolved.

[Learn more about how we build with AI](https://capgo.app/docs/plugins/ai-engineering/)

## Overview

`@capgo/capacitor-secure-storage` provides encrypted key-value storage for Capacitor 9 apps using native hardware-backed security primitives:

- **iOS:** Native Keychain Services (`Security` framework) with configurable `kSecAttrService` prefix, iCloud Keychain synchronization (`kSecAttrSynchronizable`), and `kSecAttrAccessible` policies.
- **Android:** Native Android Keystore (`AndroidKeyStore`) with AES-256-GCM encryption (random 12-byte IV per write) stored in a dedicated private `SharedPreferences` file — zero dependency on deprecated `androidx.security:security-crypto`.
- **Web:** Prefix-scoped `localStorage` fallback for development and browser testing (not hardware-encrypted).

Missing keys return `{ value: null }` instead of throwing an error, keeping call sites clean and predictable.

## Compatibility

| Plugin version | Capacitor compatibility | Maintained |
| -------------- | ----------------------- | ---------- |
| v9.\*.\*       | v9.\*.\*                | ✅         |
| v8.\*.\*       | v8.\*.\*                | On demand  |
| v7.\*.\*       | v7.\*.\*                | On demand  |
| v6.\*.\*       | v6.\*.\*                | On demand  |

## Install

You can use our AI-Assisted Setup to install the plugin. Add the Capgo skills to your AI tool using the following command:

```bash
npx skills add https://github.com/cap-go/capacitor-skills --skill capacitor-plugins
```

Then use the following prompt:

```text
Use the `capacitor-plugins` skill from `cap-go/capacitor-skills` to install the `@capgo/capacitor-secure-storage` plugin in my project.
```

If you prefer Manual Setup, install the plugin by running:

```bash
npm install @capgo/capacitor-secure-storage
npx cap sync
```

Or with Bun:

```bash
bun add @capgo/capacitor-secure-storage
bunx cap sync
```

## Usage

```typescript
import { SecureStorage } from '@capgo/capacitor-secure-storage';

// Store a secret value
await SecureStorage.set({
  key: 'auth_token',
  value: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
});

// Read a value (returns { value: null } if the key does not exist)
const { value } = await SecureStorage.get({ key: 'auth_token' });
if (value !== null) {
  console.log('Loaded token');
}

// List all stored keys under the active prefix
const { keys } = await SecureStorage.keys();

// Remove a single key
await SecureStorage.remove({ key: 'auth_token' });

// Clear all keys under the active prefix
await SecureStorage.clear();
```

### Custom Key Prefix & iOS Keychain Options

```typescript
import { SecureStorage } from '@capgo/capacitor-secure-storage';

// Change the default prefix / iOS kSecAttrService
await SecureStorage.setKeyPrefix({ prefix: 'com.example.vault_' });
const { prefix } = await SecureStorage.getKeyPrefix();

// Override prefix, iCloud Keychain sync, and accessibility on iOS
await SecureStorage.set({
  key: 'refresh_token',
  value: 'secret-refresh-token',
  prefix: 'com.example.session_',
  sync: false,
  accessibility: 'afterFirstUnlockThisDeviceOnly',
});
```

## Platform Notes

- **iOS:** Uses `SecItemAdd`, `SecItemUpdate`, `SecItemCopyMatching`, and `SecItemDelete` from Apple's `Security` framework (`kSecClassGenericPassword`). No additional Info.plist permissions are required. To use `sync: true`, enable the iCloud Keychain capability in Xcode.
- **Android:** Uses `AndroidKeyStore` (`AES/GCM/NoPadding`, 256-bit key, random 12-byte IV per write) stored in private `SharedPreferences` (`capgo_secure_storage`). Requires Android API 24+ (Capacitor 9 targets minSdk 26) and has no dependency on the deprecated `androidx.security:security-crypto` library.
- **Web:** Uses `window.localStorage` scoped by prefix for browser compatibility and local development. Data in `localStorage` is **not** hardware-encrypted and should not be used to store high-value secrets in production web apps.

## Migrating from Other Secure Storage Plugins

### From `@ionic-enterprise/secure-storage`

`@capgo/capacitor-secure-storage` is a free, open-source drop-in replacement for key-value secret storage without enterprise licensing:

| `@ionic-enterprise/secure-storage` | `@capgo/capacitor-secure-storage` |
| ---------------------------------- | --------------------------------- |
| `storage.set(key, value)` | `SecureStorage.set({ key, value })` |
| `storage.get(key)` | `(await SecureStorage.get({ key })).value` |
| `storage.remove(key)` | `SecureStorage.remove({ key })` |
| `storage.clear()` | `SecureStorage.clear()` |
| `storage.keys()` | `(await SecureStorage.keys()).keys` |

> Note: Existing encrypted data stored by `@ionic-enterprise/secure-storage` (SQLite/SQLCipher) cannot be decrypted directly; migrate values during a release that reads from the old store once and writes to `@capgo/capacitor-secure-storage`, or prompt users to re-authenticate.

### From `@aparajita/capacitor-secure-storage`

`@capgo/capacitor-secure-storage` follows a familiar API with first-class Capacitor 9 support:

| `@aparajita/capacitor-secure-storage` | `@capgo/capacitor-secure-storage` |
| ------------------------------------- | --------------------------------- |
| `SecureStorage.set(key, data, convertDate?, sync?, access?)` | `SecureStorage.set({ key, value: JSON.stringify(data), sync, accessibility })` |
| `SecureStorage.get(key, convertDate?, sync?)` | `SecureStorage.get({ key, sync })` (returns `{ value: string \| null }`) |
| `SecureStorage.remove(key, sync?)` | `SecureStorage.remove({ key, sync })` |
| `SecureStorage.clear(sync?)` | `SecureStorage.clear({ sync })` |
| `SecureStorage.keys(sync?)` | `SecureStorage.keys({ sync })` |
| `SecureStorage.setKeyPrefix(prefix)` | `SecureStorage.setKeyPrefix({ prefix })` |
| `SecureStorage.getKeyPrefix()` | `SecureStorage.getKeyPrefix()` |

> Note: Values in `@capgo/capacitor-secure-storage` are always `string`. Serialize objects/numbers/booleans with `JSON.stringify` and `JSON.parse` at the application layer. On iOS, if you want to read existing Keychain items created under a specific `kSecAttrService`, call `SecureStorage.setKeyPrefix({ prefix: '<previous-service>' })`.

## Example App

The `example-app/` directory links to the plugin via `file:..` and provides a working UI to test `set`, `get`, `keys`, `remove`, `clear`, and prefix configuration.

## API

<!-- capgo-related-plugins:start -->
## Related Capgo Plugins

### Need more features? Full-suite Capgo plugins

This plugin is a focused, lightweight package. If you need a broader native feature set in one plugin:

- [`@capgo/capacitor-native-biometric`](https://github.com/Cap-go/capacitor-native-biometric) ([docs](https://capgo.app/docs/plugins/native-biometric/)) — Need more than Encrypted key-value storage backed by iOS Keychain and Android Keystore? `@capgo/capacitor-native-biometric` includes this plus Face ID / Touch ID / fingerprint / device-PIN biometric verification (`verifyIdentity`), biometric-gated retrieval (`getSecureCredentials` / `getSecureData`), and biometry-change events.

### Complementary Capgo plugins

- [`@capgo/capacitor-persistent-account`](https://github.com/Cap-go/capacitor-persistent-account) ([docs](https://capgo.app/docs/plugins/persistent-account/)) — `capacitor-persistent-account` is a minimal two-method (`saveAccount`/`readAccount`) wrapper for one reinstall-persisted account payload; use `capacitor-secure-storage` for general multi-key encrypted KV storage.
- [`@capgo/capacitor-icloud-kv`](https://github.com/Cap-go/capacitor-icloud-kv) — `capacitor-secure-storage` stores local encrypted secrets in Keychain/Keystore; `capacitor-icloud-kv` syncs small non-secret app state across devices via iCloud KVS & Android Backup.
- [`@capgo/capacitor-persistent-uuid`](https://github.com/Cap-go/capacitor-persistent-uuid) ([docs](https://capgo.app/docs/plugins/persistent-uuid/)) — If you only need a single reinstall-surviving app UUID, use `capacitor-persistent-uuid`; for arbitrary encrypted key-value secrets, use `capacitor-secure-storage`.
- [`@capgo/capacitor-autofill-save-password`](https://github.com/Cap-go/capacitor-autofill-save-password) ([docs](https://capgo.app/docs/plugins/autofill-save-password/)) — Use `capacitor-secure-storage` for app-private encrypted tokens/secrets, or `capacitor-autofill-save-password` to save/read credentials via the OS AutoFill password manager.

<!-- capgo-related-plugins:end -->

<docgen-index>

* [`set(...)`](#set)
* [`get(...)`](#get)
* [`remove(...)`](#remove)
* [`clear(...)`](#clear)
* [`keys(...)`](#keys)
* [`setKeyPrefix(...)`](#setkeyprefix)
* [`getKeyPrefix()`](#getkeyprefix)
* [`getPluginVersion()`](#getpluginversion)
* [Interfaces](#interfaces)
* [Type Aliases](#type-aliases)

</docgen-index>

<docgen-api>
<!--Update the source file JSDoc comments and rerun docgen to update the docs below-->

Encrypted key-value secure storage backed by iOS Keychain and Android Keystore.

### set(...)

```typescript
set(options: SetOptions) => Promise<void>
```

Store a string value securely under the given key.
Overwrites any existing value for the same key and prefix.

| Param         | Type                                              |
| ------------- | ------------------------------------------------- |
| **`options`** | <code><a href="#setoptions">SetOptions</a></code> |

--------------------


### get(...)

```typescript
get(options: GetOptions) => Promise<GetResult>
```

Retrieve the stored string value for the given key.
Resolves to `{ value: null }` when the key does not exist instead of throwing.

| Param         | Type                                              |
| ------------- | ------------------------------------------------- |
| **`options`** | <code><a href="#getoptions">GetOptions</a></code> |

**Returns:** <code>Promise&lt;<a href="#getresult">GetResult</a>&gt;</code>

--------------------


### remove(...)

```typescript
remove(options: RemoveOptions) => Promise<void>
```

Remove a stored key. Succeeds silently if the key does not exist.

| Param         | Type                                                    |
| ------------- | ------------------------------------------------------- |
| **`options`** | <code><a href="#removeoptions">RemoveOptions</a></code> |

--------------------


### clear(...)

```typescript
clear(options?: PrefixOptions | undefined) => Promise<void>
```

Remove all keys stored under the active or specified prefix/service.

| Param         | Type                                                    |
| ------------- | ------------------------------------------------------- |
| **`options`** | <code><a href="#prefixoptions">PrefixOptions</a></code> |

--------------------


### keys(...)

```typescript
keys(options?: PrefixOptions | undefined) => Promise<KeysResult>
```

List all keys stored under the active or specified prefix/service.

| Param         | Type                                                    |
| ------------- | ------------------------------------------------------- |
| **`options`** | <code><a href="#prefixoptions">PrefixOptions</a></code> |

**Returns:** <code>Promise&lt;<a href="#keysresult">KeysResult</a>&gt;</code>

--------------------


### setKeyPrefix(...)

```typescript
setKeyPrefix(options: SetKeyPrefixOptions) => Promise<void>
```

Set the default key prefix (or iOS Keychain service) used when `prefix` is omitted.

Default prefix is `'capgo_secure_storage_'`.

| Param         | Type                                                                |
| ------------- | ------------------------------------------------------------------- |
| **`options`** | <code><a href="#setkeyprefixoptions">SetKeyPrefixOptions</a></code> |

--------------------


### getKeyPrefix()

```typescript
getKeyPrefix() => Promise<GetKeyPrefixResult>
```

Get the currently configured default key prefix (or iOS Keychain service).

**Returns:** <code>Promise&lt;<a href="#getkeyprefixresult">GetKeyPrefixResult</a>&gt;</code>

--------------------


### getPluginVersion()

```typescript
getPluginVersion() => Promise<PluginVersionResult>
```

Returns the platform implementation version marker.

**Returns:** <code>Promise&lt;<a href="#pluginversionresult">PluginVersionResult</a>&gt;</code>

--------------------


### Interfaces


#### SetOptions

Options for storing an encrypted value.

| Prop                | Type                                                                    | Description                                                                               | Default                         |
| ------------------- | ----------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- | ------------------------------- |
| **`key`**           | <code>string</code>                                                     | Non-empty storage key.                                                                    |                                 |
| **`value`**         | <code>string</code>                                                     | String value to store securely.                                                           |                                 |
| **`prefix`**        | <code>string</code>                                                     | Optional key prefix (used as `kSecAttrService` on iOS) overriding the default prefix.     |                                 |
| **`sync`**          | <code>boolean</code>                                                    | iOS only: whether to synchronize the item via iCloud Keychain (`kSecAttrSynchronizable`). | <code>false</code>              |
| **`accessibility`** | <code><a href="#keychainaccessibility">KeychainAccessibility</a></code> | iOS only: Keychain item accessibility level (`kSecAttrAccessible`).                       | <code>'afterFirstUnlock'</code> |


#### GetResult

Result returned by `get`.

| Prop        | Type                        | Description                                                   |
| ----------- | --------------------------- | ------------------------------------------------------------- |
| **`value`** | <code>string \| null</code> | The stored string value, or `null` if the key does not exist. |


#### GetOptions

Options for retrieving a stored value.

| Prop         | Type                 | Description                                                                                                                                         |
| ------------ | -------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`key`**    | <code>string</code>  | Non-empty storage key to retrieve.                                                                                                                  |
| **`prefix`** | <code>string</code>  | Optional key prefix (used as `kSecAttrService` on iOS) overriding the default prefix.                                                               |
| **`sync`**   | <code>boolean</code> | iOS only: filter by iCloud Keychain synchronization state (`kSecAttrSynchronizable`). When omitted, both synchronized and local items are searched. |


#### RemoveOptions

Options for removing a stored key.

| Prop         | Type                 | Description                                                                                                                                                         |
| ------------ | -------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`key`**    | <code>string</code>  | Non-empty storage key to remove.                                                                                                                                    |
| **`prefix`** | <code>string</code>  | Optional key prefix (used as `kSecAttrService` on iOS) overriding the default prefix.                                                                               |
| **`sync`**   | <code>boolean</code> | iOS only: filter by iCloud Keychain synchronization state (`kSecAttrSynchronizable`). When omitted, both synchronized and local items matching the key are removed. |


#### PrefixOptions

Shared prefix options for scoping storage operations.

| Prop         | Type                 | Description                                                                                                                                        |
| ------------ | -------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------- |
| **`prefix`** | <code>string</code>  | Optional key prefix (used as `kSecAttrService` on iOS) that overrides the default prefix for this call only.                                       |
| **`sync`**   | <code>boolean</code> | iOS only: filter by iCloud Keychain synchronization state (`kSecAttrSynchronizable`). When omitted, both synchronized and local items are matched. |


#### KeysResult

Result returned by `keys`.

| Prop       | Type                  | Description                                           |
| ---------- | --------------------- | ----------------------------------------------------- |
| **`keys`** | <code>string[]</code> | All keys stored under the active or specified prefix. |


#### SetKeyPrefixOptions

Options for setting the default key prefix.

| Prop         | Type                | Description                                                                                                       |
| ------------ | ------------------- | ----------------------------------------------------------------------------------------------------------------- |
| **`prefix`** | <code>string</code> | Prefix applied to all subsequent operations unless overridden per call. On iOS this is used as `kSecAttrService`. |


#### GetKeyPrefixResult

Result returned by `getKeyPrefix`.

| Prop         | Type                | Description                                  |
| ------------ | ------------------- | -------------------------------------------- |
| **`prefix`** | <code>string</code> | The currently configured default key prefix. |


#### PluginVersionResult

Plugin version payload.

| Prop          | Type                | Description                                                 |
| ------------- | ------------------- | ----------------------------------------------------------- |
| **`version`** | <code>string</code> | Version identifier returned by the platform implementation. |


### Type Aliases


#### KeychainAccessibility

iOS Keychain item accessibility levels (`kSecAttrAccessible`).

Ignored on Android and Web.

<code>'afterFirstUnlock' | 'afterFirstUnlockThisDeviceOnly' | 'whenUnlocked' | 'whenUnlockedThisDeviceOnly' | 'whenPasscodeSetThisDeviceOnly'</code>

</docgen-api>
