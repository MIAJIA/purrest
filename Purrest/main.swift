import Cocoa

setbuf(stdout, nil)  // line-buffered for tail-friendly debug logs

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)  // menu-bar only, no Dock icon

// DEBUG: confirm the app actually receives keystrokes. If this never fires while
// the break is showing, the window never became key and the OS isn't routing
// keystrokes to us at all.
NSEvent.addLocalMonitorForEvents(matching: .keyDown) { event in
    let chars = event.charactersIgnoringModifiers ?? "?"
    let cmd = event.modifierFlags.contains(.command) ? "⌘" : ""
    print("[debug] local keyDown keyCode=\(event.keyCode) chars='\(chars)' \(cmd)")
    return event  // pass through, don't consume
}

app.run()
