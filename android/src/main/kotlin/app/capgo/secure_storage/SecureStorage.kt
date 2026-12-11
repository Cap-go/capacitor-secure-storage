package app.capgo.secure_storage

import android.content.Context
import android.content.SharedPreferences
import android.security.keystore.KeyGenParameterSpec
import android.security.keystore.KeyProperties
import android.util.Base64
import java.security.KeyStore
import javax.crypto.Cipher
import javax.crypto.KeyGenerator
import javax.crypto.SecretKey
import javax.crypto.spec.GCMParameterSpec

class SecureStorage(context: Context) {

    companion object {
        const val DEFAULT_PREFIX = "capgo_secure_storage_"
        private const val PREFS_NAME = "capgo_secure_storage"
        private const val ANDROID_KEYSTORE = "AndroidKeyStore"
        private const val KEY_ALIAS = "capgo_secure_storage_master_key"
        private const val TRANSFORMATION = "AES/GCM/NoPadding"
        private const val GCM_IV_LENGTH = 12
        private const val GCM_TAG_LENGTH_BITS = 128
        private const val GCM_TAG_LENGTH_BYTES = GCM_TAG_LENGTH_BITS / 8

        internal fun storagePrefix(prefix: String): String = "${prefix.length}:$prefix:"

        internal fun storageKey(prefix: String, key: String): String = "${storagePrefix(prefix)}$key"
    }

    private val sharedPreferences: SharedPreferences =
        context.applicationContext.getSharedPreferences(PREFS_NAME, Context.MODE_PRIVATE)

    private val keyLock = Any()

    @Volatile
    private var keyPrefix: String = DEFAULT_PREFIX

    fun setKeyPrefix(prefix: String) {
        keyPrefix = prefix
    }

    fun getKeyPrefix(): String = keyPrefix

    fun set(key: String, value: String, prefix: String? = null) {
        require(key.isNotEmpty()) { "Missing or empty required parameter: key" }
        val effectivePrefix = prefix ?: keyPrefix
        val encrypted = encrypt(value)
        sharedPreferences.edit()
            .putString(storageKey(effectivePrefix, key), encrypted)
            .apply()
    }

    fun get(key: String, prefix: String? = null): String? {
        require(key.isNotEmpty()) { "Missing or empty required parameter: key" }
        val effectivePrefix = prefix ?: keyPrefix
        val encoded = sharedPreferences.getString(storageKey(effectivePrefix, key), null)
            ?: return null
        return decrypt(encoded)
    }

    fun remove(key: String, prefix: String? = null) {
        require(key.isNotEmpty()) { "Missing or empty required parameter: key" }
        val effectivePrefix = prefix ?: keyPrefix
        sharedPreferences.edit()
            .remove(storageKey(effectivePrefix, key))
            .apply()
    }

    fun clear(prefix: String? = null) {
        val effectivePrefix = prefix ?: keyPrefix
        val namespace = storagePrefix(effectivePrefix)
        val editor = sharedPreferences.edit()
        for (entryKey in sharedPreferences.all.keys) {
            if (entryKey.startsWith(namespace)) {
                editor.remove(entryKey)
            }
        }
        editor.apply()
    }

    fun keys(prefix: String? = null): List<String> {
        val effectivePrefix = prefix ?: keyPrefix
        val namespace = storagePrefix(effectivePrefix)
        return sharedPreferences.all.keys
            .filter { it.startsWith(namespace) }
            .map { it.removePrefix(namespace) }
    }

    private fun getOrCreateSecretKey(): SecretKey = synchronized(keyLock) {
        val keyStore = KeyStore.getInstance(ANDROID_KEYSTORE).apply {
            load(null)
        }
        if (keyStore.containsAlias(KEY_ALIAS)) {
            val existing = keyStore.getKey(KEY_ALIAS, null) as? SecretKey
            if (existing != null) {
                return existing
            }
        }

        val keyGenerator = KeyGenerator.getInstance(KeyProperties.KEY_ALGORITHM_AES, ANDROID_KEYSTORE)
        val spec = KeyGenParameterSpec.Builder(
            KEY_ALIAS,
            KeyProperties.PURPOSE_ENCRYPT or KeyProperties.PURPOSE_DECRYPT
        )
            .setBlockModes(KeyProperties.BLOCK_MODE_GCM)
            .setEncryptionPaddings(KeyProperties.ENCRYPTION_PADDING_NONE)
            .setKeySize(256)
            .setRandomizedEncryptionRequired(true)
            .build()
        keyGenerator.init(spec)
        return keyGenerator.generateKey()
    }

    private fun encrypt(plaintext: String): String {
        val cipher = Cipher.getInstance(TRANSFORMATION)
        cipher.init(Cipher.ENCRYPT_MODE, getOrCreateSecretKey())
        val iv = cipher.iv
        require(iv != null && iv.size == GCM_IV_LENGTH) {
            "Unexpected GCM IV length: ${iv?.size ?: 0}"
        }
        val ciphertext = cipher.doFinal(plaintext.toByteArray(Charsets.UTF_8))
        val combined = ByteArray(iv.size + ciphertext.size)
        System.arraycopy(iv, 0, combined, 0, iv.size)
        System.arraycopy(ciphertext, 0, combined, iv.size, ciphertext.size)
        return Base64.encodeToString(combined, Base64.NO_WRAP)
    }

    private fun decrypt(encoded: String): String {
        val combined = Base64.decode(encoded, Base64.NO_WRAP)
        if (combined.size < GCM_IV_LENGTH + GCM_TAG_LENGTH_BYTES) {
            throw IllegalArgumentException("Encrypted value is truncated or corrupted")
        }
        val iv = combined.copyOfRange(0, GCM_IV_LENGTH)
        val ciphertext = combined.copyOfRange(GCM_IV_LENGTH, combined.size)
        val cipher = Cipher.getInstance(TRANSFORMATION)
        val spec = GCMParameterSpec(GCM_TAG_LENGTH_BITS, iv)
        cipher.init(Cipher.DECRYPT_MODE, getOrCreateSecretKey(), spec)
        val plaintextBytes = cipher.doFinal(ciphertext)
        return String(plaintextBytes, Charsets.UTF_8)
    }
}
