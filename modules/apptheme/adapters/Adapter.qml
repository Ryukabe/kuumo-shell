import QtQuick
import Quickshell
import Quickshell.Io

// What every app adapter shares: a name, whether it is switched on, the palette it last
// applied, and a runner for its shell script. An adapter adds apply(palette), and revert()
// if it changes something of yours that must be put back when it is switched off.
Scope {
    id: root

    property string key: ""
    property string label: ""
    property bool enabled: false
    // The palette signature last applied ("" until the first apply since the shell started)
    property string applied: ""

    // The next script to run, kept while the last one is still going: only the newest counts
    property var queued: null

    // Runs `sh -c script sh args...`
    function run(script, args) {
        root.queued = { script: script, args: args }
        if (!job.running) root.startNext()
    }

    function startNext() {
        if (root.queued === null) return
        const next = root.queued
        root.queued = null
        job.command = ["sh", "-c", next.script, "sh"].concat(next.args)
        job.running = true
    }

    Process {
        id: job
        stderr: SplitParser {
            onRead: data => console.warn("[AppTheme " + root.label + "] " + data)
        }
        onExited: exitCode => {
            if (exitCode !== 0) console.warn("[AppTheme " + root.label + "] exit code " + exitCode)
            root.startNext()
        }
    }
}