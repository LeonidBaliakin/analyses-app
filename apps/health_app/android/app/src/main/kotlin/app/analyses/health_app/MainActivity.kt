package app.analyses.health_app

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.IOException
import java.util.concurrent.Executors

class MainActivity : FlutterActivity() {
    private data class PdfExport(val bytes: ByteArray, val result: MethodChannel.Result)

    private val pdfWriter = Executors.newSingleThreadExecutor()
    private var pdfExportChannel: MethodChannel? = null
    private var pendingPdfExport: PdfExport? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pdfExportChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, PDF_CHANNEL).also {
            it.setMethodCallHandler { call, result ->
                if (call.method == "savePdf") {
                    openPdfDestination(call.argument("filename"), call.argument("bytes"), result)
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    private fun openPdfDestination(filename: String?, bytes: ByteArray?, result: MethodChannel.Result) {
        if (filename.isNullOrBlank() || bytes == null || bytes.isEmpty()) {
            result.error("invalid_pdf", null, null)
            return
        }
        if (pendingPdfExport != null) {
            result.error("pdf_export_in_progress", null, null)
            return
        }

        val export = PdfExport(bytes, result)
        pendingPdfExport = export
        val intent = Intent(Intent.ACTION_CREATE_DOCUMENT).apply {
            addCategory(Intent.CATEGORY_OPENABLE)
            type = "application/pdf"
            putExtra(Intent.EXTRA_TITLE, filename)
        }
        try {
            startActivityForResult(intent, PDF_REQUEST)
        } catch (_: ActivityNotFoundException) {
            finishPdfExport(export, failure = "pdf_picker_unavailable")
        } catch (_: SecurityException) {
            finishPdfExport(export, failure = "pdf_picker_unavailable")
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode != PDF_REQUEST) {
            super.onActivityResult(requestCode, resultCode, data)
            return
        }

        val export = pendingPdfExport ?: return
        if (resultCode != Activity.RESULT_OK) {
            finishPdfExport(export)
            return
        }
        val destination = data?.data
        if (destination == null) {
            finishPdfExport(export, failure = "pdf_destination_missing")
            return
        }

        pdfWriter.execute {
            val saved = try {
                contentResolver.openOutputStream(destination, "wt")?.use {
                    it.write(export.bytes)
                    true
                } ?: false
            } catch (_: IOException) {
                false
            } catch (_: SecurityException) {
                false
            }
            runOnUiThread {
                finishPdfExport(
                    export,
                    saved = saved,
                    failure = if (saved) null else "pdf_write_failed",
                )
            }
        }
    }

    private fun finishPdfExport(export: PdfExport, saved: Boolean = false, failure: String? = null) {
        if (pendingPdfExport !== export) return
        pendingPdfExport = null
        if (failure == null) {
            export.result.success(saved)
        } else {
            export.result.error(failure, null, null)
        }
    }

    override fun cleanUpFlutterEngine(flutterEngine: FlutterEngine) {
        pdfExportChannel?.setMethodCallHandler(null)
        pdfExportChannel = null
        pendingPdfExport = null
        super.cleanUpFlutterEngine(flutterEngine)
    }

    override fun onDestroy() {
        pdfWriter.shutdown()
        super.onDestroy()
    }

    companion object {
        private const val PDF_CHANNEL = "app.analyses.health_app/pdf_export"
        private const val PDF_REQUEST = 0x70d0
    }
}
