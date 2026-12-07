package com.snapplate.spike

import android.util.Base64
import com.google.firebase.Firebase
import com.google.firebase.appcheck.appCheck
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import java.net.HttpURLConnection
import java.net.URL
import kotlin.coroutines.resume
import kotlin.coroutines.resumeWithException
import kotlin.coroutines.suspendCoroutine

/**
 * Spike S12 (#22): send the photo to our own backend (Cloudflare Worker) instead of
 * calling Gemini through Firebase AI Logic. The backend verifies the App Check token.
 */
object BackendClient {

    class BackendException(val status: Int, body: String) : Exception("HTTP $status: $body")

    /** Returns the raw JSON from the backend; throws [BackendException] on non-2xx. */
    suspend fun identify(photo: ByteArray, mimeType: String, withAppCheck: Boolean = true): String {
        val token = if (withAppCheck) limitedUseAppCheckToken() else null
        return withContext(Dispatchers.IO) {
            // Base64 text body; the backend streams it into the Gemini request without parsing.
            val body = Base64.encode(photo, Base64.NO_WRAP)
            val connection = URL("${BuildConfig.BACKEND_URL}/identify").openConnection() as HttpURLConnection
            try {
                connection.requestMethod = "POST"
                connection.doOutput = true
                connection.connectTimeout = 15_000
                connection.readTimeout = 60_000
                connection.setRequestProperty("Content-Type", "text/plain")
                connection.setRequestProperty("X-Photo-Type", mimeType)
                token?.let { connection.setRequestProperty("X-Firebase-AppCheck", it) }
                connection.setFixedLengthStreamingMode(body.size)
                connection.outputStream.use { it.write(body) }
                val status = connection.responseCode
                val stream = if (status in 200..299) connection.inputStream else connection.errorStream
                val text = stream?.bufferedReader()?.use { it.readText() }.orEmpty()
                if (status !in 200..299) throw BackendException(status, text)
                text
            } finally {
                connection.disconnect()
            }
        }
    }

    private suspend fun limitedUseAppCheckToken(): String = suspendCoroutine { cont ->
        Firebase.appCheck.limitedUseAppCheckToken
            .addOnSuccessListener { cont.resume(it.token) }
            .addOnFailureListener { cont.resumeWithException(it) }
    }
}
