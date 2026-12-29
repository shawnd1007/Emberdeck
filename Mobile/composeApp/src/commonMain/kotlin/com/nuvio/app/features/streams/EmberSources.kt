package com.nuvio.app.features.streams

import com.nuvio.app.core.auth.AuthRepository
import com.nuvio.app.core.auth.AuthState
import com.nuvio.app.features.profiles.ProfileRepository
import com.nuvio.app.features.servers.ServerStreamSource
import kotlinx.coroutines.suspendCancellableCoroutine
import kotlin.coroutines.resume

class EmberMediaLink(val label: String, val details: String, val address: String)

interface EmberSourceProvider {
    fun openSetup()
    fun available(profile: String): List<String>
    fun resolve(profile: String, source: String, type: String, video: String,
                completion: (List<EmberMediaLink>) -> Unit)
}

// Swift owns credentials. Only playable results enter the regular source picker.
object EmberSources {
    var provider: EmberSourceProvider? = null

    val profile: String get() {
        val user = (AuthRepository.state.value as? AuthState.Authenticated)?.userId ?: "local"
        return user + "-" + ProfileRepository.activeProfileId
    }

    internal fun forVideo(type: String, video: String): List<ServerStreamSource> {
        val bridge = provider ?: return emptyList()
        val scope = profile
        return bridge.available(scope).map { source ->
            val id = "ember.$source"
            ServerStreamSource(id, source, preferred = false) {
                val links = suspendCancellableCoroutine<List<EmberMediaLink>> { pending ->
                    bridge.resolve(scope, source, type, video) { values ->
                        if (pending.isActive) pending.resume(values)
                    }
                }
                if (scope != profile) emptyList() else links.map { link ->
                    StreamItem(name = link.label, description = link.details,
                               url = link.address, addonName = source, addonId = id)
                }
            }
        }
    }
}
