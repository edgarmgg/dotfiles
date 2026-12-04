import QtQuick
import Quickshell.Io
import qs.Common
import qs.Services
import qs.Widgets
import qs.DCommon.Widgets
import qs.Modules.Plugins

PluginComponent {
    id: root

    property var popoutService: null

    onPillHoveredChanged: pillHovered ? showOverview(root) : hideOverview()

    readonly property real ramGb: DgopService.usedMemoryMB / 1024
    // La temperatura que se muestra es la más alta entre CPU y GPU.
    readonly property real temp: Math.max(DgopService.cpuTemperature || 0, DgopService.widgetGpu(0, null)?.temperature || 0)

    // RPM de los ventiladores (hwmon "thinkpad"; el número de hwmon cambia entre arranques).
    // Se muestra el más rápido de los dos.
    property int fanRpm: -1

    Process {
        id: fanReader
        command: ["sh", "-c", "cat /sys/class/hwmon/hwmon*/fan*_input 2>/dev/null | sort -n | tail -1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const value = parseInt(text.trim())
                root.fanRpm = isNaN(value) ? -1 : value
            }
        }
    }

    Timer {
        interval: 3000
        running: true
        repeat: true
        triggeredOnStart: true
        onTriggered: fanReader.running = true
    }

    // Bytes/s a texto corto (KB/s, MB/s).
    function formatRate(bytesPerSec) {
        const v = bytesPerSec || 0
        if (v >= 1048576)
            return (v / 1048576).toFixed(1) + " MB/s"
        return Math.round(v / 1024) + " KB/s"
    }

    // Resumen que sale al pasar el ratón por el widget.
    readonly property string overview: {
        const ramTotal = DgopService.totalMemoryMB / 1024
        const gpuTemp = DgopService.widgetGpu(0, null)?.temperature
        const lines = [
            "CPU • " + Math.round(DgopService.cpuUsage) + "% • " + Math.round(DgopService.cpuTemperature || 0) + "°",
            "RAM • " + ramGb.toFixed(1) + " / " + ramTotal.toFixed(1) + " GB"
        ]
        // La GPU solo sale si hay lectura de temperatura.
        if (gpuTemp)
            lines.push("GPU • " + Math.round(gpuTemp) + "°")
        lines.push("Red • ↓ " + formatRate(DgopService.networkRxRate) + " • ↑ " + formatRate(DgopService.networkTxRate))
        lines.push("Ventiladores • " + (fanRpm >= 0 ? fanRpm + " rpm" : "--"))
        return lines.join("\n")
    }

    Loader {
        id: tooltipLoader
        active: false
        sourceComponent: DTooltip {}
    }

    function showOverview(item) {
        tooltipLoader.active = true
        if (!tooltipLoader.item || !root.parentScreen)
            return
        const pos = item.mapToItem(null, item.width / 2, 0)
        const y = root.barThickness + root.barSpacing + Theme.spacingXS
        tooltipLoader.item.show(overview, pos.x, y, root.parentScreen, false, false)
    }

    function hideOverview() {
        if (tooltipLoader.item)
            tooltipLoader.item.hide()
        tooltipLoader.active = false
    }

    // Mismo clic que las píldoras de CPU y RAM: abre la lista de procesos.
    // El popup de procesos es un LazyLoader inactivo hasta que alguien lo activa
    // (los widgets de DMS lo hacen solos); si no, toggleProcessList no hace nada.
    property var pendingClick: null

    pillClickAction: (x, y, width, section, screen) => {
        DgopService.setSortBy("cpu")
        const args = [x, y, width, section, screen]
        if (PopoutService.processListPopout) {
            PopoutService.toggleProcessList(...args)
            return
        }
        pendingClick = args
        if (PopoutService.processListPopoutLoader)
            PopoutService.processListPopoutLoader.active = true
    }

    Timer {
        interval: 50
        repeat: true
        running: root.pendingClick !== null
        onTriggered: {
            if (!PopoutService.processListPopout)
                return
            const args = root.pendingClick
            root.pendingClick = null
            PopoutService.toggleProcessList(...args)
        }
    }

    Ref {
        service: DgopService
        modules: ["cpu", "memory", "gpu", "network"]
        active: true
    }

    horizontalBarPill: Component {
        Row {
            spacing: Theme.spacingS

            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: "memory_alt"
                size: root.iconSize
                color: Theme.widgetIconColor
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.ramGb ? root.ramGb.toFixed(1) + " GB" : "-- GB"
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
            }

            DIcon {
                anchors.verticalCenter: parent.verticalCenter
                name: "thermostat"
                size: root.iconSize
                color: Theme.widgetIconColor
            }

            StyledText {
                anchors.verticalCenter: parent.verticalCenter
                text: root.temp ? Math.round(root.temp) + "°" : "--°"
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
            }
        }
    }

    verticalBarPill: Component {
        Column {
            spacing: Theme.spacingXXS

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.ramGb ? root.ramGb.toFixed(1) : "--"
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
            }

            StyledText {
                anchors.horizontalCenter: parent.horizontalCenter
                text: root.temp ? Math.round(root.temp).toString() : "--"
                font.pixelSize: root.textSize
                color: Theme.widgetTextColor
            }
        }
    }
}
