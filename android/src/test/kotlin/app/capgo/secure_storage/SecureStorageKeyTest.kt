package app.capgo.secure_storage

import org.junit.Assert.assertEquals
import org.junit.Assert.assertNotEquals
import org.junit.Assert.assertTrue
import org.junit.Test

class SecureStorageKeyTest {

    @Test
    fun storageKeySeparatesOverlappingPrefixes() {
        val keyA = SecureStorage.storageKey("app", "_token")
        val keyB = SecureStorage.storageKey("app_", "token")

        assertNotEquals(keyA, keyB)
        assertTrue(keyA.startsWith(SecureStorage.storagePrefix("app")))
        assertTrue(keyB.startsWith(SecureStorage.storagePrefix("app_")))
        assertEquals("_token", keyA.removePrefix(SecureStorage.storagePrefix("app")))
        assertEquals("token", keyB.removePrefix(SecureStorage.storagePrefix("app_")))
    }

    @Test
    fun storageKeySupportsEmptyPrefix() {
        val namespace = SecureStorage.storagePrefix("")
        val stored = SecureStorage.storageKey("", "session")

        assertEquals("0::", namespace)
        assertEquals("0::session", stored)
        assertEquals("session", stored.removePrefix(namespace))
    }
}
