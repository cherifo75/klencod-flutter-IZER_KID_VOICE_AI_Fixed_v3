package com.izer.izer_kid_voice_ai

import android.Manifest
import android.content.pm.PackageManager
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioRecord
import android.media.AudioTrack
import android.media.MediaRecorder
import android.os.Build
import android.os.Process
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.max

class MainActivity : FlutterActivity() {
    private val channelName = "com.izer.kidvoice/audio"
    private var audioRecord: AudioRecord? = null
    private var audioTrack: AudioTrack? = null
    @Volatile private var running = false
    @Volatile private var playbackRate = 1.28f
    private var audioThread: Thread? = null
    private var pendingStartResult: MethodChannel.Result? = null
    private val permissionRequestCode = 701

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "start" -> {
                        val pitch = (call.argument<Double>("pitch") ?: 1.28).toFloat()
                        playbackRate = pitch.coerceIn(1.05f, 1.65f)
                        if (checkSelfPermission(Manifest.permission.RECORD_AUDIO) ==
                            PackageManager.PERMISSION_GRANTED) {
                            startAudio(result)
                        } else {
                            pendingStartResult = result
                            requestPermissions(
                                arrayOf(Manifest.permission.RECORD_AUDIO),
                                permissionRequestCode
                            )
                        }
                    }
                    "stop" -> {
                        stopAudio()
                        result.success(null)
                    }
                    "setPitch" -> {
                        val pitch = (call.argument<Double>("pitch") ?: 1.28).toFloat()
                        playbackRate = pitch.coerceIn(1.05f, 1.65f)
                        try {
                            audioTrack?.playbackRate = (SAMPLE_RATE * playbackRate).toInt()
                        } catch (_: Exception) {
                            // The next audio session will apply the selected rate.
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onRequestPermissionsResult(
        requestCode: Int,
        permissions: Array<out String>,
        grantResults: IntArray
    ) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == permissionRequestCode) {
            val callback = pendingStartResult
            pendingStartResult = null
            if (grantResults.isNotEmpty() &&
                grantResults[0] == PackageManager.PERMISSION_GRANTED) {
                if (callback != null) startAudio(callback)
            } else {
                callback?.error(
                    "MIC_PERMISSION_DENIED",
                    "يجب السماح باستخدام الميكروفون لتغيير الصوت.",
                    null
                )
            }
        }
    }

    @Synchronized
    private fun startAudio(result: MethodChannel.Result) {
        if (running) {
            result.success(true)
            return
        }
        try {
            val minIn = AudioRecord.getMinBufferSize(
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )
            val minOut = AudioTrack.getMinBufferSize(
                SAMPLE_RATE,
                AudioFormat.CHANNEL_OUT_MONO,
                AudioFormat.ENCODING_PCM_16BIT
            )
            if (minIn <= 0 || minOut <= 0) {
                result.error("AUDIO_UNAVAILABLE", "الجهاز لا يدعم إعداد الصوت المطلوب.", null)
                return
            }

            val bufferSize = max(max(minIn, minOut) * 2, 4096)
            val recorder = AudioRecord(
                MediaRecorder.AudioSource.MIC,
                SAMPLE_RATE,
                AudioFormat.CHANNEL_IN_MONO,
                AudioFormat.ENCODING_PCM_16BIT,
                bufferSize
            )
            if (recorder.state != AudioRecord.STATE_INITIALIZED) {
                recorder.release()
                result.error("MIC_INIT_FAILED", "تعذر تشغيل الميكروفون على هذا الجهاز.", null)
                return
            }

            val attributes = AudioAttributes.Builder()
                .setUsage(AudioAttributes.USAGE_MEDIA)
                .setContentType(AudioAttributes.CONTENT_TYPE_SPEECH)
                .build()
            val format = AudioFormat.Builder()
                .setSampleRate(SAMPLE_RATE)
                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                .build()

            val track = AudioTrack.Builder()
                .setAudioAttributes(attributes)
                .setAudioFormat(format)
                .setTransferMode(AudioTrack.MODE_STREAM)
                .setBufferSizeInBytes(bufferSize)
                .build()

            if (track.state != AudioTrack.STATE_INITIALIZED) {
                recorder.release()
                track.release()
                result.error("OUTPUT_INIT_FAILED", "تعذر تشغيل مخرج الصوت.", null)
                return
            }

            audioRecord = recorder
            audioTrack = track
            track.playbackRate = (SAMPLE_RATE * playbackRate).toInt()
            recorder.startRecording()
            track.play()
            running = true

            audioThread = Thread {
                Process.setThreadPriority(Process.THREAD_PRIORITY_AUDIO)
                val buffer = ShortArray(1024)
                while (running) {
                    val read = try {
                        recorder.read(buffer, 0, buffer.size, AudioRecord.READ_BLOCKING)
                    } catch (_: Exception) {
                        -1
                    }
                    if (read > 0 && running) {
                        var offset = 0
                        while (offset < read && running) {
                            val written = try {
                                track.write(buffer, offset, read - offset, AudioTrack.WRITE_BLOCKING)
                            } catch (_: Exception) {
                                -1
                            }
                            if (written <= 0) break
                            offset += written
                        }
                    } else if (read < 0) {
                        break
                    }
                }
            }.apply {
                name = "IzerLiveAudio"
                start()
            }
            result.success(true)
        } catch (e: SecurityException) {
            stopAudio()
            result.error("MIC_PERMISSION_DENIED", "إذن الميكروفون غير متاح.", e.message)
        } catch (e: Exception) {
            stopAudio()
            result.error("AUDIO_START_FAILED", e.message ?: "تعذر بدء معالجة الصوت.", null)
        }
    }

    @Synchronized
    private fun stopAudio() {
        running = false
        try { audioRecord?.stop() } catch (_: Exception) {}
        try { audioTrack?.pause() } catch (_: Exception) {}
        try { audioTrack?.flush() } catch (_: Exception) {}
        try { audioThread?.join(500) } catch (_: InterruptedException) {
            Thread.currentThread().interrupt()
        }
        try { audioRecord?.release() } catch (_: Exception) {}
        try { audioTrack?.release() } catch (_: Exception) {}
        audioRecord = null
        audioTrack = null
        audioThread = null
    }

    override fun onDestroy() {
        stopAudio()
        super.onDestroy()
    }

    companion object {
        private const val SAMPLE_RATE = 44100
    }
}
