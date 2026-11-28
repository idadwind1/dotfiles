import Quickshell
import Quickshell.Wayland

PanelWindow {
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.layer: WlrLayer.Bottom
}
