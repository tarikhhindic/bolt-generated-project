import Foundation
import AVFoundation
import Combine

struct AudioUnitComponent: Identifiable {
    let id: String
    let name: String
    let manufacturer: String
    let version: String
    let type: String
    let subType: String

    init(component: AVAudioUnitComponent) {
        // Unique ID based on type, subtype, and manufacturer
        self.id = "\(component.audioComponentDescription.componentType)-\(component.audioComponentDescription.componentSubType)-\(component.audioComponentDescription.componentManufacturer)"
        self.name = component.name
        self.manufacturer = component.manufacturerName
        self.version = component.versionString
        self.type = String(format: "%08X", component.audioComponentDescription.componentType)
        self.subType = String(format: "%08X", component.audioComponentDescription.componentSubType)
    }
}

class AudioUnitManager: ObservableObject {
    @Published var installedComponents: [AudioUnitComponent] = []
    @Published var isScanning: Bool = false
    @Published var error: String?

    func scanForComponents() {
        self.isScanning = true
        self.error = nil

        // AVAudioUnitComponentManager.shared() is thread-safe, but UI updates must be on main thread.
        DispatchQueue.global(qos: .userInitiated).async {
            // We want to find all components that match any description.
            // Using a wildcard description to match everything.
            let description = AudioComponentDescription(
                componentType: 0,
                componentSubType: 0,
                componentManufacturer: 0,
                componentFlags: 0,
                componentFlagsMask: 0
            )

            let components = AVAudioUnitComponentManager.shared().components(matching: description)

            let auComponents = components.map { AudioUnitComponent(component: $0) }

            DispatchQueue.main.async {
                self.installedComponents = auComponents
                self.isScanning = false
            }
        }
    }
}
