package com.example.exambro_flutter

import android.view.WindowManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    // Channel name HARUS SAMA dengan yang di Flutter
    private val CHANNEL = "com.exambro.app/kiosk_mode"

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Setup Method Channel
        MethodChannel(flutterEngine!!.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
            call, result ->
            when (call.method) {
                // --- Kiosk Mode ---
                "startLockTask" -> {
                    startLockTask() // Fungsi bawaan Android
                    result.success(true)
                }
                "stopLockTask" -> {
                    stopLockTask() // Fungsi bawaan Android
                    result.success(true)
                }
                // --- Screen Secure ---
                "setScreenSecure" -> {
                    // Mengatur FLAG_SECURE pada jendela (blokir screenshot/screen recording)
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    result.success(true)
                }
                "clearScreenSecure" -> {
                    // Menghapus FLAG_SECURE dari jendela
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                    result.success(true)
                }
                else -> {
                    result.notImplemented()
                }
            }
        }
    }
    
    // Opsional: Implementasi untuk menangani tombol 'Back'
    override fun onBackPressed() {
        // Mengabaikan tombol back saat berada dalam Lock Task Mode
        // Catatan: Lock Task Mode akan secara otomatis memblokir tombol back
        // sehingga tidak perlu override khusus di sini.
        // Biarkan kosong atau pangil super untuk behavior normal di luar lock task.
        super.onBackPressed()
    }
}