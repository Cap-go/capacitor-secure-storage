import { WebPlugin } from '@capacitor/core';

import type {
  GetKeyPrefixResult,
  GetOptions,
  GetResult,
  KeysResult,
  PluginVersionResult,
  PrefixOptions,
  RemoveOptions,
  SecureStoragePlugin,
  SetKeyPrefixOptions,
  SetOptions,
} from './definitions';

const DEFAULT_PREFIX = 'capgo_secure_storage_';

/**
 * Web fallback implementation backed by `window.localStorage` scoped by prefix.
 *
 * Note: Web `localStorage` is NOT hardware-encrypted and should only be used
 * for development, testing, or non-sensitive browser fallbacks.
 */
export class SecureStorageWeb extends WebPlugin implements SecureStoragePlugin {
  private keyPrefix = DEFAULT_PREFIX;

  private getStorage(): Storage {
    if (typeof window === 'undefined' || !window.localStorage) {
      throw this.unavailable('localStorage is not available in this environment.');
    }
    return window.localStorage;
  }

  private resolvePrefix(prefix?: string): string {
    return prefix !== undefined ? prefix : this.keyPrefix;
  }

  private assertValidKey(key: string): void {
    if (typeof key !== 'string' || key.length === 0) {
      throw new Error('Missing or empty required parameter: key');
    }
  }

  async set(options: SetOptions): Promise<void> {
    this.assertValidKey(options.key);
    if (typeof options.value !== 'string') {
      throw new Error('Missing required parameter: value');
    }
    const storage = this.getStorage();
    const prefix = this.resolvePrefix(options.prefix);
    storage.setItem(`${prefix}${options.key}`, options.value);
  }

  async get(options: GetOptions): Promise<GetResult> {
    this.assertValidKey(options.key);
    const storage = this.getStorage();
    const prefix = this.resolvePrefix(options.prefix);
    const value = storage.getItem(`${prefix}${options.key}`);
    return { value: value ?? null };
  }

  async remove(options: RemoveOptions): Promise<void> {
    this.assertValidKey(options.key);
    const storage = this.getStorage();
    const prefix = this.resolvePrefix(options.prefix);
    storage.removeItem(`${prefix}${options.key}`);
  }

  async clear(options?: PrefixOptions): Promise<void> {
    const storage = this.getStorage();
    const prefix = this.resolvePrefix(options?.prefix);
    const toRemove: string[] = [];
    for (let i = 0; i < storage.length; i++) {
      const fullKey = storage.key(i);
      if (fullKey?.startsWith(prefix)) {
        toRemove.push(fullKey);
      }
    }
    for (const fullKey of toRemove) {
      storage.removeItem(fullKey);
    }
  }

  async keys(options?: PrefixOptions): Promise<KeysResult> {
    const storage = this.getStorage();
    const prefix = this.resolvePrefix(options?.prefix);
    const result: string[] = [];
    for (let i = 0; i < storage.length; i++) {
      const fullKey = storage.key(i);
      if (fullKey?.startsWith(prefix)) {
        result.push(fullKey.slice(prefix.length));
      }
    }
    return { keys: result };
  }

  async setKeyPrefix(options: SetKeyPrefixOptions): Promise<void> {
    if (typeof options.prefix !== 'string') {
      throw new Error('Missing required parameter: prefix');
    }
    this.keyPrefix = options.prefix;
  }

  async getKeyPrefix(): Promise<GetKeyPrefixResult> {
    return { prefix: this.keyPrefix };
  }

  async getPluginVersion(): Promise<PluginVersionResult> {
    return {
      version: 'web',
    };
  }
}
