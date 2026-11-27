#include "StyleTokensBackend.h"

#include <Qt>

namespace {
QColor hex(const char *value)
{
    return QColor(QString::fromLatin1(value));
}
}

#define STYLE_COLOR(name, value) \
    QColor StyleTokensBackend::name() const \
    { \
        static const QColor color = hex(value); \
        return color; \
    }

#define STYLE_GLOBAL_COLOR(name, value) \
    QColor StyleTokensBackend::name() const \
    { \
        return value; \
    }

StyleTokensBackend::StyleTokensBackend(QObject *parent)
    : QObject(parent)
{
}

STYLE_GLOBAL_COLOR(transparent, Qt::transparent)
STYLE_GLOBAL_COLOR(black, Qt::black)
STYLE_GLOBAL_COLOR(white, Qt::white)
QColor StyleTokensBackend::clearBlack() const { return QColor(0, 0, 0, 0); }
STYLE_COLOR(panel, "#000000")
STYLE_COLOR(surfaceBorder, "#14ffffff")
STYLE_COLOR(surfaceHighlight, "#0affffff")
STYLE_COLOR(module, "#101113")
STYLE_COLOR(moduleHover, "#1b1c1f")
STYLE_COLOR(track, "#15161a")
STYLE_COLOR(cardFillActive, "#2a2d2e")
STYLE_COLOR(cardFillHover, "#1f2023")
STYLE_COLOR(connectivityCard, "#17181b")
STYLE_COLOR(connectivityCardHover, "#222327")
STYLE_COLOR(prompt, "#121316")
STYLE_COLOR(input, "#0e0f11")
STYLE_COLOR(inputBorder, "#26282c")
STYLE_COLOR(secondaryButton, "#2c2e33")
STYLE_COLOR(textPrimary, "#e2e4ec")
STYLE_COLOR(textPrimaryBright, "#f0f1f6")
STYLE_COLOR(textSecondary, "#98959a")
STYLE_COLOR(textMuted, "#8f8c93")
STYLE_COLOR(textSoft, "#8a888f")
STYLE_COLOR(textTertiary, "#6f6d74")
STYLE_COLOR(textDisabled, "#5c5a61")
STYLE_COLOR(textSubtle, "#7a787f")
STYLE_COLOR(textDim, "#a5a3aa")
STYLE_COLOR(accent, "#78a3f2")
STYLE_COLOR(accentPressed, "#5b86d8")
STYLE_COLOR(accentSoft, "#a9c0f7")
STYLE_COLOR(success, "#34c759")
STYLE_COLOR(warning, "#ffcc00")
STYLE_COLOR(danger, "#ff3b30")
STYLE_COLOR(error, "#ff7c72")
STYLE_COLOR(disabledControl, "#5f6167")
STYLE_COLOR(switchOff, "#3a3c42")
STYLE_COLOR(buttonFill, "#e2e4ec")
STYLE_GLOBAL_COLOR(buttonFillHover, Qt::white)
STYLE_COLOR(buttonFillPressed, "#cfd1d8")
STYLE_COLOR(overviewCard, "#ee0b0c0e")
STYLE_COLOR(overviewBorder, "#24ffffff")
STYLE_COLOR(overviewInnerBorder, "#0affffff")
STYLE_COLOR(workspaceCell, "#ff101113")
STYLE_COLOR(workspaceCellHover, "#ff1b1c1f")
STYLE_COLOR(workspaceCellBorder, "#1affffff")
STYLE_COLOR(workspaceCellBorderHover, "#66e2e4ec")
STYLE_COLOR(workspaceOverlay, "#42000000")
STYLE_COLOR(workspaceOverlayHover, "#28000000")
STYLE_COLOR(workspaceActiveBorder, "#73e2e4ec")

int StyleTokensBackend::radiusPanel() const { return 28; }
int StyleTokensBackend::radiusModule() const { return 20; }
int StyleTokensBackend::radiusPrompt() const { return 16; }
int StyleTokensBackend::radiusButton() const { return 12; }
int StyleTokensBackend::durationFast() const { return 120; }
int StyleTokensBackend::durationControl() const { return 130; }
int StyleTokensBackend::durationQuick() const { return 140; }
int StyleTokensBackend::durationStandard() const { return 240; }

#undef STYLE_COLOR
#undef STYLE_GLOBAL_COLOR
