package com.gymfree.gymfree

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.os.Handler
import android.os.Looper
import android.os.SystemClock
import com.google.mediapipe.framework.image.BitmapImageBuilder
import com.google.mediapipe.tasks.core.BaseOptions
import com.google.mediapipe.tasks.core.Delegate
import com.google.mediapipe.tasks.vision.core.RunningMode
import com.google.mediapipe.tasks.vision.poselandmarker.PoseLandmarker
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors

/**
 * Trial pose engine: MediaPipe Pose Landmarker on the phone's GPU.
 *
 * Same 33 joints as the ML Kit detector the app ships with, so counting and
 * recording do not change. Dart sends one NV21 camera frame at a time and
 * gets back 33 x (x, y, z, visibility), x and y normalized to the upright
 * image. Frames are processed in memory only — nothing is written anywhere.
 *
 * The landmarker lives on one thread: the GPU delegate must be created and
 * used on the same thread.
 */
class PoseEngine(private val context: Context, messenger: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    private val channel = MethodChannel(messenger, "gymfree/pose").also {
        it.setMethodCallHandler(this)
    }
    private val worker = Executors.newSingleThreadExecutor()
    private val main = Handler(Looper.getMainLooper())

    private var landmarker: PoseLandmarker? = null
    private var delegate = "none"
    private var model = "full"
    private var useGpu = true
    private var slowFrames = 0
    private var frames = 0
    private var argb = IntArray(0)
    private var bitmap: Bitmap? = null
    private var lastTs = 0L

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> worker.execute {
                val r = runCatching {
                    model = call.argument<String>("model") ?: "heavy"
                    open(call.argument<Boolean>("gpu") ?: true)
                }
                main.post {
                    r.fold({ result.success(delegate) },
                        { result.error("pose_start", it.message, null) })
                }
            }
            "detect" -> {
                val bytes = call.argument<ByteArray>("bytes")
                val w = call.argument<Int>("width") ?: 0
                val h = call.argument<Int>("height") ?: 0
                val stride = call.argument<Int>("stride") ?: w
                val rot = call.argument<Int>("rotation") ?: 0
                if (bytes == null || w <= 0 || h <= 0) {
                    result.error("pose_args", "bad frame", null)
                    return
                }
                worker.execute {
                    val r = runCatching { detect(bytes, w, h, stride, rot) }
                    main.post {
                        r.fold({ result.success(it) },
                            { result.error("pose_detect", it.message, null) })
                    }
                }
            }
            "stop" -> worker.execute {
                close()
                main.post { result.success(null) }
            }
            else -> result.notImplemented()
        }
    }

    private fun build(d: Delegate): PoseLandmarker {
        val base = BaseOptions.builder()
            .setModelAssetPath("pose_landmarker_$model.task")
            .setDelegate(d)
            .build()
        val options = PoseLandmarker.PoseLandmarkerOptions.builder()
            .setBaseOptions(base)
            .setRunningMode(RunningMode.VIDEO)
            .setNumPoses(1)
            .setMinPoseDetectionConfidence(0.5f)
            .setMinPosePresenceConfidence(0.5f)
            .setMinTrackingConfidence(0.5f)
            .build()
        return PoseLandmarker.createFromOptions(context, options)
    }

    private fun open(gpu: Boolean) {
        close()
        useGpu = gpu
        slowFrames = 0
        frames = 0
        if (gpu) {
            try {
                landmarker = build(Delegate.GPU)
                delegate = "gpu"
                return
            } catch (_: Throwable) {
                // this phone's GPU cannot run it: fall through to the CPU
            }
        }
        landmarker = build(Delegate.CPU)
        delegate = "cpu"
    }

    private fun close() {
        landmarker?.close()
        landmarker = null
        delegate = "none"
        lastTs = 0L
    }

    /** NV21 (Y plane, then interleaved V/U at half resolution) to ARGB. */
    private fun toBitmap(nv21: ByteArray, w: Int, h: Int, stride: Int): Bitmap {
        if (argb.size != w * h) argb = IntArray(w * h)
        val uvStart = stride * h
        var out = 0
        for (y in 0 until h) {
            val yRow = y * stride
            val uvRow = uvStart + (y shr 1) * stride
            for (x in 0 until w) {
                val yy = (nv21[yRow + x].toInt() and 0xFF)
                val uvIdx = uvRow + (x and 1.inv())
                val v = (nv21[uvIdx].toInt() and 0xFF) - 128
                val u = (nv21[uvIdx + 1].toInt() and 0xFF) - 128
                var r = yy + ((359 * v) shr 8)
                var g = yy - ((88 * u + 183 * v) shr 8)
                var b = yy + ((454 * u) shr 8)
                if (r < 0) r = 0 else if (r > 255) r = 255
                if (g < 0) g = 0 else if (g > 255) g = 255
                if (b < 0) b = 0 else if (b > 255) b = 255
                argb[out++] = (0xFF shl 24) or (r shl 16) or (g shl 8) or b
            }
        }
        var bmp = bitmap
        if (bmp == null || bmp.width != w || bmp.height != h) {
            bmp = Bitmap.createBitmap(w, h, Bitmap.Config.ARGB_8888)
            bitmap = bmp
        }
        bmp!!.setPixels(argb, 0, w, 0, 0, w, h)
        return bmp
    }

    private fun detect(bytes: ByteArray, w: Int, h: Int, stride: Int, rot: Int): Map<String, Any> {
        val lm = landmarker ?: throw IllegalStateException("not started")
        val needed = stride * h + stride * (h / 2) - (stride - w)
        if (bytes.size < needed) throw IllegalArgumentException("frame too short: ${bytes.size} < $needed")
        val t0 = SystemClock.elapsedRealtime()
        // Turn the frame upright here (as Google's sample does) instead of asking
        // the task to: the landmarks then come back in upright-image coordinates
        // with no room for doubt about which way they were rotated.
        val raw = toBitmap(bytes, w, h, stride)
        val upright = if (rot % 360 == 0) raw else
            Bitmap.createBitmap(raw, 0, 0, w, h, Matrix().apply { postRotate(rot.toFloat()) }, false)
        val image = BitmapImageBuilder(upright).build()
        val t1 = SystemClock.elapsedRealtime()
        // video mode needs strictly increasing timestamps
        var ts = SystemClock.uptimeMillis()
        if (ts <= lastTs) ts = lastTs + 1
        lastTs = ts
        val res = lm.detectForVideo(image, ts)
        if (upright !== raw) upright.recycle()
        val t2 = SystemClock.elapsedRealtime()
        // The heavy model is steadier but only worth it while it keeps up with
        // the camera (30 frames a second). If it does not on this phone, drop
        // to the full model for the rest of the session.
        if (model == "heavy") {
            frames++
            if (t2 - t0 > 30) slowFrames++
            if (frames >= 45) {
                if (slowFrames > frames / 3) {
                    model = "full"
                    open(useGpu)
                }
                frames = 0
                slowFrames = 0
            }
        }
        val poses = res.landmarks()
        val pts = FloatArray(if (poses.isEmpty()) 0 else poses[0].size * 4)
        if (poses.isNotEmpty()) {
            var i = 0
            for (p in poses[0]) {
                pts[i++] = p.x()
                pts[i++] = p.y()
                pts[i++] = p.z()
                pts[i++] = p.visibility().orElse(0f)
            }
        }
        return mapOf(
            "points" to pts,
            "delegate" to "$delegate-$model",
            "convertMs" to (t1 - t0).toInt(),
            "inferMs" to (t2 - t1).toInt(),
        )
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
        worker.execute { close() }
        worker.shutdown()
    }
}
