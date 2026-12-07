package com.snapplate.spike

import android.graphics.Bitmap
import android.graphics.ImageDecoder
import android.net.Uri
import android.os.Build
import android.os.Bundle
import android.provider.MediaStore
import android.util.Log
import androidx.activity.ComponentActivity
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.compose.setContent
import androidx.activity.enableEdgeToEdge
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.material3.Button
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import com.snapplate.spike.ui.theme.SnapplateSpikeTheme
import kotlinx.coroutines.launch

private const val TAG = "SnapplateSpike"

/** Spikes S5 (#6) and S12 (#22): pick a photo, send it to Gemini, show the raw JSON. */
class MainActivity : ComponentActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        enableEdgeToEdge()
        setContent {
            SnapplateSpikeTheme {
                Scaffold(modifier = Modifier.fillMaxSize()) { innerPadding ->
                    SpikeScreen(Modifier.padding(innerPadding))
                }
            }
        }
    }
}

@Composable
private fun SpikeScreen(modifier: Modifier = Modifier) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var status by remember { mutableStateOf("Escolhe uma foto para enviar ao Gemini via Firebase AI Logic.") }
    var busy by remember { mutableStateOf(false) }

    // S5: Firebase AI Logic; S12: our backend (with or without App Check token).
    var mode by remember { mutableStateOf(Mode.FIREBASE_AI_LOGIC) }

    val picker = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri: Uri? ->
        if (uri == null) return@rememberLauncherForActivityResult
        busy = true
        status = "A enviar (${mode.label})…"
        scope.launch {
            val started = System.currentTimeMillis()
            status = try {
                val json = when (mode) {
                    Mode.FIREBASE_AI_LOGIC -> IngredientRecognizer.recognize(loadBitmap(context.contentResolver, uri))
                    Mode.BACKEND, Mode.BACKEND_NO_TOKEN -> {
                        val bytes = context.contentResolver.openInputStream(uri)!!.use { it.readBytes() }
                        val mime = context.contentResolver.getType(uri) ?: "image/jpeg"
                        BackendClient.identify(bytes, mime, withAppCheck = mode == Mode.BACKEND)
                    }
                }
                val seconds = (System.currentTimeMillis() - started) / 1000.0
                Log.i(TAG, "OK [${mode.label}] in ${seconds}s: $json")
                "OK [${mode.label}] em ${"%.1f".format(seconds)} s\n\n$json"
            } catch (e: Exception) {
                val seconds = (System.currentTimeMillis() - started) / 1000.0
                Log.e(TAG, "Request failed [${mode.label}] after ${seconds}s", e)
                "ERRO [${mode.label}] (${e::class.simpleName}):\n${e.message}"
            }
            busy = false
        }
    }

    Column(
        modifier = modifier.padding(16.dp).verticalScroll(rememberScrollState()),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Text("Snapplate — spikes S5 / S12", style = MaterialTheme.typography.titleLarge)
        Text("Backend: ${BuildConfig.BACKEND_URL}", style = MaterialTheme.typography.bodySmall)
        Mode.entries.forEach { option ->
            Button(
                enabled = !busy,
                onClick = {
                    mode = option
                    picker.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly))
                },
            ) { Text(option.label) }
        }
        Text(status, style = MaterialTheme.typography.bodySmall)
    }
}

private enum class Mode(val label: String) {
    FIREBASE_AI_LOGIC("Escolher foto"),
    BACKEND("Backend S12"),
    BACKEND_NO_TOKEN("Backend sem token"),
}

private fun loadBitmap(resolver: android.content.ContentResolver, uri: Uri): Bitmap =
    if (Build.VERSION.SDK_INT >= 28) {
        ImageDecoder.decodeBitmap(ImageDecoder.createSource(resolver, uri)) { decoder, _, _ ->
            decoder.allocator = ImageDecoder.ALLOCATOR_SOFTWARE
            decoder.setTargetSampleSize(2) // phone photos are large; half size is enough for recognition
        }
    } else {
        @Suppress("DEPRECATION")
        MediaStore.Images.Media.getBitmap(resolver, uri)
    }
