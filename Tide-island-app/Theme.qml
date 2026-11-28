pragma Singleton
import QtQuick

QtObject {
    // Dark values come from the shared StyleTokens, so the matugen palette
    // (palette.json) drives this app too. Light values are fixed.
    readonly property bool darkMode: backend.colorScheme === "dark"

    readonly property color totalBgColor: darkMode ? StyleTokens.panel : "#faf9f5"
    readonly property color componentBgColor: darkMode ? StyleTokens.track : "#f0efe9"
    readonly property color cardBgColor: darkMode ? StyleTokens.module : "#ffffff"
    readonly property color cardBorderColor: darkMode ? StyleTokens.inputBorder : "#e8e6dd"
    readonly property color tableHeaderBgColor: darkMode ? StyleTokens.track : "#f0efe9"
    readonly property color tableFooterBgColor: darkMode ? StyleTokens.panel : "#faf9f5"

    readonly property color inputBgColor: darkMode ? StyleTokens.input : "#faf9f5"
    readonly property color inputHoverBgColor: darkMode ? StyleTokens.prompt : "#faf9f5"
    readonly property color inputBorderColor: darkMode ? StyleTokens.inputBorder : "#e8e6dd"
    readonly property color inputHoverBorderColor: darkMode ? StyleTokens.secondaryButton : "#e8e6dd"
    readonly property color focusBorderColor: darkMode ? StyleTokens.accent : "#cc785c"
    readonly property color focusRingColor: darkMode ? Qt.alpha(StyleTokens.accent, 0.3) : "#f3e7df"

    readonly property color textColor: darkMode ? StyleTokens.textPrimary : "#1f1e1b"
    readonly property color secondaryTextColor: darkMode ? StyleTokens.textSecondary : "#6b6a63"
    readonly property color subtleTextColor: darkMode ? StyleTokens.textSubtle : "#6b6a63"
    readonly property color splitLineColor: darkMode ? StyleTokens.inputBorder : "#e8e6dd"

    readonly property color buttonColor: darkMode ? StyleTokens.accent : "#cc785c"
    readonly property color buttonHoverColor: darkMode ? StyleTokens.accentSoft : "#b4634a"
    readonly property color buttonPressedColor: darkMode ? StyleTokens.accentPressed : "#a85740"
    readonly property color buttonTextColor: darkMode ? StyleTokens.panel : "#ffffff"
    readonly property color mutedButtonColor: darkMode ? StyleTokens.module : "#ffffff"
    readonly property color mutedButtonHoverColor: darkMode ? StyleTokens.moduleHover : "#f0efe9"
    readonly property color mutedButtonTextColor: darkMode ? StyleTokens.textPrimary : "#1f1e1b"
    readonly property color controlHoverColor: darkMode ? StyleTokens.moduleHover : "#f0efe9"
    readonly property color controlPressedColor: darkMode ? StyleTokens.cardFillActive : "#e8e6dd"

    readonly property color accentColor: darkMode ? StyleTokens.accent : "#cc785c"
    readonly property color accentDarkColor: darkMode ? StyleTokens.accentPressed : "#b4634a"
    readonly property color accentSoftColor: darkMode ? Qt.alpha(StyleTokens.accent, 0.2) : "#f3e7df"
    readonly property color selectedColor: darkMode ? StyleTokens.accent : "#cc785c"
    readonly property color overlayColor: darkMode ? Qt.alpha(StyleTokens.black, 0.64) : "#661f1e1b"

    readonly property color errorBgColor: darkMode ? Qt.alpha(StyleTokens.danger, 0.18) : "#fff1ed"
    readonly property color errorBorderColor: darkMode ? Qt.alpha(StyleTokens.danger, 0.4) : "#f2b8a2"
    readonly property color errorTextColor: darkMode ? StyleTokens.error : "#8f2f16"

    readonly property int animationDuration: 160

    readonly property string textFontFamily: textFont.status === FontLoader.Ready ? textFont.name : "Inter"
    readonly property string titleFontFamily: titleFont.status === FontLoader.Ready ? titleFont.name : "Serif"
    readonly property string interFontFamily: textFontFamily
    readonly property string loraFontFamily: titleFontFamily
    readonly property string fontFamily: textFontFamily

    readonly property FontLoader textFont: FontLoader {
        source: "qrc:/RES/InterVariable.ttf"
    }

    readonly property FontLoader titleFont: FontLoader {
        source: "qrc:/RES/Lora-Regular.ttf"
    }
}
