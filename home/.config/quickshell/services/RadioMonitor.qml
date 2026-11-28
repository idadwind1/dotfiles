import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: monitor
    signal reported(bool blocked)

    Process {
        id: radioEvents
        command: ["stdbuf", "-oL", "rfkill", "event"]
        running: true
        property var radios: ({})
        property var changedRadios: ({})

        stdout: SplitParser {
            onRead: line => {
                const event = line.match(/idx (\d+) type (\d+) op (\d+) soft ([01]) hard ([01])/);
                if (!event)
                    return;

                const [, index, , operation, soft, hard] = event.map(Number);
                const blocked = Boolean(soft || hard);
                const previous = radioEvents.radios[index];
                if (operation === 1)
                    delete radioEvents.radios[index];
                else if (operation === 0 || operation === 2)
                    radioEvents.radios[index] = blocked;

                if (operation === 2 && blocked !== previous) {
                    radioEvents.changedRadios[index] = true;
                    rfkillDebounce.restart();
                }
            }
        }
    }

    Timer {
        id: rfkillDebounce
        interval: 120
        onTriggered: {
            const states = Object.values(radioEvents.radios);
            const changedCount = Object.keys(radioEvents.changedRadios).length;
            radioEvents.changedRadios = ({});

            if (changedCount > 1 && states.length > 0) {
                const allBlocked = states.every(blocked => blocked);
                const allUnblocked = states.every(blocked => !blocked);
                if (allBlocked || allUnblocked) {
                    monitor.reported(allBlocked);
                }
            }
        }
    }
}
