# iOS Audio Unit Utility

This directory contains the source code for an iOS utility application that:
1.  Scans the local device for installed Audio Unit (AUv3) components.
2.  Allows discovering new music plugins via the iTunes Search API.

## How to use

1.  Open Xcode.
2.  Create a new iOS Project (App).
3.  Name it "MiniPlayer" (or whatever you prefer).
4.  Ensure Interface is set to **SwiftUI** and Language is **Swift**.
5.  Replace the contents of the generated files with the files in this directory:
    -   `MiniPlayerApp.swift` (Entry point)
    -   `ContentView.swift` (UI)
    -   Copy `AudioUnitManager.swift` into the project.
    -   Copy `ITunesSearchManager.swift` into the project.
6.  Add `AVFoundation` capability if prompted (though it should be available by default).
7.  Run on a real iOS device to see actual installed AUv3 plugins (Simulator might not have many or any).

## Requirements

-   iOS 15.0+ (SwiftUI concurrency support)
-   Xcode 13+
