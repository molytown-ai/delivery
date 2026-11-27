package com.mogomunch.delivery

import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.biometric.BiometricManager
import androidx.biometric.BiometricPrompt
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterFragmentActivity() {
    private var pendingBiometricResult: MethodChannel.Result? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        Notifications.createNotificationChannels(this)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val binaryMessenger = flutterEngine.dartExecutor.binaryMessenger

        MethodChannel(binaryMessenger, "com.sixamtech/background_service").apply {
            setMethodCallHandler { method, result ->
                if (method.method == "startService") {
                    val callbackRawHandle = method.arguments as Long
                    BackgroundService.startService(this@MainActivity, callbackRawHandle)
                    result.success(null)
                }else if (method.method == "stopService") {
                    Intent(this@MainActivity, BackgroundService::class.java).apply {
                        stopService(this)
                    }
                } else {
                    result.notImplemented()
                }
            }
        }


        MethodChannel(binaryMessenger, "com.sixamtech/biometric").apply {
            setMethodCallHandler { method, result ->
                when (method.method) {
                    "isAvailable" -> {
                        val manager = BiometricManager.from(this@MainActivity)
                        result.success(manager.canAuthenticate(BiometricManager.Authenticators.BIOMETRIC_WEAK or BiometricManager.Authenticators.DEVICE_CREDENTIAL) == BiometricManager.BIOMETRIC_SUCCESS)
                    }
                    "authenticate" -> {
                        val executor = ContextCompat.getMainExecutor(this@MainActivity)
                        pendingBiometricResult?.error("BIO_BUSY", "Another authentication is in progress", null)
                        pendingBiometricResult = result
                        val prompt = BiometricPrompt(this@MainActivity, executor, object : BiometricPrompt.AuthenticationCallback() {
                            override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                                super.onAuthenticationSucceeded(authResult)
                                pendingBiometricResult?.success(true)
                                pendingBiometricResult = null
                            }
                            override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                                super.onAuthenticationError(errorCode, errString)
                                pendingBiometricResult?.success(false)
                                pendingBiometricResult = null
                            }
                            override fun onAuthenticationFailed() {
                                super.onAuthenticationFailed()
                            }
                        })
                        val info = BiometricPrompt.PromptInfo.Builder()
                            .setTitle("Biometric Login")
                            .setSubtitle("Authenticate to continue")
                            .setAllowedAuthenticators(BiometricManager.Authenticators.BIOMETRIC_WEAK or BiometricManager.Authenticators.DEVICE_CREDENTIAL)
                            .build()
                        try {
                            prompt.authenticate(info)
                        } catch (e: Exception) {
                            pendingBiometricResult?.error("BIO_ERROR", e.message, null)
                            pendingBiometricResult = null
                        }
                    }
                    else -> result.notImplemented()
                }
            }
        }

        MethodChannel(binaryMessenger, "com.sixamtech/app_retain").apply {
            setMethodCallHandler { method, result ->
                if (method.method == "sendToBackground") {
                    moveTaskToBack(true)
                    result.success(null)
                } else {
                    result.notImplemented()
                }
            }
        }
    }
}
