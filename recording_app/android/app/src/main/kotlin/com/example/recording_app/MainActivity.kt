package com.example.recording_app

import android.app.NotificationChannel
import android.app.NotificationManager
import android.content.Context
import android.content.Intent
import android.media.projection.MediaProjectionManager
import android.os.Build
import android.os.Bundle
import android.app.Activity
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity: FlutterActivity() {
    private val CHANNEL = "com.example.recording_app/audio"
    private val REQUEST_CODE_MEDIA_PROJECTION = 1001
    private var pendingResult: MethodChannel.Result? = null
    private var pendingPath: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            when (call.method) {
                "startInternalRecording" -> {
                    if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                        pendingPath = call.argument<String>("path")
                        val projectionManager = getSystemService(Context.MEDIA_PROJECTION_SERVICE) as MediaProjectionManager
                        val intent = projectionManager.createScreenCaptureIntent()
                        startActivityForResult(intent, REQUEST_CODE_MEDIA_PROJECTION)
                        pendingResult = result
                    } else {
                        result.error("UNSUPPORTED", "Internal recording requires Android 10+", null)
                    }
                }
                "stopRecording" -> {
                    val intent = Intent(this, RecorderService::class.java)
                    intent.action = "STOP"
                    startService(intent)
                    result.success(true)
                }
                "startMicRecording" -> {
                    val intent = Intent(this, RecorderService::class.java)
                    intent.action = "START_MIC"
                    val path = call.argument<String>("path")
                    intent.putExtra("path", path)
                    startService(intent)
                    result.success(true)
                }
                else -> result.notImplemented()
            }
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        if (requestCode == REQUEST_CODE_MEDIA_PROJECTION) {
            if (resultCode == Activity.RESULT_OK && data != null) {
                val intent = Intent(this, RecorderService::class.java)
                intent.action = "START_INTERNAL"
                intent.putExtra("resultCode", resultCode)
                intent.putExtra("data", data)
                if (pendingPath != null) {
                    intent.putExtra("path", pendingPath)
                }
                startService(intent)
                pendingResult?.success(true)
            } else {
                pendingResult?.error("DENIED", "Media Projection permission denied", null)
            }
            pendingResult = null
            pendingPath = null
        }
    }
}
