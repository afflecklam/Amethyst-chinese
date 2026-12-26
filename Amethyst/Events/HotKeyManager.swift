//
//  HotKeyManager.swift
//  Amethyst
//
//  Created by Ian Ynda-Hummel on 5/15/16.
//  Copyright © 2016 Ian Ynda-Hummel. All rights reserved.
//

import Carbon
import Foundation
import Silica

// Type for defining key code.
typealias AMKeyCode = Int

// Type for defining modifier flags.
typealias AMModifierFlags = NSEvent.ModifierFlags

// Specific key code defined to be invalid.
// Can be used to identify if a returned key code is valid or not.
private let AMKeyCodeInvalid: AMKeyCode = 0xFF

typealias HotKeyHandler = () -> Void

class HotKeyManager<Application: ApplicationType>: NSObject {
    private let userConfiguration: UserConfiguration

    private(set) lazy var stringToKeyCodes: [String: [AMKeyCode]] = {
        return self.constructKeyCodeMap()
    }()

    init(userConfiguration: UserConfiguration) {
        self.userConfiguration = userConfiguration
        super.init()
        _ = constructKeyCodeMap()
    }

    private static func keyCodeForNumber(_ number: NSNumber) -> AMKeyCode {
        let string = "\(number)"

        guard !string.isEmpty else {
            return AMKeyCodeInvalid
        }

        switch string.last! {
        case "1":
            return kVK_ANSI_1
        case "2":
            return kVK_ANSI_2
        case "3":
            return kVK_ANSI_3
        case "4":
            return kVK_ANSI_4
        case "5":
            return kVK_ANSI_5
        case "6":
            return kVK_ANSI_6
        case "7":
            return kVK_ANSI_7
        case "8":
            return kVK_ANSI_8
        case "9":
            return kVK_ANSI_9
        case "0":
            return kVK_ANSI_0
        default:
            return AMKeyCodeInvalid
        }
    }

    func setUpWithWindowManager(_ windowManager: WindowManager<Application>, configuration: UserConfiguration, appDelegate: AppDelegate) {
        constructCommandWithCommandKey(CommandKey.cycleLayoutForward.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.cycleLayoutForward()
        }

        constructCommandWithCommandKey(CommandKey.cycleLayoutBackward.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.cycleLayoutBackward()
        }

        constructCommandWithCommandKey(CommandKey.shrinkMain.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let panedLayout = layout as? PanedLayout {
                    panedLayout.shrinkMainPane()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.expandMain.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let panedLayout = layout as? PanedLayout {
                    panedLayout.expandMainPane()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.increaseMain.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let panedLayout = layout as? PanedLayout {
                    panedLayout.increaseMainPaneCount()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.decreaseMain.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let panedLayout = layout as? PanedLayout {
                    panedLayout.decreaseMainPaneCount()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.command1.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let customLayout = layout as? CustomLayout {
                    customLayout.command1()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.command2.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let customLayout = layout as? CustomLayout {
                    customLayout.command2()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.command3.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let customLayout = layout as? CustomLayout {
                    customLayout.command3()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.command4.rawValue) {
            let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
            screenManager?.updateCurrentLayout { layout in
                if let customLayout = layout as? CustomLayout {
                    customLayout.command4()
                }
            }
        }

        constructCommandWithCommandKey(CommandKey.focusCCW.rawValue) {
            windowManager.focusTransitionCoordinator.moveFocusCounterClockwise()
        }

        constructCommandWithCommandKey(CommandKey.focusCW.rawValue) {
            windowManager.focusTransitionCoordinator.moveFocusClockwise()
        }

        constructCommandWithCommandKey(CommandKey.focusMain.rawValue) {
            windowManager.focusTransitionCoordinator.moveFocusToMain()
        }

        constructCommandWithCommandKey(CommandKey.focusScreenCCW.rawValue) {
            windowManager.focusTransitionCoordinator.moveFocusScreenCounterClockwise()
        }

        constructCommandWithCommandKey(CommandKey.focusScreenCW.rawValue) {
            windowManager.focusTransitionCoordinator.moveFocusScreenClockwise()
        }

        constructCommandWithCommandKey(CommandKey.swapScreenCCW.rawValue) {
            windowManager.windowTransitionCoordinator.swapFocusedWindowScreenCounterClockwise()
        }

        constructCommandWithCommandKey(CommandKey.swapScreenCW.rawValue) {
            windowManager.windowTransitionCoordinator.swapFocusedWindowScreenClockwise()
        }

        constructCommandWithCommandKey(CommandKey.swapCCW.rawValue) {
            windowManager.windowTransitionCoordinator.swapFocusedWindowCounterClockwise()
        }

        constructCommandWithCommandKey(CommandKey.swapCW.rawValue) {
            windowManager.windowTransitionCoordinator.swapFocusedWindowClockwise()
        }

        constructCommandWithCommandKey(CommandKey.swapMain.rawValue) {
            windowManager.windowTransitionCoordinator.swapFocusedWindowToMain()
        }

        constructCommandWithCommandKey(CommandKey.displayCurrentLayout.rawValue) {
            DispatchQueue.main.async {
                windowManager.displayCurrentLayout()
            }
        }

        (1...5).forEach { screenNumber in
            let focusCommandKey = "\(CommandKey.focusScreenPrefix.rawValue)-\(screenNumber)"
            let throwCommandKey = "\(CommandKey.throwScreenPrefix.rawValue)-\(screenNumber)"

            self.constructCommandWithCommandKey(focusCommandKey) {
                windowManager.focusTransitionCoordinator.focusScreen(at: screenNumber - 1)
            }

            self.constructCommandWithCommandKey(throwCommandKey) {
                windowManager.windowTransitionCoordinator.throwToScreenAtIndex(screenNumber - 1)
            }
        }

        (1...16).forEach { spaceNumber in
            let commandKey = "\(CommandKey.throwSpacePrefix.rawValue)-\(spaceNumber)"

            self.constructCommandWithCommandKey(commandKey) {
                windowManager.windowTransitionCoordinator.pushFocusedWindowToSpace(spaceNumber - 1)
            }
        }

        constructCommandWithCommandKey(CommandKey.throwSpaceLeft.rawValue) {
            windowManager.windowTransitionCoordinator.pushFocusedWindowToSpaceLeft()
        }

        constructCommandWithCommandKey(CommandKey.throwSpaceRight.rawValue) {
            windowManager.windowTransitionCoordinator.pushFocusedWindowToSpaceRight()
        }

        constructCommandWithCommandKey(CommandKey.toggleFloat.rawValue) {
            windowManager.toggleFloatForFocusedWindow()
        }

        constructCommandWithCommandKey(CommandKey.toggleTiling.rawValue) {
            self.userConfiguration.tilingEnabled = !self.userConfiguration.tilingEnabled
            windowManager.markAllScreensForReflow()
        }

        constructCommandWithCommandKey(CommandKey.enableTiling.rawValue) {
            guard !self.userConfiguration.tilingEnabled else { return }
            self.userConfiguration.tilingEnabled = true
            windowManager.markAllScreensForReflow()
        }

        constructCommandWithCommandKey(CommandKey.disableTiling.rawValue) {
            guard self.userConfiguration.tilingEnabled else { return }
            self.userConfiguration.tilingEnabled = false
            windowManager.markAllScreensForReflow()
        }

        constructCommandWithCommandKey(CommandKey.reevaluateWindows.rawValue) {
            windowManager.reevaluateWindows()
        }

        constructCommandWithCommandKey(CommandKey.toggleFocusFollowsMouse.rawValue) {
            self.userConfiguration.toggleFocusFollowsMouse()
        }

        constructCommandWithCommandKey(CommandKey.resetLayouts.rawValue) { [weak appDelegate] in
            appDelegate?.resetLayouts(self)
        }
        constructCommandWithCommandKey(CommandKey.relaunchAmethyst.rawValue) { [weak appDelegate] in
            appDelegate?.relaunch(self)
        }

        constructCommandWithCommandKey(CommandKey.toggleNewWindowsToMain.rawValue) {
            self.userConfiguration.toggleNewWindowsToMain()
            DispatchQueue.main.async {
                windowManager.displayNewWindowsToMainHUD()
            }
        }

        constructCommandWithCommandKey(CommandKey.increaseWindowMaxCount.rawValue) {
            self.userConfiguration.increaseWindowMaxCount()
            windowManager.markAllScreensForReflow()
            DispatchQueue.main.async {
                windowManager.displayWindowCountHUD()
            }
        }

        constructCommandWithCommandKey(CommandKey.decreaseWindowMaxCount.rawValue) {
            self.userConfiguration.decreaseWindowMaxCount()
            windowManager.markAllScreensForReflow()
            DispatchQueue.main.async {
                windowManager.displayWindowCountHUD()
            }
        }

        LayoutType<Application.Window>.availableLayoutStrings().forEach { (layoutKey, _) in
            self.constructCommandWithCommandKey(UserConfiguration.constructLayoutKeyString(layoutKey)) {
                let screenManager: ScreenManager<WindowManager<Application>>? = windowManager.focusedScreenManager()
                screenManager?.selectLayout(layoutKey)
            }
        }
    }

    private func constructKeyCodeMap() -> [String: [AMKeyCode]] {
        var stringToKeyCodes: [String: [AMKeyCode]] = [:]

        // Generate unicode character keymapping from keyboard layout data.  We go
        // through all keycodes and create a map of string representations to a list
        // of key codes. It has to map to a list because a string representation
        // canmap to multiple codes (e.g., 1 and numpad 1 both have string
        // representation "1").
        var currentKeyboard = TISCopyCurrentKeyboardInputSource().takeRetainedValue()
        var rawLayoutData = TISGetInputSourceProperty(currentKeyboard, kTISPropertyUnicodeKeyLayoutData)

        if rawLayoutData == nil {
            currentKeyboard = TISCopyCurrentASCIICapableKeyboardLayoutInputSource().takeUnretainedValue()
            rawLayoutData = TISGetInputSourceProperty(currentKeyboard, kTISPropertyUnicodeKeyLayoutData)
        }

        // Get the layout
        let layoutData = unsafeBitCast(rawLayoutData, to: CFData.self)
        let layout: UnsafePointer<UCKeyboardLayout> = unsafeBitCast(CFDataGetBytePtr(layoutData), to: UnsafePointer<UCKeyboardLayout>.self)

        var keysDown: UInt32 = 0
        var chars: [UniChar] = [0, 0, 0, 0]
        var realLength: Int = 0

        for keyCode in (0..<AMKeyCodeInvalid) {
            switch keyCode {
            case
            kVK_ANSI_Keypad0,
            kVK_ANSI_Keypad1,
            kVK_ANSI_Keypad2,
            kVK_ANSI_Keypad3,
            kVK_ANSI_Keypad4,
            kVK_ANSI_Keypad5,
            kVK_ANSI_Keypad6,
            kVK_ANSI_Keypad7,
            kVK_ANSI_Keypad8,
            kVK_ANSI_Keypad9:
                continue
            default:
                break
            }

            UCKeyTranslate(layout,
                           UInt16(keyCode),
                           UInt16(kUCKeyActionDisplay),
                           0,
                           UInt32(LMGetKbdType()),
                           UInt32(kUCKeyTranslateNoDeadKeysBit),
                           &keysDown,
                           chars.count,
                           &realLength,
                           &chars)

            let string = CFStringCreateWithCharacters(kCFAllocatorDefault, chars, realLength) as String

            if let keyCodes = stringToKeyCodes[string] {
                var mutableKeyCodes = keyCodes
                mutableKeyCodes.append(keyCode)
                stringToKeyCodes[string] = mutableKeyCodes
            } else {
                stringToKeyCodes[string] = [keyCode]
            }
        }

        // Add codes for non-printable characters. They are not printable so they
        // are not generated from the keyboard layout data.
        stringToKeyCodes["space"] = [kVK_Space]
        stringToKeyCodes["enter"] = [kVK_Return]
        stringToKeyCodes["up"] = [kVK_UpArrow]
        stringToKeyCodes["right"] = [kVK_RightArrow]
        stringToKeyCodes["down"] = [kVK_DownArrow]
        stringToKeyCodes["left"] = [kVK_LeftArrow]
        stringToKeyCodes["delete"] = [kVK_Delete]

        return stringToKeyCodes
    }

    private func constructCommandWithCommandKey(_ commandKey: String, handler: @escaping HotKeyHandler) {
        userConfiguration.constructCommand(for: self, commandKey: commandKey, handler: handler)
    }

    private func carbonModifiersFromModifiers(_ modifiers: UInt) -> UInt32 {
        var carbonModifiers: UInt32 = 0

        if (modifiers & UInt(NSEvent.ModifierFlags.shift.rawValue)) > 0 {
            carbonModifiers = carbonModifiers | UInt32(shiftKey)
        }

        if (modifiers & UInt(NSEvent.ModifierFlags.command.rawValue)) > 0 {
            carbonModifiers = carbonModifiers | UInt32(cmdKey)
        }

        if (modifiers & UInt(NSEvent.ModifierFlags.option.rawValue)) > 0 {
            carbonModifiers = carbonModifiers | UInt32(optionKey)
        }

        if (modifiers & UInt(NSEvent.ModifierFlags.control.rawValue)) > 0 {
            carbonModifiers = carbonModifiers | UInt32(controlKey)
        }

        return carbonModifiers
    }

    static func hotKeyNameToDefaultsKey() -> [[String]] {
        var hotKeyNameToDefaultsKey: [[String]] = []

        hotKeyNameToDefaultsKey.append([NSLocalizedString("Cycle layout forward", comment: ""), CommandKey.cycleLayoutForward.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Cycle layout backwards", comment: ""), CommandKey.cycleLayoutBackward.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Shrink main pane", comment: ""), CommandKey.shrinkMain.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Expand main pane", comment: ""), CommandKey.expandMain.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Increase main pane count", comment: ""), CommandKey.increaseMain.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Decrease main pane count", comment: ""), CommandKey.decreaseMain.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Increase window max count", comment: ""), CommandKey.increaseWindowMaxCount.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Decrease window max count", comment: ""), CommandKey.decreaseWindowMaxCount.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Custom layout command 1", comment: ""), CommandKey.command1.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Custom layout command 2", comment: ""), CommandKey.command2.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Custom layout command 3", comment: ""), CommandKey.command3.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Custom layout command 4", comment: ""), CommandKey.command4.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Move focus counter clockwise", comment: ""), CommandKey.focusCCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Move focus clockwise", comment: ""), CommandKey.focusCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Move focus to main window", comment: ""), CommandKey.focusMain.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Move focus to counter clockwise screen", comment: ""), CommandKey.focusScreenCCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Move focus to clockwise screen", comment: ""), CommandKey.focusScreenCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Swap focused window to counter clockwise screen", comment: ""), CommandKey.swapScreenCCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Swap focused window to clockwise screen", comment: ""), CommandKey.swapScreenCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Swap focused window counter clockwise", comment: ""), CommandKey.swapCCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Swap focused window clockwise", comment: ""), CommandKey.swapCW.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Swap focused window with main window", comment: ""), CommandKey.swapMain.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Force windows to be reevaluated", comment: ""), CommandKey.reevaluateWindows.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Throw focused window to space left", comment: ""), CommandKey.throwSpaceLeft.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Throw focused window to space right", comment: ""), CommandKey.throwSpaceRight.rawValue])

        (1...16).forEach { spaceNumber in
            let name = String(format: NSLocalizedString("Throw focused window to space %d", comment: ""), spaceNumber)

            hotKeyNameToDefaultsKey.append([name, "\(CommandKey.throwSpacePrefix.rawValue)-\(spaceNumber)"])
        }

        (1...5).forEach { screenNumber in
            let focusCommandName = String(format: NSLocalizedString("Focus screen %d", comment: ""), screenNumber)
            let throwCommandName = String(format: NSLocalizedString("Throw focused window to screen %d", comment: ""), screenNumber)
            let focusCommandKey = "\(CommandKey.focusScreenPrefix.rawValue)-\(screenNumber)"
            let throwCommandKey = "\(CommandKey.throwScreenPrefix.rawValue)-\(screenNumber)"

            hotKeyNameToDefaultsKey.append([focusCommandName, focusCommandKey])
            hotKeyNameToDefaultsKey.append([throwCommandName, throwCommandKey])
        }

        hotKeyNameToDefaultsKey.append([NSLocalizedString("Toggle float for focused window", comment: ""), CommandKey.toggleFloat.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Display current layout", comment: ""), CommandKey.displayCurrentLayout.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Toggle focus follows mouse", comment: ""), CommandKey.toggleFocusFollowsMouse.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Toggle global tiling", comment: ""), CommandKey.toggleTiling.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Enable global tiling", comment: ""), CommandKey.enableTiling.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Disable global tiling", comment: ""), CommandKey.disableTiling.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Toggle new windows to main pane sending", comment: ""), CommandKey.toggleNewWindowsToMain.rawValue])

        for (layoutKey, layoutName) in LayoutType<Application.Window>.availableLayoutStrings() {
            let commandName = String(format: NSLocalizedString("Select %@ layout", comment: ""), layoutName)
            let commandKey = "select-\(layoutKey)-layout"
            hotKeyNameToDefaultsKey.append([commandName, commandKey])
        }

        hotKeyNameToDefaultsKey.append([NSLocalizedString("Reset layouts", comment: ""), CommandKey.resetLayouts.rawValue])
        hotKeyNameToDefaultsKey.append([NSLocalizedString("Relaunch Amethyst", comment: ""), CommandKey.relaunchAmethyst.rawValue])

        return hotKeyNameToDefaultsKey
    }
}
