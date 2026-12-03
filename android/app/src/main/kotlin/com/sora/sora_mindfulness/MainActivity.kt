package com.sora.sora_mindfulness

import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import kotlin.math.PI
import kotlin.math.sin
import kotlin.math.tanh
import kotlin.random.Random

class MainActivity : FlutterActivity() {
    private val channelName = "sora/audio_engine"
    private var audioEngine: SoraAudioEngine? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val engine = SoraAudioEngine()
        audioEngine = engine

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "update" -> {
                        val playing = call.argument<Boolean>("playing") ?: false
                        val masterGain = call.argument<Double>("masterGain") ?: 1.0
                        val songId = call.argument<String>("songId") ?: "none"
                        val songVolume = call.argument<Double>("songVolume") ?: 0.0
                        @Suppress("UNCHECKED_CAST")
                        val layers = call.argument<Map<String, Double>>("layers") ?: emptyMap()
                        engine.updateState(
                            playing = playing,
                            masterGain = masterGain.toFloat(),
                            songId = songId,
                            songVolume = songVolume.toFloat(),
                            layers = layers
                        )
                        result.success(true)
                    }
                    "stop" -> {
                        engine.stop()
                        result.success(true)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    override fun onDestroy() {
        audioEngine?.release()
        audioEngine = null
        super.onDestroy()
    }
}

private class SoraAudioEngine {
    private val sampleRate = 24000
    private val bufferFrames = 1024

    @Volatile private var isRunning = false
    @Volatile private var isPlaying = false
    @Volatile private var targetMasterGain = 1.0f
    @Volatile private var currentSongId = "none"
    @Volatile private var targetSongVol = 0.0f

    @Volatile private var targetRain = 0.0f
    @Volatile private var targetFire = 0.0f
    @Volatile private var targetForest = 0.0f
    @Volatile private var targetOcean = 0.0f
    @Volatile private var targetBowl = 0.0f
    @Volatile private var targetBrown = 0.0f

    private var workerThread: Thread? = null
    private var audioTrack: AudioTrack? = null

    fun updateState(
        playing: Boolean,
        masterGain: Float,
        songId: String,
        songVolume: Float,
        layers: Map<String, Double>
    ) {
        targetMasterGain = masterGain.coerceIn(0f, 1f)
        currentSongId = songId
        targetSongVol = songVolume.coerceIn(0f, 1f)
        targetRain = (layers["rain"] ?: 0.0).toFloat().coerceIn(0f, 1f)
        targetFire = (layers["fireplace"] ?: 0.0).toFloat().coerceIn(0f, 1f)
        targetForest = (layers["forest"] ?: 0.0).toFloat().coerceIn(0f, 1f)
        targetOcean = (layers["ocean"] ?: 0.0).toFloat().coerceIn(0f, 1f)
        targetBowl = (layers["bowl"] ?: 0.0).toFloat().coerceIn(0f, 1f)
        targetBrown = (layers["brown"] ?: 0.0).toFloat().coerceIn(0f, 1f)

        val hasAnyAudio = playing && (
            targetSongVol > 0.01f ||
            targetRain > 0.01f ||
            targetFire > 0.01f ||
            targetForest > 0.01f ||
            targetOcean > 0.01f ||
            targetBowl > 0.01f ||
            targetBrown > 0.01f
        )
        isPlaying = hasAnyAudio
        if (hasAnyAudio) {
            ensureStarted()
        }
    }

    @Synchronized
    private fun ensureStarted() {
        if (isRunning) return
        isRunning = true

        val minBuf = AudioTrack.getMinBufferSize(
            sampleRate,
            AudioFormat.CHANNEL_OUT_STEREO,
            AudioFormat.ENCODING_PCM_16BIT
        ).coerceAtLeast(bufferFrames * 4)

        val track = AudioTrack.Builder()
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_MEDIA)
                    .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                    .build()
            )
            .setAudioFormat(
                AudioFormat.Builder()
                    .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                    .setSampleRate(sampleRate)
                    .setChannelMask(AudioFormat.CHANNEL_OUT_STEREO)
                    .build()
            )
            .setBufferSizeInBytes(minBuf * 2)
            .setTransferMode(AudioTrack.MODE_STREAM)
            .build()

        audioTrack = track
        track.play()

        workerThread = Thread({ renderLoop(track) }, "SoraAudioDSP").apply {
            priority = Thread.MAX_PRIORITY
            start()
        }
    }

    private fun renderLoop(track: AudioTrack) {
        val pcm = ShortArray(bufferFrames * 2)
        val rng = Random(42)

        // Smooth gains to prevent clicks
        var gMaster = 0f
        var gRain = 0f
        var gFire = 0f
        var gForest = 0f
        var gOcean = 0f
        var gBowl = 0f
        var gBrown = 0f
        var gSong = 0f

        // Filter states
        var pinkB0 = 0f
        var pinkB1 = 0f
        var pinkB2 = 0f
        var brownState = 0f
        var fireLP = 0f
        var windLP = 0f
        var windLP2 = 0f
        var oceanLP = 0f
        var crackleEnv = 0f
        var dropEnv = 0f
        var dropPhase = 0.0
        var dropFreq = 1800.0

        var sampleIndex = 0L
        val twoPi = 2.0 * PI

        // Warm harmonic chord progressions (Hz)
        val stillWatersChords = arrayOf(
            doubleArrayOf(174.61, 220.00, 261.63, 329.63), // Fmaj7
            doubleArrayOf(164.81, 196.00, 246.94, 293.66), // Em7
            doubleArrayOf(146.83, 174.61, 220.00, 261.63), // Dm7
            doubleArrayOf(130.81, 196.00, 246.94, 293.66)  // Cmaj9
        )
        val moonlitChords = arrayOf(
            doubleArrayOf(130.81, 164.81, 196.00, 246.94), // Cmaj7
            doubleArrayOf(110.00, 164.81, 196.00, 246.94), // Am9
            doubleArrayOf(116.54, 174.61, 220.00, 261.63), // F/Bb dreamy
            doubleArrayOf(146.83, 196.00, 220.00, 293.66)  // Gsus2/D
        )
        val morningMistChords = arrayOf(
            doubleArrayOf(196.00, 246.94, 293.66, 369.99), // Gmaj7
            doubleArrayOf(164.81, 246.94, 293.66, 329.63), // Em7
            doubleArrayOf(130.81, 196.00, 246.94, 329.63), // Cmaj7
            doubleArrayOf(146.83, 220.00, 293.66, 369.99)  // D6/9
        )

        val chordPhases = DoubleArray(4)
        var melodyPhase = 0.0
        var melodyEnv = 0.0
        var melodyFreq = 523.25
        var bowlPhase1 = 0.0
        var bowlPhase2 = 0.0
        var bowlPhase3 = 0.0

        while (isRunning) {
            val playingTarget = if (isPlaying) targetMasterGain else 0f
            val songId = currentSongId

            for (i in 0 until bufferFrames) {
                val t = sampleIndex.toDouble() / sampleRate.toDouble()
                sampleIndex++

                // Smooth parameter slewing
                gMaster += (playingTarget - gMaster) * 0.002f
                gRain += (targetRain - gRain) * 0.002f
                gFire += (targetFire - gFire) * 0.002f
                gForest += (targetForest - gForest) * 0.002f
                gOcean += (targetOcean - gOcean) * 0.002f
                gBowl += (targetBowl - gBowl) * 0.002f
                gBrown += (targetBrown - gBrown) * 0.002f
                gSong += (targetSongVol - gSong) * 0.002f

                val white = (rng.nextFloat() * 2f - 1f)

                // Shared pink noise
                pinkB0 = 0.99765f * pinkB0 + white * 0.0990460f
                pinkB1 = 0.96300f * pinkB1 + white * 0.2965164f
                pinkB2 = 0.57000f * pinkB2 + white * 1.0526913f
                val pink = (pinkB0 + pinkB1 + pinkB2 + white * 0.1848f) * 0.16f

                var left = 0f
                var right = 0f

                // 1. Soft Rain (pink bed + subtle raindrops)
                if (gRain > 0.002f) {
                    if (rng.nextFloat() < 0.00055f) {
                        dropEnv = 0.22f + rng.nextFloat() * 0.18f
                        dropFreq = 1200.0 + rng.nextDouble() * 1400.0
                    }
                    dropEnv *= 0.992f
                    dropPhase += twoPi * dropFreq / sampleRate
                    val drop = (sin(dropPhase) * dropEnv).toFloat()
                    val rainSig = (pink * 0.95f + drop * 0.25f) * gRain * 0.65f
                    left += rainSig
                    right += rainSig * 0.96f
                }

                // 2. Warm Hearth (deep rumble + gentle organic crackles)
                if (gFire > 0.002f) {
                    fireLP += (white - fireLP) * 0.025f
                    if (rng.nextFloat() < 0.0009f) {
                        crackleEnv = 0.35f + rng.nextFloat() * 0.45f
                    }
                    crackleEnv *= 0.975f
                    val crackle = white * crackleEnv * 0.25f
                    val fireSig = (fireLP * 1.6f + crackle) * gFire * 0.55f
                    left += fireSig
                    right += fireSig
                }

                // 3. Pine Wind (slowly swaying breeze)
                if (gForest > 0.002f) {
                    val lfo = (0.55 + 0.45 * sin(twoPi * 0.11 * t)).toFloat()
                    windLP += (pink - windLP) * (0.015f + 0.035f * lfo)
                    windLP2 += (windLP - windLP2) * 0.06f
                    val windSig = windLP2 * (0.6f + 0.6f * lfo) * gForest * 1.15f
                    val pan = (0.5 + 0.2 * sin(twoPi * 0.07 * t)).toFloat()
                    left += windSig * pan * 1.4f
                    right += windSig * (1f - pan) * 1.4f
                }

                // 4. Distant Tide (slow ocean surf)
                if (gOcean > 0.002f) {
                    val wave = (0.5 + 0.5 * sin(twoPi * 0.085 * t)).toFloat()
                    val surf = wave * wave
                    oceanLP += (pink - oceanLP) * (0.02f + 0.08f * surf)
                    val oceanSig = oceanLP * (0.35f + 1.25f * surf) * gOcean * 0.85f
                    left += oceanSig
                    right += oceanSig * 0.98f
                }

                // 5. Tibetan Singing Bowl (432 Hz resonant harmonic shimmer)
                if (gBowl > 0.002f) {
                    val beat = (0.68 + 0.32 * sin(twoPi * 0.22 * t)).toFloat()
                    bowlPhase1 += twoPi * 216.0 / sampleRate
                    bowlPhase2 += twoPi * 432.6 / sampleRate
                    bowlPhase3 += twoPi * 648.0 / sampleRate
                    val bowl = (
                        sin(bowlPhase1) * 0.55 +
                        sin(bowlPhase2) * 0.32 +
                        sin(bowlPhase3) * 0.13
                    ).toFloat() * beat * gBowl * 0.28f
                    left += bowl
                    right += bowl * 0.95f
                }

                // 6. Deep Brown Noise
                if (gBrown > 0.002f) {
                    brownState = (brownState + white * 0.028f) * 0.996f
                    val brownSig = brownState.coerceIn(-1f, 1f) * gBrown * 0.72f
                    left += brownSig
                    right += brownSig
                }

                // 7. Generative Calm Ambient Songs (Lush stereo pads + soft chimes)
                if (gSong > 0.002f && songId != "none") {
                    val chords = when (songId) {
                        "moonlit_drift" -> moonlitChords
                        "morning_mist" -> morningMistChords
                        else -> stillWatersChords
                    }
                    val chordSeconds = when (songId) {
                        "moonlit_drift" -> 8.0
                        "morning_mist" -> 5.0
                        else -> 6.5
                    }
                    val chordPos = t / chordSeconds
                    val chordIdx = (chordPos.toInt()) % chords.size
                    val localPhase = chordPos - chordPos.toInt()
                    val chordEnv = sin(localPhase * PI).coerceIn(0.0, 1.0)
                    val activeChord = chords[chordIdx]

                    var padL = 0.0
                    var padR = 0.0
                    for (c in 0 until 4) {
                        val freq = activeChord[c]
                        val detune = if (c % 2 == 0) 1.0015 else 0.9985
                        chordPhases[c] += twoPi * freq * detune / sampleRate
                        val voice = sin(chordPhases[c]) * 0.75 + sin(chordPhases[c] * 2.0) * 0.14
                        if (c % 2 == 0) padL += voice else padR += voice
                    }

                    // Gentle periodic bell/harp note on top of pad
                    val noteTriggerPeriod = if (songId == "morning_mist") 2.5 else 3.25
                    val mod = t % noteTriggerPeriod
                    if (mod < 0.0005) {
                        val pick = activeChord[rng.nextInt(activeChord.size)] * 2.0
                        melodyFreq = pick
                        melodyEnv = 0.34
                    }
                    melodyEnv *= 0.99962
                    melodyPhase += twoPi * melodyFreq / sampleRate
                    val bell = (sin(melodyPhase) + 0.25 * sin(melodyPhase * 2.0)) * melodyEnv

                    val songL = ((padL * 0.28 + padR * 0.12) * (0.45 + 0.55 * chordEnv) + bell * 0.24).toFloat() * gSong * 0.42f
                    val songR = ((padR * 0.28 + padL * 0.12) * (0.45 + 0.55 * chordEnv) + bell * 0.20).toFloat() * gSong * 0.42f
                    left += songL
                    right += songR
                }

                // Soft analog saturation limiter + master gain
                val outL = (tanh((left * gMaster * 1.15f).toDouble()) * 30000.0).toInt().toShort()
                val outR = (tanh((right * gMaster * 1.15f).toDouble()) * 30000.0).toInt().toShort()
                pcm[i * 2] = outL
                pcm[i * 2 + 1] = outR
            }

            if (gMaster < 0.0005f && !isPlaying) {
                try {
                    Thread.sleep(60)
                } catch (_: InterruptedException) {
                    break
                }
            } else {
                track.write(pcm, 0, pcm.size)
            }
        }
    }

    fun stop() {
        isPlaying = false
    }

    @Synchronized
    fun release() {
        isRunning = false
        isPlaying = false
        try {
            workerThread?.interrupt()
            workerThread?.join(300)
        } catch (_: Exception) {
        }
        workerThread = null
        try {
            audioTrack?.stop()
            audioTrack?.release()
        } catch (_: Exception) {
        }
        audioTrack = null
    }
}
