package com.novax.app.domain.model

// User
data class User(
    val id: String,
    val username: String,
    val fullName: String,
    val avatarUrl: String? = null,
    val coverUrl: String? = null,
    val bio: String? = null,
    val status: UserStatus = UserStatus.OFFLINE,
    val isVerified: Boolean = false,
    val followersCount: Int = 0,
    val followingCount: Int = 0,
)
enum class UserStatus { ONLINE, OFFLINE, BUSY, DND, INVISIBLE }

// Post
data class Post(
    val id: String,
    val author: User,
    val content: String = "",
    val mediaUrls: List<String> = emptyList(),
    val mediaType: MediaType = MediaType.NONE,
    val hashtags: List<String> = emptyList(),
    val reactions: Map<ReactionType, Int> = emptyMap(),
    val commentsCount: Int = 0,
    val sharesCount: Int = 0,
    val myReaction: ReactionType? = null,
    val isBookmarked: Boolean = false,
    val createdAt: Long = System.currentTimeMillis(),
)
enum class MediaType  { NONE, IMAGE, VIDEO, PDF, MIXED }
enum class ReactionType(val emoji: String, val label: String) {
    LIKE("👍","إعجاب"), LOVE("❤️","حب"), HAHA("😂","هاها"),
    WOW("😮","واو"),    SAD("😢","حزن"),  ANGRY("😡","غضب"),
}

// Message
data class Message(
    val id: String,
    val chatId: String,
    val senderId: String,
    val senderName: String,
    val senderAvatar: String? = null,
    val content: String? = null,
    val mediaUrl: String? = null,
    val mediaType: MessageMediaType = MessageMediaType.TEXT,
    val status: MessageStatus = MessageStatus.SENDING,
    val replyTo: Message? = null,
    val isDeleted: Boolean = false,
    val isPinned: Boolean = false,
    val isFromMe: Boolean = false,
    val createdAt: Long = System.currentTimeMillis(),
)
enum class MessageStatus    { SENDING, SENT, DELIVERED, READ }
enum class MessageMediaType { TEXT, IMAGE, VIDEO, AUDIO, FILE, STICKER }

// Chat
data class Chat(
    val id: String,
    val type: ChatType,
    val name: String? = null,
    val avatarUrl: String? = null,
    val lastMessage: Message? = null,
    val unreadCount: Int = 0,
    val isEncrypted: Boolean = false,
    val participants: List<User> = emptyList(),
)
enum class ChatType { DIRECT, GROUP }

// Story
data class Story(
    val id: String,
    val user: User,
    val mediaUrl: String,
    val mediaType: MediaType,
    val caption: String? = null,
    val viewersCount: Int = 0,
    val isViewed: Boolean = false,
    val expiresAt: Long,
    val createdAt: Long = System.currentTimeMillis(),
)

// Server (Discord-like)
data class Server(
    val id: String,
    val name: String,
    val description: String? = null,
    val avatarUrl: String? = null,
    val inviteCode: String,
    val memberCount: Int = 0,
    val channels: List<Channel> = emptyList(),
)
data class Channel(
    val id: String,
    val serverId: String,
    val name: String,
    val type: ChannelType,
    val topic: String? = null,
    val position: Int = 0,
)
enum class ChannelType { TEXT, VOICE, ANNOUNCEMENT }

// Snap
data class Snap(
    val id: String,
    val senderId: String,
    val senderName: String,
    val mediaUrl: String,
    val viewDurationSec: Int,
    val canReplay: Boolean,
    val isViewed: Boolean = false,
    val createdAt: Long = System.currentTimeMillis(),
)
