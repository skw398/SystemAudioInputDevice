import CoreAudio
import Foundation

let deviceName = "SystemAudioInputDevice"
let tapName = "\(deviceName) Tap"

func install() {
    let tapDescription = CATapDescription()
    tapDescription.name = tapName
    tapDescription.uuid = UUID()
    tapDescription.isPrivate = false
    tapDescription.isExclusive = true
    tapDescription.isMixdown = true

    var createdTapID = AudioObjectID(kAudioObjectUnknown)
    let tapErr = AudioHardwareCreateProcessTap(tapDescription, &createdTapID)
    guard tapErr == noErr else {
        print("💥 Failed to create tap: \(tapErr)")
        exit(1)
    }

    let aggregateDescription: [String: Any] = [
        kAudioAggregateDeviceNameKey: deviceName,
        kAudioAggregateDeviceUIDKey: "\(deviceName)_\(UUID().uuidString)",
        kAudioAggregateDeviceIsPrivateKey: false,
        kAudioAggregateDeviceIsStackedKey: false,
        kAudioAggregateDeviceTapListKey: [
            [
                kAudioSubTapUIDKey: tapDescription.uuid.uuidString,
                kAudioSubTapDriftCompensationKey: true,
            ]
        ],
    ]
    var aggregateID: AudioObjectID = 0
    let aggregateErr = AudioHardwareCreateAggregateDevice(
        aggregateDescription as CFDictionary, &aggregateID,
    )
    guard aggregateErr == noErr else {
        print("💥 Failed to create aggregate device: \(aggregateErr)")
        exit(1)
    }

    print("✅ \(deviceName) has been installed.")
}

func uninstall() {
    let aggregates = findAggregateDevices(named: deviceName)
    for aggregate in aggregates {
        let err = AudioHardwareDestroyAggregateDevice(aggregate)
        if err != noErr {
            print("💥 Failed to destroy aggregate device \(aggregate): \(err)")
        }
    }

    let taps = findTaps(named: tapName)
    for tap in taps {
        let err = AudioHardwareDestroyProcessTap(tap)
        if err != noErr {
            print("💥 Failed to destroy tap \(tap): \(err)")
        }
    }

    if aggregates.isEmpty, taps.isEmpty {
        print("\(deviceName) is not installed.")
    } else {
        print("✅ \(deviceName) has been removed.")
    }
}

func findAggregateDevices(named name: String) -> [AudioObjectID] {
    var address = AudioObjectPropertyAddress(
        mSelector: kAudioHardwarePropertyDevices,
        mScope: kAudioObjectPropertyScopeGlobal,
        mElement: kAudioObjectPropertyElementMain,
    )
    var size = UInt32(MemoryLayout<AudioObjectID>.size)
    guard
        AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size)
            == noErr
    else { return [] }
    let count = Int(size) / MemoryLayout<AudioObjectID>.size
    var devices = [AudioObjectID](repeating: 0, count: count)
    guard
        AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &devices,
        ) == noErr
    else { return [] }

    return devices.filter { device in
        audioObjectName(device) == name
    }
}

func findTaps(named name: String) -> [AudioObjectID] {
    var address = AudioObjectPropertyAddress(
        mSelector: kAudioHardwarePropertyTapList,
        mScope: kAudioObjectPropertyScopeGlobal,
        mElement: kAudioObjectPropertyElementMain,
    )
    var size = UInt32(MemoryLayout<AudioObjectID>.size)
    guard
        AudioObjectGetPropertyDataSize(AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size)
            == noErr
    else { return [] }
    let count = Int(size) / MemoryLayout<AudioObjectID>.size
    var taps = [AudioObjectID](repeating: 0, count: count)
    guard
        AudioObjectGetPropertyData(
            AudioObjectID(kAudioObjectSystemObject), &address, 0, nil, &size, &taps,
        ) == noErr
    else { return [] }

    return taps.filter { tap in
        tapDescription(tap)?.name == name
    }
}

func audioObjectName(_ objectID: AudioObjectID) -> String? {
    var address = AudioObjectPropertyAddress(
        mSelector: kAudioObjectPropertyName,
        mScope: kAudioObjectPropertyScopeGlobal,
        mElement: kAudioObjectPropertyElementMain,
    )
    var name: CFString = "" as CFString
    var size = UInt32(MemoryLayout<CFString>.size)
    let err = withUnsafeMutablePointer(to: &name) { namePointer in
        AudioObjectGetPropertyData(objectID, &address, 0, nil, &size, namePointer)
    }
    guard err == noErr else {
        return nil
    }
    return name as String
}

func tapDescription(_ tapID: AudioObjectID) -> CATapDescription? {
    var address = AudioObjectPropertyAddress(
        mSelector: kAudioTapPropertyDescription,
        mScope: kAudioObjectPropertyScopeGlobal,
        mElement: kAudioObjectPropertyElementMain,
    )
    var description: CATapDescription?
    var size = UInt32(MemoryLayout<CATapDescription?>.size)
    let err = withUnsafeMutablePointer(to: &description) { descriptionPointer in
        AudioObjectGetPropertyData(tapID, &address, 0, nil, &size, descriptionPointer)
    }
    guard err == noErr else {
        return nil
    }
    return description
}
