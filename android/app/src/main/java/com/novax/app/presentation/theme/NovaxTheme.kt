package com.novax.app.presentation.theme

import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.*
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

object NovaxColors {
    val Primary     = Color(0xFF0A192F)
    val Secondary   = Color(0xFF7B2FBE)
    val Accent      = Color(0xFFFFD700)
    val DarkBg      = Color(0xFF121212)
    val SurfaceDark = Color(0xFF1E1E2E)
    val Online      = Color(0xFF4CAF50)
    val Busy        = Color(0xFFFF9800)
    val DND         = Color(0xFFF44336)
    val BubbleMe    = Color(0xFF7B2FBE)
    val BubbleThem  = Color(0xFF2A2A3E)
}

private val DarkColors = darkColorScheme(
    primary          = NovaxColors.Secondary,
    onPrimary        = Color.White,
    primaryContainer = Color(0xFF4A1A7A),
    secondary        = NovaxColors.Accent,
    background       = NovaxColors.DarkBg,
    surface          = NovaxColors.SurfaceDark,
    onBackground     = Color.White,
    onSurface        = Color(0xFFE0E0E0),
    surfaceVariant   = Color(0xFF2A2A3E),
    outline          = Color(0xFF3A3A4E),
)

private val LightColors = lightColorScheme(
    primary          = NovaxColors.Primary,
    onPrimary        = Color.White,
    secondary        = NovaxColors.Secondary,
    background       = Color(0xFFF5F5F5),
    surface          = Color.White,
    onBackground     = Color(0xFF1A1A2E),
    onSurface        = Color(0xFF2A2A3E),
    surfaceVariant   = Color(0xFFF0F0FF),
    outline          = Color(0xFFDDDDEE),
)

val NovaxShapes = Shapes(
    small      = RoundedCornerShape(8.dp),
    medium     = RoundedCornerShape(16.dp),
    large      = RoundedCornerShape(24.dp),
    extraLarge = RoundedCornerShape(32.dp),
)

@Composable
fun NovaxTheme(
    darkTheme: Boolean = isSystemInDarkTheme(),
    content: @Composable () -> Unit,
) {
    MaterialTheme(
        colorScheme = if (darkTheme) DarkColors else LightColors,
        shapes      = NovaxShapes,
        content     = content,
    )
}
