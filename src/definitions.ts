/**
 * iOS Keychain item accessibility levels (`kSecAttrAccessible`).
 *
 * Ignored on Android and Web.
 */
export type KeychainAccessibility =
  | 'afterFirstUnlock'
  | 'afterFirstUnlockThisDeviceOnly'
  | 'whenUnlocked'
  | 'whenUnlockedThisDeviceOnly'
  | 'whenPasscodeSetThisDeviceOnly';

/**
 * Shared prefix options for scoping storage operations.
 */
export interface PrefixOptions {
  /**
   * Optional key prefix (used as `kSecAttrService` on iOS) that overrides
   * the default prefix for this call only.
   */
  prefix?: string;

  /**
   * iOS only: filter by iCloud Keychain synchronization state (`kSecAttrSynchronizable`).
   * When omitted, both synchronized and local items are matched.
   */
  sync?: boolean;
}

/**
 * Options for storing an encrypted value.
 */
export interface SetOptions {
  /**
   * Non-empty storage key.
   */
  key: string;

  /**
   * String value to store securely.
   */
  value: string;

  /**
   * Optional key prefix (used as `kSecAttrService` on iOS) overriding the default prefix.
   */
  prefix?: string;

  /**
   * iOS only: whether to synchronize the item via iCloud Keychain (`kSecAttrSynchronizable`).
   *
   * @default false
   */
  sync?: boolean;

  /**
   * iOS only: Keychain item accessibility level (`kSecAttrAccessible`).
   *
   * @default 'afterFirstUnlock'
   */
  accessibility?: KeychainAccessibility;
}

/**
 * Options for retrieving a stored value.
 */
export interface GetOptions {
  /**
   * Non-empty storage key to retrieve.
   */
  key: string;

  /**
   * Optional key prefix (used as `kSecAttrService` on iOS) overriding the default prefix.
   */
  prefix?: string;

  /**
   * iOS only: filter by iCloud Keychain synchronization state (`kSecAttrSynchronizable`).
   * When omitted, both synchronized and local items are searched.
   */
  sync?: boolean;
}

/**
 * Result returned by `get`.
 */
export interface GetResult {
  /**
   * The stored string value, or `null` if the key does not exist.
   */
  value: string | null;
}

/**
 * Options for removing a stored key.
 */
export interface RemoveOptions {
  /**
   * Non-empty storage key to remove.
   */
  key: string;

  /**
   * Optional key prefix (used as `kSecAttrService` on iOS) overriding the default prefix.
   */
  prefix?: string;

  /**
   * iOS only: filter by iCloud Keychain synchronization state (`kSecAttrSynchronizable`).
   * When omitted, both synchronized and local items matching the key are removed.
   */
  sync?: boolean;
}

/**
 * Result returned by `keys`.
 */
export interface KeysResult {
  /**
   * All keys stored under the active or specified prefix.
   */
  keys: string[];
}

/**
 * Options for setting the default key prefix.
 */
export interface SetKeyPrefixOptions {
  /**
   * Prefix applied to all subsequent operations unless overridden per call.
   * On iOS this is used as `kSecAttrService`.
   */
  prefix: string;
}

/**
 * Result returned by `getKeyPrefix`.
 */
export interface GetKeyPrefixResult {
  /**
   * The currently configured default key prefix.
   */
  prefix: string;
}

/**
 * Plugin version payload.
 */
export interface PluginVersionResult {
  /**
   * Version identifier returned by the platform implementation.
   */
  version: string;
}

/**
 * Encrypted key-value secure storage backed by iOS Keychain and Android Keystore.
 */
export interface SecureStoragePlugin {
  /**
   * Store a string value securely under the given key.
   * Overwrites any existing value for the same key and prefix.
   */
  set(options: SetOptions): Promise<void>;

  /**
   * Retrieve the stored string value for the given key.
   * Resolves to `{ value: null }` when the key does not exist instead of throwing.
   */
  get(options: GetOptions): Promise<GetResult>;

  /**
   * Remove a stored key. Succeeds silently if the key does not exist.
   */
  remove(options: RemoveOptions): Promise<void>;

  /**
   * Remove all keys stored under the active or specified prefix/service.
   */
  clear(options?: PrefixOptions): Promise<void>;

  /**
   * List all keys stored under the active or specified prefix/service.
   */
  keys(options?: PrefixOptions): Promise<KeysResult>;

  /**
   * Set the default key prefix (or iOS Keychain service) used when `prefix` is omitted.
   *
   * Default prefix is `'capgo_secure_storage_'`.
   */
  setKeyPrefix(options: SetKeyPrefixOptions): Promise<void>;

  /**
   * Get the currently configured default key prefix (or iOS Keychain service).
   */
  getKeyPrefix(): Promise<GetKeyPrefixResult>;

  /**
   * Returns the platform implementation version marker.
   */
  getPluginVersion(): Promise<PluginVersionResult>;
}
