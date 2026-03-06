package com.example.ecommerce_ui

import android.content.Intent
import android.net.Uri
import androidx.core.content.FileProvider
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.ecommerce_ui/whatsapp"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "shareToWhatsApp") {
                val phoneNumber = call.argument<String>("phoneNumber") ?: ""
                val imagePaths = call.argument<List<String>>("imagePaths") ?: emptyList()
                
                try {
                    shareToWhatsApp(phoneNumber, imagePaths)
                    result.success(true)
                } catch (e: Exception) {
                    result.error("ERROR", "Failed to share to WhatsApp: ${e.message}", null)
                }
            } else {
                result.notImplemented()
            }
        }
    }

    private fun shareToWhatsApp(phoneNumber: String, imagePaths: List<String>) {
        try {
            val intent = Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                type = "image/*"
                setPackage("com.whatsapp") // Directly target WhatsApp
                
                // Add images using FileProvider (required for Android 10+)
                val imageUris = ArrayList<Uri>()
                for (imagePath in imagePaths) {
                    val file = File(imagePath)
                    if (file.exists()) {
                        val uri = FileProvider.getUriForFile(
                            this@MainActivity,
                            "${applicationContext.packageName}.fileprovider",
                            file
                        )
                        imageUris.add(uri)
                    }
                }
                
                if (imageUris.isNotEmpty()) {
                    putParcelableArrayListExtra(Intent.EXTRA_STREAM, imageUris)
                    putExtra(Intent.EXTRA_TEXT, "Custom design images")
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                    addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                    
                    startActivity(intent)
                } else {
                    // If no images, just open WhatsApp with phone number
                    val whatsappUrl = "whatsapp://send?phone=$phoneNumber"
                    val uri = Uri.parse(whatsappUrl)
                    val openIntent = Intent(Intent.ACTION_VIEW, uri)
                    openIntent.setPackage("com.whatsapp")
                    startActivity(openIntent)
                }
            }
        } catch (e: Exception) {
            // If WhatsApp is not installed or fails, try WhatsApp Business
            try {
                val intent = Intent(Intent.ACTION_SEND_MULTIPLE).apply {
                    type = "image/*"
                    setPackage("com.whatsapp.w4b") // WhatsApp Business
                    
                    val imageUris = ArrayList<Uri>()
                    for (imagePath in imagePaths) {
                        val file = File(imagePath)
                        if (file.exists()) {
                            val uri = FileProvider.getUriForFile(
                                this@MainActivity,
                                "${applicationContext.packageName}.fileprovider",
                                file
                            )
                            imageUris.add(uri)
                        }
                    }
                    
                    if (imageUris.isNotEmpty()) {
                        putParcelableArrayListExtra(Intent.EXTRA_STREAM, imageUris)
                        putExtra(Intent.EXTRA_TEXT, "Custom design images")
                        addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
                        addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION)
                        startActivity(intent)
                    }
                }
            } catch (e2: Exception) {
                throw Exception("WhatsApp not installed or failed to open: ${e2.message}")
            }
        }
    }
}
