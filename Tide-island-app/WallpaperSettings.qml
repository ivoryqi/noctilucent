import TideIsland 1.0
import QtQuick

SettingsPage {
    id: root
    title: "Wallpaper"
    subtitle: "Where wallpapers live and how they are applied."
    iconPath: "M3 5a2 2 0 0 1 2-2h14a2 2 0 0 1 2 2v14a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2z M8.5 10a1.5 1.5 0 1 0 0-3 1.5 1.5 0 0 0 0 3 M21 15l-5-5L5 21"

    SettingsSectionLabel { text: "Library and apply" }

    Wallpaper {
        width: parent.width
        height: implicitHeight
    }
}
