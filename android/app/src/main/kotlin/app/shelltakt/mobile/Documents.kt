package app.shelltakt.mobile

import android.net.Uri
import android.provider.DocumentsContract
import android.provider.OpenableColumns
import androidx.activity.ComponentActivity
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.Closeable
import java.io.IOException
import java.io.InputStream
import java.io.OutputStream
import java.util.concurrent.ExecutorService
import java.util.concurrent.Executors

/**
 * Reads and writes files that the user picks in the system's own dialog, a
 * piece at a time. Dart only gets to name files that were picked here.
 *
 * Created with the activity, because it has to register for results early.
 */
class Documents(private val activity: ComponentActivity) {
    private var channel: MethodChannel? = null

    /** One thread, so the pieces of a file stay in order. */
    private var worker: ExecutorService? = null

    private class Document(val uri: Uri, val stream: Closeable)

    /** Only used on [worker], as is [lastId]. */
    private val open = mutableMapOf<Int, Document>()
    private var lastId = 0
    private var picking: MethodChannel.Result? = null
    private var creating: MethodChannel.Result? = null

    private val pickRequest =
        activity.registerForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
            picking?.let { answer(it, uri, ::openPicked) }
            picking = null
        }

    private val createRequest =
        activity.registerForActivityResult(
            // Any other type makes Android add an extension of its own.
            ActivityResultContracts.CreateDocument("application/octet-stream"),
        ) { uri ->
            creating?.let { answer(it, uri, ::openCreated) }
            creating = null
        }

    fun attach(messenger: BinaryMessenger) {
        worker = Executors.newSingleThreadExecutor()
        channel = MethodChannel(messenger, CHANNEL).also { it.setMethodCallHandler(::onMethodCall) }
    }

    fun detach() {
        channel?.setMethodCallHandler(null)
        channel = null
        worker?.execute {
            open.values.forEach { runCatching { it.stream.close() } }
            open.clear()
        }
        worker?.shutdown()
        worker = null
    }

    private fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "pick" -> {
                picking?.success(null)
                picking = result
                pickRequest.launch(arrayOf("*/*"))
            }
            "create" -> {
                creating?.success(null)
                creating = result
                createRequest.launch(call.arguments<String>()!!)
            }
            "read" -> work(result) { read(call.arguments()!!) }
            "write" -> work(result) { write(call.argument("id")!!, call.argument("bytes")!!) }
            "close" -> work(result) { close(call.arguments()!!) }
            "discard" -> work(result) { discard(call.arguments()!!) }
            else -> result.notImplemented()
        }
    }

    private fun answer(result: MethodChannel.Result, uri: Uri?, open: (Uri) -> Any) {
        if (uri == null) result.success(null) else work(result) { open(uri) }
    }

    /** Runs [action] beside the interface, which must not wait for storage. */
    private fun work(result: MethodChannel.Result, action: () -> Any?) {
        worker?.execute {
            val outcome = runCatching(action)
            activity.runOnUiThread {
                outcome.fold(
                    { result.success(if (it is Unit) null else it) },
                    // The message may hold the name of the file.
                    { result.error("DOCUMENT_FAILED", it.javaClass.simpleName, null) },
                )
            }
        }
    }

    private fun openPicked(uri: Uri): Any =
        describe(uri) + ("id" to remember(uri, activity.contentResolver.openInputStream(uri)))

    private fun openCreated(uri: Uri): Any =
        // Without "t" the end of a longer file that was there would remain.
        remember(uri, activity.contentResolver.openOutputStream(uri, "wt"))

    private fun remember(uri: Uri, stream: Closeable?): Int {
        open[++lastId] = Document(uri, stream ?: throw IOException())
        return lastId
    }

    private fun describe(uri: Uri): Map<String, Any?> {
        val columns = arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE)
        return activity.contentResolver.query(uri, columns, null, null, null)?.use { cursor ->
            if (!cursor.moveToFirst()) return@use null
            mapOf(
                "name" to cursor.getString(0).orEmpty(),
                "size" to if (cursor.isNull(1)) null else cursor.getLong(1),
            )
        } ?: mapOf("name" to "", "size" to null)
    }

    /** The next piece, or null after the last one. */
    private fun read(id: Int): ByteArray? {
        val buffer = ByteArray(PIECE_SIZE)
        val count = (open[id]?.stream as? InputStream ?: throw IOException()).read(buffer)
        return if (count < 0) null else buffer.copyOf(count)
    }

    private fun write(id: Int, bytes: ByteArray) =
        (open[id]?.stream as? OutputStream ?: throw IOException()).write(bytes)

    /** A file that could not be closed is kept, so that it can be discarded. */
    private fun close(id: Int) {
        open[id]?.stream?.close()
        open.remove(id)
    }

    private fun discard(id: Int) {
        val document = open.remove(id) ?: return
        runCatching { document.stream.close() }
        DocumentsContract.deleteDocument(activity.contentResolver, document.uri)
    }

    private companion object {
        /** Must match lib/core/platform/document_access.dart. */
        const val CHANNEL = "app.shelltakt.mobile/documents"
        const val PIECE_SIZE = 64 * 1024
    }
}
