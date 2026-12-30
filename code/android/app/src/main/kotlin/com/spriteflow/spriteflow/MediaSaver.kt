package com.spriteflow.spriteflow

import android.content.ContentResolver
import android.content.ContentValues
import android.os.Build
import android.os.Environment
import android.provider.MediaStore
import androidx.annotation.RequiresApi
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.StandardMethodCodec
import java.io.IOException

/**
 * Guarda um arquivo exportado sem abrir a página de arquivos do Android: as
 * imagens vão para a galeria, e o resto, para os downloads.
 *
 * O outro lado do canal está em `lib/features/export/data/file_saver.dart`.
 */
class MediaSaver(private val resolver: ContentResolver) {
    fun register(messenger: BinaryMessenger) {
        // Em segundo plano, para um arquivo grande não travar a tela.
        MethodChannel(
            messenger,
            "spriteflow/media",
            StandardMethodCodec.INSTANCE,
            messenger.makeBackgroundTaskQueue(),
        ).setMethodCallHandler { call, result ->
            when {
                call.method != "save" -> result.notImplemented()
                // Antes do Android 10, guardar assim exigiria uma permissão.
                Build.VERSION.SDK_INT < Build.VERSION_CODES.Q -> result.success(null)
                else -> try {
                    result.success(
                        save(
                            name = call.argument<String>("name")!!,
                            mimeType = call.argument<String>("mimeType")!!,
                            bytes = call.argument<ByteArray>("bytes")!!,
                        ),
                    )
                } catch (error: Exception) {
                    result.error("save_failed", error.message, null)
                }
            }
        }
    }

    /** Devolve a pasta. Se o nome já existir, o Android acrescenta um número. */
    @RequiresApi(Build.VERSION_CODES.Q)
    private fun save(name: String, mimeType: String, bytes: ByteArray): String {
        val isImage = mimeType.startsWith("image/")
        val volume = MediaStore.VOLUME_EXTERNAL_PRIMARY
        val collection =
            if (isImage) MediaStore.Images.Media.getContentUri(volume)
            else MediaStore.Downloads.getContentUri(volume)
        val root =
            if (isImage) Environment.DIRECTORY_PICTURES
            else Environment.DIRECTORY_DOWNLOADS
        val folder = "$root/SpriteFlow"

        val values = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, mimeType)
            put(MediaStore.MediaColumns.RELATIVE_PATH, folder)
            // Fica escondido até terminar de gravar.
            put(MediaStore.MediaColumns.IS_PENDING, 1)
        }
        val uri = resolver.insert(collection, values) ?: throw IOException("sem destino")
        try {
            val output = resolver.openOutputStream(uri) ?: throw IOException("sem acesso")
            output.use { it.write(bytes) }
            values.clear()
            values.put(MediaStore.MediaColumns.IS_PENDING, 0)
            resolver.update(uri, values, null, null)
        } catch (error: Exception) {
            // Não deixa um arquivo pela metade.
            resolver.delete(uri, null, null)
            throw error
        }
        return folder
    }
}
