import QtQuick
import Quickshell

Region {
    required property Item widget
    x: widget.x
    y: widget.y
    width: widget.visible && widget.enabled ? widget.width : 0
    height: widget.visible && widget.enabled ? widget.height : 0
}
