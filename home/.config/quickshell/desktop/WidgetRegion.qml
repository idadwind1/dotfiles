import QtQuick
import Quickshell

Region {
    required property Item widget
    x: widget.x
    y: widget.y
    width: widget.visible ? widget.width : 0
    height: widget.visible ? widget.height : 0
}
