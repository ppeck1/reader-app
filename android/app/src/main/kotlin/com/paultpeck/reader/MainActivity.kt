package com.paultpeck.reader

import android.app.Activity
import android.content.Intent
import android.database.Cursor
import android.net.Uri
import android.os.Bundle
import android.provider.OpenableColumns
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.nio.charset.CharacterCodingException
import java.nio.charset.CodingErrorAction
import java.nio.charset.StandardCharsets
import kotlin.concurrent.thread

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "reader/document_io"
        private const val MAX_BYTES = 10 * 1024 * 1024
        private const val OPEN_DOCUMENT_REQUEST = 1001
        private const val CREATE_DOCUMENT_REQUEST = 1002
    }

    private var pendingPickerResult: MethodChannel.Result? = null
    private var pendingInitialText = ""

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "openDocument" -> launchOpenDocument(result)
                    "createDocument" -> launchCreateDocument(call, result)
                    "readText" -> readText(call, result)
                    "writeText" -> writeText(call, result)
                    else -> result.notImplemented()
                }
            }
    }

    @Deprecated("Deprecated in Android Activity; retained for FlutterActivity compatibility.")
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        super.onActivityResult(requestCode, resultCode, data)
        when (requestCode) {
            OPEN_DOCUMENT_REQUEST -> handlePickerResult(resultCode, data, writeInitialText = false)
            CREATE_DOCUMENT_REQUEST -> handlePickerResult(resultCode, data, writeInitialText = true)
        }
    }

    @Suppress("DEPRECATION")
    private fun launchOpenDocument(result: MethodChannel.Result) {
        if (!reservePicker(result)) return
        val intent = Intent(Intent.ACTION_OPEN_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "*/*"
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
        }
        startActivityForResult(intent, OPEN_DOCUMENT_REQUEST)
    }

    @Suppress("DEPRECATION")
    private fun launchCreateDocument(call: MethodCall, result: MethodChannel.Result) {
        if (!reservePicker(result)) return
        val suggestedName = call.argument<String>("suggestedName")
            ?.takeIf { it.isNotBlank() }
            ?: "untitled.txt"
        pendingInitialText = call.argument<String>("initialText") ?: ""
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "text/plain"
            putExtra(Intent.EXTRA_TITLE, suggestedName)
            addFlags(
                Intent.FLAG_GRANT_READ_URI_PERMISSION or
                    Intent.FLAG_GRANT_WRITE_URI_PERMISSION or
                    Intent.FLAG_GRANT_PERSISTABLE_URI_PERMISSION,
            )
        }
        startActivityForResult(intent, CREATE_DOCUMENT_REQUEST)
    }

    private fun reservePicker(result: MethodChannel.Result): Boolean {
        if (pendingPickerResult != null) {
            result.error("BUSY", "A document picker is already open.", null)
            return false
        }
        pendingPickerResult = result
        return true
    }

    private fun handlePickerResult(resultCode: Int, data: Intent?, writeInitialText: Boolean) {
        val result = pendingPickerResult ?: return
        pendingPickerResult = null
        if (resultCode != Activity.RESULT_OK) {
            pendingInitialText = ""
            result.success(null)
            return
        }
        val uri = data?.data
        if (uri == null) {
            pendingInitialText = ""
            result.error("NO_URI", "The system picker returned no document URI.", null)
            return
        }
        persistUriPermission(uri, data?.flags ?: 0)
        if (!writeInitialText) {
            result.success(handleMap(uri))
            return
        }
        val initialText = pendingInitialText
        pendingInitialText = ""
        thread {
            try {
                writeUriText(uri, initialText)
                runOnUiThread { result.success(handleMap(uri)) }
            } catch (error: Exception) {
                runOnUiThread { result.error("CREATE_WRITE_FAILED", error.message, null) }
            }
        }
    }

    private fun persistUriPermission(uri: Uri, receivedFlags: Int) {
        val flags = receivedFlags and (
            Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_GRANT_WRITE_URI_PERMISSION
            )
        try {
            contentResolver.takePersistableUriPermission(uri, flags)
        } catch (_: SecurityException) {
        }
    }

    private fun handleMap(uri: Uri) = mapOf(
        "token" to uri.toString(),
        "displayName" to queryDisplayName(uri),
        "canWrite" to true,
        "platform" to "android",
    )

    private fun queryDisplayName(uri: Uri): String {
        var cursor: Cursor? = null
        return try {
            cursor = contentResolver.query(uri, null, null, null, null)
            val index = cursor?.getColumnIndex(OpenableColumns.DISPLAY_NAME) ?: -1
            if (cursor != null && cursor.moveToFirst() && index >= 0) {
                cursor.getString(index)
            } else {
                uri.lastPathSegment ?: "document.txt"
            }
        } finally {
            cursor?.close()
        }
    }

    private fun readText(call: MethodCall, result: MethodChannel.Result) {
        val token = call.argument<String>("token")
        if (token.isNullOrBlank()) {
            result.error("BAD_TOKEN", "Document token is missing.", null)
            return
        }
        thread {
            try {
                val text = readUriText(Uri.parse(token))
                runOnUiThread { result.success(text) }
            } catch (error: Exception) {
                runOnUiThread { result.error("READ_FAILED", error.message, null) }
            }
        }
    }

    private fun writeText(call: MethodCall, result: MethodChannel.Result) {
        val token = call.argument<String>("token")
        val text = call.argument<String>("text")
        if (token.isNullOrBlank() || text == null) {
            result.error("BAD_ARGUMENTS", "Document token or text is missing.", null)
            return
        }
        thread {
            try {
                writeUriText(Uri.parse(token), text)
                runOnUiThread { result.success(null) }
            } catch (error: Exception) {
                runOnUiThread { result.error("WRITE_FAILED", error.message, null) }
            }
        }
    }

    private fun readUriText(uri: Uri): String {
        val stream = contentResolver.openInputStream(uri)
            ?: throw IllegalStateException("Unable to open document for reading.")
        stream.use { input ->
            val output = ByteArrayOutputStream()
            val buffer = ByteArray(8192)
            var total = 0
            while (true) {
                val count = input.read(buffer)
                if (count < 0) break
                total += count
                if (total > MAX_BYTES) {
                    throw IllegalArgumentException("File exceeds the 10 MiB editing limit.")
                }
                output.write(buffer, 0, count)
            }
            val bytes = output.toByteArray()
            rejectLikelyBinary(bytes)
            return decodeUtf8Strict(bytes)
        }
    }

    private fun writeUriText(uri: Uri, text: String) {
        val stream = contentResolver.openOutputStream(uri, "wt")
            ?: throw IllegalStateException("Unable to open document for writing.")
        stream.bufferedWriter(StandardCharsets.UTF_8).use {
            it.write(text)
            it.flush()
        }
    }

    private fun rejectLikelyBinary(bytes: ByteArray) {
        val length = minOf(bytes.size, 4096)
        for (index in 0 until length) {
            if (bytes[index].toInt() == 0) {
                throw IllegalArgumentException("File appears to be binary text-incompatible data.")
            }
        }
    }

    private fun decodeUtf8Strict(bytes: ByteArray): String = try {
        StandardCharsets.UTF_8
            .newDecoder()
            .onMalformedInput(CodingErrorAction.REPORT)
            .onUnmappableCharacter(CodingErrorAction.REPORT)
            .decode(java.nio.ByteBuffer.wrap(bytes))
            .toString()
            .removePrefix("﻿")
    } catch (_: CharacterCodingException) {
        throw IllegalArgumentException("File is not valid UTF-8 text.")
    }
}
