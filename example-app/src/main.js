import './style.css';

import { Capacitor } from '@capacitor/core';
import { SecureStorage } from '@capgo/capacitor-secure-storage';

// @capgo/capacitor-updater has no Capacitor 9 release yet. No-op stand-in until it does.
const CapacitorUpdater = {
  notifyAppReady: async () => undefined,
};

const output = document.getElementById('plugin-output');
const prefixInput = document.getElementById('storage-prefix');
const keyInput = document.getElementById('storage-key');
const valueInput = document.getElementById('storage-value');

const setOutput = (value) => {
  output.textContent = typeof value === 'string' ? value : JSON.stringify(value, null, 2);
};

const getOptionalPrefix = () => {
  const value = prefixInput.value.trim();
  return value.length > 0 ? value : undefined;
};

if (Capacitor.isNativePlatform()) {
  void CapacitorUpdater.notifyAppReady().catch((error) => {
    console.error('CapacitorUpdater.notifyAppReady failed', error);
  });
}

document.getElementById('btn-set').addEventListener('click', async () => {
  try {
    const prefix = getOptionalPrefix();
    await SecureStorage.set({
      key: keyInput.value,
      value: valueInput.value,
      ...(prefix !== undefined ? { prefix } : {}),
    });
    setOutput({ status: 'ok', action: 'set', key: keyInput.value });
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});

document.getElementById('btn-get').addEventListener('click', async () => {
  try {
    const prefix = getOptionalPrefix();
    const result = await SecureStorage.get({
      key: keyInput.value,
      ...(prefix !== undefined ? { prefix } : {}),
    });
    setOutput(result);
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});

document.getElementById('btn-keys').addEventListener('click', async () => {
  try {
    const prefix = getOptionalPrefix();
    const result = await SecureStorage.keys(prefix !== undefined ? { prefix } : undefined);
    setOutput(result);
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});

document.getElementById('btn-remove').addEventListener('click', async () => {
  try {
    const prefix = getOptionalPrefix();
    await SecureStorage.remove({
      key: keyInput.value,
      ...(prefix !== undefined ? { prefix } : {}),
    });
    setOutput({ status: 'ok', action: 'remove', key: keyInput.value });
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});

document.getElementById('btn-clear').addEventListener('click', async () => {
  try {
    const prefix = getOptionalPrefix();
    await SecureStorage.clear(prefix !== undefined ? { prefix } : undefined);
    setOutput({ status: 'ok', action: 'clear' });
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});

document.getElementById('btn-set-prefix').addEventListener('click', async () => {
  try {
    await SecureStorage.setKeyPrefix({ prefix: prefixInput.value });
    setOutput({ status: 'ok', action: 'setKeyPrefix', prefix: prefixInput.value });
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});

document.getElementById('btn-get-prefix').addEventListener('click', async () => {
  try {
    const result = await SecureStorage.getKeyPrefix();
    setOutput(result);
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});

document.getElementById('btn-get-version').addEventListener('click', async () => {
  try {
    const result = await SecureStorage.getPluginVersion();
    setOutput(result);
  } catch (error) {
    setOutput(`Error: ${error?.message ?? error}`);
  }
});
