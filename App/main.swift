import Cocoa

// Host app exists only because extensions must ship inside one. Launching it
// opens the Finder extensions pane so the user can toggle the extension, then quits.
NSWorkspace.shared.open(URL(string: "x-apple.systempreferences:com.apple.ExtensionsPreferences")!)
