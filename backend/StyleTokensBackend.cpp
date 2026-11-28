#include "StyleTokensBackend.h"

#include <QDir>
#include <QFile>
#include <QFileInfo>
#include <QFileSystemWatcher>
#include <QJsonValue>
#include <QJsonDocument>
#include <QJsonObject>
#include <QStandardPaths>
#include <Qt>

namespace {
QColor hex(const char *value)
{
    return QColor(QString::fromLatin1(value));
}

// Palette file generated from the wallpaper (for example by matugen). One
// JSON object, token name to colour, so the template owns the mapping from
// Material roles to island tokens:
//
//   { "panel": "#141218", "textPrimary": "#e6e0e9", "accent": "#d0bcff" }
//
// Tokens the file leaves out keep the built-in values below.
QString defaultPalettePath()
{
    const QByteArray configured = qgetenv("TIDE_ISLAND_PALETTE");
    if (!configured.isEmpty())
        return QString::fromLocal8Bit(configured);

    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
        + QLatin1String("/noctil/palette.json");
}

// Optional accent source ("primary" by default, "soft" or "text"), read from the
// user config next to the palette. Only changes which palette tokens the accent
// roles map to; it adds no colours of its own.
QString userConfigPath()
{
    return QStandardPaths::writableLocation(QStandardPaths::GenericConfigLocation)
        + QLatin1String("/noctil/userconfig.json");
}

QString g_accentSource = QStringLiteral("primary");

QString readAccentSource()
{
    QFile file(userConfigPath());
    if (!file.open(QIODevice::ReadOnly | QIODevice::Text))
        return QStringLiteral("primary");

    const QString value = QJsonDocument::fromJson(file.readAll()).object().value(QLatin1String("accentSource")).toString();
    return value == QLatin1String("soft") || value == QLatin1String("text") ? value : QStringLiteral("primary");
}

constexpr const char *kAccentHex = "#78a3f2";
}

#define STYLE_COLOR(name, value) \
    QColor StyleTokensBackend::name() const \
    { \
        return token(#name, hex(value)); \
    }

#define STYLE_GLOBAL_COLOR(name, value) \
    QColor StyleTokensBackend::name() const \
    { \
        return value; \
    }

StyleTokensBackend::StyleTokensBackend(QObject *parent)
    : QObject(parent)
    , m_path(defaultPalettePath())
    , m_watcher(new QFileSystemWatcher(this))
{
    const QString directory = QFileInfo(m_path).absolutePath();
    if (!directory.isEmpty() && QDir(directory).exists())
        m_watcher->addPath(directory);

    connect(m_watcher, &QFileSystemWatcher::fileChanged, this, [this] {
        reloadPalette();
        ensureWatched();
    });
    connect(m_watcher, &QFileSystemWatcher::directoryChanged, this, [this] {
        reloadPalette();
        ensureWatched();
    });

    reloadPalette();
    ensureWatched();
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
QColor StyleTokensBackend::accent() const
{
    if (g_accentSource == QLatin1String("soft"))
        return accentSoft();
    if (g_accentSource == QLatin1String("text"))
        return textPrimary();
    return token("accent", hex(kAccentHex));
}

QColor StyleTokensBackend::accentPressed() const
{
    if (g_accentSource == QLatin1String("soft"))
        return token("accent", hex(kAccentHex));
    if (g_accentSource == QLatin1String("text"))
        return textSecondary();
    return token("accentPressed", hex("#5b86d8"));
}

QColor StyleTokensBackend::accentSoft() const
{
    if (g_accentSource == QLatin1String("text"))
        return textPrimaryBright();
    return token("accentSoft", hex("#a9c0f7"));
}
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

QString StyleTokensBackend::palettePath() const
{
    return m_path;
}

bool StyleTokensBackend::paletteActive() const
{
    return !m_overrides.isEmpty();
}

void StyleTokensBackend::reloadPalette()
{
    QHash<QString, QColor> parsed;

    QFile file(m_path);
    if (file.open(QIODevice::ReadOnly | QIODevice::Text)) {
        const QJsonObject object = QJsonDocument::fromJson(file.readAll()).object();
        for (auto it = object.constBegin(); it != object.constEnd(); ++it) {
            const QColor color(it.value().toString().trimmed());
            if (color.isValid())
                parsed.insert(it.key(), color);
        }
    }

    const QString accentSource = readAccentSource();
    const bool accentSourceChanged = accentSource != g_accentSource;
    g_accentSource = accentSource;

    if (parsed == m_overrides && !accentSourceChanged)
        return;

    m_overrides = parsed;
    emit changed();
}

void StyleTokensBackend::ensureWatched()
{
    if (QFileInfo::exists(m_path) && !m_watcher->files().contains(m_path))
        m_watcher->addPath(m_path);

    const QString configPath = userConfigPath();
    if (QFileInfo::exists(configPath) && !m_watcher->files().contains(configPath))
        m_watcher->addPath(configPath);
}

QColor StyleTokensBackend::token(const char *name, const QColor &fallback) const
{
    const auto it = m_overrides.constFind(QLatin1String(name));
    return it == m_overrides.constEnd() ? fallback : it.value();
}

#undef STYLE_COLOR
#undef STYLE_GLOBAL_COLOR
