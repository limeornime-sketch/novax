package com.novax.app.data.remote.socket

import com.novax.app.BuildConfig
import com.novax.app.domain.model.*
import io.socket.client.IO
import io.socket.client.Socket
import kotlinx.coroutines.flow.*
import org.json.JSONObject
import javax.inject.Inject
import javax.inject.Singleton

sealed class SocketEvent {
    data class NewMessage(val message: Message) : SocketEvent()
    data class MessageDelivered(val messageId: String) : SocketEvent()
    data class MessageRead(val messageId: String, val readBy: String) : SocketEvent()
    data class UserTyping(val chatId: String, val userId: String, val isTyping: Boolean) : SocketEvent()
    data class UserStatusChanged(val userId: String, val status: UserStatus) : SocketEvent()
    data class MessageDeleted(val messageId: String, val chatId: String) : SocketEvent()
    data class IncomingCall(val callerId: String, val callerName: String, val isVideo: Boolean, val roomId: String) : SocketEvent()
    object Connected : SocketEvent()
    object Disconnected : SocketEvent()
}

@Singleton
class SocketManager @Inject constructor() {
    private var socket: Socket? = null
    private val _events = MutableSharedFlow<SocketEvent>(extraBufferCapacity = 64)
    val events: SharedFlow<SocketEvent> = _events.asSharedFlow()
    private val _connected = MutableStateFlow(false)
    val isConnected: StateFlow<Boolean> = _connected.asStateFlow()

    fun connect(token: String) {
        if (socket?.connected() == true) return
        val opts = IO.Options.builder()
            .setAuth(mapOf("token" to token))
            .setTransports(arrayOf("websocket"))
            .setReconnection(true).setReconnectionAttempts(Int.MAX_VALUE)
            .setReconnectionDelay(1000).setTimeout(20_000).build()
        socket = IO.socket(BuildConfig.WS_URL, opts).apply {
            on(Socket.EVENT_CONNECT)    { _connected.value = true;  _events.tryEmit(SocketEvent.Connected) }
            on(Socket.EVENT_DISCONNECT) { _connected.value = false; _events.tryEmit(SocketEvent.Disconnected) }
            on("message:new")      { args -> parseMsg(args[0] as? JSONObject)?.let { _events.tryEmit(SocketEvent.NewMessage(it)) } }
            on("message:delivered"){ args -> (args[0] as? JSONObject)?.let { _events.tryEmit(SocketEvent.MessageDelivered(it.getString("messageId"))) } }
            on("message:read")     { args -> (args[0] as? JSONObject)?.let { _events.tryEmit(SocketEvent.MessageRead(it.getString("messageId"), it.getString("userId"))) } }
            on("message:deleted")  { args -> (args[0] as? JSONObject)?.let { _events.tryEmit(SocketEvent.MessageDeleted(it.getString("messageId"), it.getString("chatId"))) } }
            on("typing:start")     { args -> (args[0] as? JSONObject)?.let { _events.tryEmit(SocketEvent.UserTyping(it.getString("chatId"), it.getString("userId"), true)) } }
            on("typing:stop")      { args -> (args[0] as? JSONObject)?.let { _events.tryEmit(SocketEvent.UserTyping(it.getString("chatId"), it.getString("userId"), false)) } }
            on("call:incoming")    { args -> (args[0] as? JSONObject)?.let { j ->
                _events.tryEmit(SocketEvent.IncomingCall(j.getString("callerId"), j.getString("callerName"), j.optBoolean("isVideo"), j.getString("roomId")))
            }}
            on("user:status") { args -> (args[0] as? JSONObject)?.let { j ->
                val s = when(j.getString("status")) { "ONLINE"->UserStatus.ONLINE; "BUSY"->UserStatus.BUSY; "DND"->UserStatus.DND; else->UserStatus.OFFLINE }
                _events.tryEmit(SocketEvent.UserStatusChanged(j.getString("userId"), s))
            }}
            connect()
        }
    }

    fun sendMessage(chatId: String, content: String, mediaUrl: String? = null, replyToId: String? = null) =
        socket?.emit("message:send", JSONObject().put("chatId",chatId).put("content",content).put("mediaUrl",mediaUrl).put("replyToId",replyToId))
    fun joinChat(chatId: String)  = socket?.emit("chat:join",  JSONObject().put("chatId", chatId))
    fun leaveChat(chatId: String) = socket?.emit("chat:leave", JSONObject().put("chatId", chatId))
    fun sendTyping(chatId: String, t: Boolean) = socket?.emit(if(t) "typing:start" else "typing:stop", JSONObject().put("chatId", chatId))
    fun markAsRead(chatId: String, id: String) = socket?.emit("message:read", JSONObject().put("chatId",chatId).put("messageId",id))
    fun updateStatus(s: UserStatus) = socket?.emit("user:status", JSONObject().put("status", s.name))
    fun disconnect() { socket?.disconnect(); socket = null; _connected.value = false }
    private fun parseMsg(j: JSONObject?) = j?.runCatching {
        Message(id=getString("id"),chatId=getString("chatId"),senderId=getString("senderId"),
            senderName=getString("senderName"),senderAvatar=optString("senderAvatar",null),
            content=optString("content",null),status=MessageStatus.DELIVERED,createdAt=getLong("createdAt"))
    }?.getOrNull()
}
