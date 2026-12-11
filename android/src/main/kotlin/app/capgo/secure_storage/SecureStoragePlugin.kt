package app.capgo.secure_storage

import com.getcapacitor.JSArray
import com.getcapacitor.JSObject
import com.getcapacitor.Plugin
import com.getcapacitor.PluginCall
import com.getcapacitor.PluginMethod
import com.getcapacitor.annotation.CapacitorPlugin
import org.json.JSONObject

@CapacitorPlugin(name = "SecureStorage")
class SecureStoragePlugin : Plugin() {

    private val pluginVersion = "9.0.0"
    private lateinit var implementation: SecureStorage

    override fun load() {
        implementation = SecureStorage(context)
    }

    private fun storage(): SecureStorage {
        if (!::implementation.isInitialized) {
            implementation = SecureStorage(context)
        }
        return implementation
    }

    @PluginMethod
    fun set(call: PluginCall) {
        val key = call.getString("key")
        if (key.isNullOrEmpty()) {
            call.reject("Missing or empty required parameter: key")
            return
        }
        val value = call.getString("value")
        if (value == null) {
            call.reject("Missing required parameter: value")
            return
        }
        val prefix = call.getString("prefix")

        try {
            storage().set(key, value, prefix)
            call.resolve()
        } catch (e: Exception) {
            call.reject(e.message ?: "Failed to store secure value", e)
        }
    }

    @PluginMethod
    fun get(call: PluginCall) {
        val key = call.getString("key")
        if (key.isNullOrEmpty()) {
            call.reject("Missing or empty required parameter: key")
            return
        }
        val prefix = call.getString("prefix")

        try {
            val value = storage().get(key, prefix)
            val ret = JSObject()
            if (value != null) {
                ret.put("value", value)
            } else {
                ret.put("value", JSONObject.NULL)
            }
            call.resolve(ret)
        } catch (e: Exception) {
            call.reject(e.message ?: "Failed to retrieve secure value", e)
        }
    }

    @PluginMethod
    fun remove(call: PluginCall) {
        val key = call.getString("key")
        if (key.isNullOrEmpty()) {
            call.reject("Missing or empty required parameter: key")
            return
        }
        val prefix = call.getString("prefix")

        try {
            storage().remove(key, prefix)
            call.resolve()
        } catch (e: Exception) {
            call.reject(e.message ?: "Failed to remove secure value", e)
        }
    }

    @PluginMethod
    fun clear(call: PluginCall) {
        val prefix = call.getString("prefix")

        try {
            storage().clear(prefix)
            call.resolve()
        } catch (e: Exception) {
            call.reject(e.message ?: "Failed to clear secure storage", e)
        }
    }

    @PluginMethod
    fun keys(call: PluginCall) {
        val prefix = call.getString("prefix")

        try {
            val storedKeys = storage().keys(prefix)
            val ret = JSObject().apply {
                put("keys", JSArray(storedKeys))
            }
            call.resolve(ret)
        } catch (e: Exception) {
            call.reject(e.message ?: "Failed to list secure storage keys", e)
        }
    }

    @PluginMethod
    fun setKeyPrefix(call: PluginCall) {
        val prefix = call.getString("prefix")
        if (prefix == null) {
            call.reject("Missing required parameter: prefix")
            return
        }

        storage().setKeyPrefix(prefix)
        call.resolve()
    }

    @PluginMethod
    fun getKeyPrefix(call: PluginCall) {
        val ret = JSObject().apply {
            put("prefix", storage().getKeyPrefix())
        }
        call.resolve(ret)
    }

    @PluginMethod
    fun getPluginVersion(call: PluginCall) {
        val ret = JSObject().apply {
            put("version", pluginVersion)
        }
        call.resolve(ret)
    }
}
