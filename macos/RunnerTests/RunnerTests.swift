import Cocoa
import FlutterMacOS
import XCTest
import GameController
@testable import broomm

private class InputTestWindow: MainFlutterWindow {
  var events: [String] = []
  override func input(_ value: String) { events.append(value) }
}

private class QuitTestWindow: MainFlutterWindow {
  var replies: [(Any?) -> Void] = []
  var fallbacks = 0
  override var closeReplyTimeout: TimeInterval { 0.04 }
  override func sendCloseRequest(_ reply: @escaping (Any?) -> Void) { replies.append(reply) }
  override func presentQuitRecovery() { fallbacks += 1 }
}

class RunnerTests: XCTestCase {
  func testDisconnectedCemuOutput() {
    XCTAssertEqual(cemuOutputAvailable(UUID().uuidString), false)
  }

  @MainActor
  func testCemuFocusLossKeepsControllerIdentityButReleasesInput() throws {
    let controller = GCController.withExtendedGamepad()
    let pad = try XCTUnwrap(controller.extendedGamepad)
    pad.buttonA.setValue(1)
    pad.leftThumbstick.setValueForXAxis(1, yAxis: 0)
    let active = BroommRemoteScreen.controllerReport(controller, focused: true, playingCemu: true)
    let inactive = BroommRemoteScreen.controllerReport(controller, focused: false, playingCemu: true)
    XCTAssertEqual(active["buttons"] as? Int, 1)
    XCTAssertEqual(try XCTUnwrap(active["device"] as? String), inactive["device"] as? String)
    XCTAssertEqual(inactive["connected"] as? Bool, true)
    XCTAssertEqual(inactive["buttons"] as? Int, 0)
    XCTAssertEqual(inactive["axes"] as? [Int], [0,0,0,0,0,0])
    let removed = BroommRemoteScreen.controllerReport(nil, focused: false, playingCemu: true)
    XCTAssertEqual(removed["connected"] as? Bool, false)
    XCTAssertNil(removed["device"])
  }

  func testRemoteGamePadVideoRetainsWideAspectWithinSourcePixels() throws {
    let large = try XCTUnwrap(remoteVideoCaptureSize(sourceWidth: 3840, sourceHeight: 2160, widescreen: true))
    XCTAssertEqual(large.width, 2560)
    XCTAssertEqual(large.height, 1440)
    for (width, height) in [(854.0, 480.0), (1901.5, 1070.5)] {
      let size = try XCTUnwrap(remoteVideoCaptureSize(sourceWidth: width, sourceHeight: height, widescreen: true))
      XCTAssertLessThanOrEqual(Double(size.width), width)
      XCTAssertLessThanOrEqual(Double(size.height), height)
      XCTAssertEqual(size.width * 9, size.height * 16)
      XCTAssertEqual(size.width % 2, 0)
      XCTAssertEqual(size.height % 2, 0)
    }
  }

  func testRemoteVideoRetainsHighResolutionWithinItsPixelBudget() throws {
    let size = try XCTUnwrap(remoteVideoCaptureSize(sourceWidth: 2456, sourceHeight: 1842))
    XCTAssertEqual(size.width, 2456)
    XCTAssertEqual(size.height, 1842)
    let large = try XCTUnwrap(remoteVideoCaptureSize(sourceWidth: 3840, sourceHeight: 2880))
    XCTAssertEqual(large.width, 2560)
    XCTAssertEqual(large.height, 1920)
  }

  func testRemoteVideoDoesNotUpscaleSmallOrFractionalSources() throws {
    for (width, height) in [(1280.0, 960.0), (1001.5, 751.5)] {
      let size = try XCTUnwrap(remoteVideoCaptureSize(sourceWidth: width, sourceHeight: height))
      XCTAssertLessThanOrEqual(Double(size.width), width)
      XCTAssertLessThanOrEqual(Double(size.height), height)
      XCTAssertEqual(size.width * 3, size.height * 4)
      XCTAssertEqual(size.width % 2, 0)
      XCTAssertEqual(size.height % 2, 0)
    }
  }

  func testRemoteVideoRejectsUnknownOrEmptySourcePixels() {
    for value in [Double.nan, Double.infinity, -1, 0, 1] {
      XCTAssertNil(remoteVideoCaptureSize(sourceWidth: value, sourceHeight: 1536))
      XCTAssertNil(remoteVideoCaptureSize(sourceWidth: 2048, sourceHeight: value))
    }
  }

  @MainActor
  private func setButton(_ button: GCControllerButtonInput, pressed: Bool) async throws {
    let handler = try XCTUnwrap(button.pressedChangedHandler)
    let delivered = expectation(description: "Native button \(pressed ? "press" : "release") delivered")
    button.pressedChangedHandler = { button, value, down in
      handler(button, value, down)
      // Production Shift handling posts to the main queue. Acknowledge only
      // after that work, rather than assuming a short run-loop sleep drains it.
      DispatchQueue.main.async {
        XCTAssertEqual(down, pressed)
        delivered.fulfill()
      }
    }
    defer { button.pressedChangedHandler = handler }
    button.setValue(pressed ? 1 : 0)
    await fulfillment(of: [delivered], timeout: 1)
  }

  @MainActor
  private func iconPixels(_ image: NSImage) throws -> Data {
    let bitmap = try XCTUnwrap(NSBitmapImageRep(bitmapDataPlanes: nil,
      pixelsWide: 64, pixelsHigh: 64, bitsPerSample: 8, samplesPerPixel: 4,
      hasAlpha: true, isPlanar: false, colorSpaceName: .deviceRGB,
      bytesPerRow: 256, bitsPerPixel: 32))
    let context = try XCTUnwrap(NSGraphicsContext(bitmapImageRep: bitmap))
    try XCTUnwrap(bitmap.bitmapData).initialize(repeating: 0, count: 64 * 256)
    NSGraphicsContext.saveGraphicsState()
    defer { NSGraphicsContext.restoreGraphicsState() }
    NSGraphicsContext.current = context
    image.draw(in: NSRect(x: 0, y: 0, width: 64, height: 64), from: .zero,
      operation: .copy, fraction: 1)
    return Data(bytes: try XCTUnwrap(bitmap.bitmapData), count: 64 * 256)
  }

  @MainActor
  func testRunningIconUsesThePackagedArtworkEvenAfterAPlaceholder() throws {
    let application = NSApplication.shared
    let before = application.applicationIconImage
    defer { application.applicationIconImage = before }
    let placeholder = NSImage(size: NSSize(width: 16, height: 16))
    application.applicationIconImage = placeholder
    let url = try XCTUnwrap(Bundle.main.url(forResource: "AppIcon", withExtension: "icns"))
    let expected = try XCTUnwrap(NSImage(contentsOf: url))
    XCTAssertTrue(AppDelegate.applyApplicationIcon(to: application))
    let actual = try XCTUnwrap(application.applicationIconImage)
    for (name, image) in [("Dock icon readback", actual), ("Bundled icon", expected)] {
      let attachment = XCTAttachment(image: image)
      attachment.name = name
      attachment.lifetime = .keepAlways
      add(attachment)
      print("\(name): \(image.size); representations: \(image.representations.map { "\($0.pixelsWide)x\($0.pixelsHigh)" })")
    }
    // AppKit converts this 8-bit ICNS into a color-managed 16-bit icon. Native
    // diagnostic PNGs confirm the same artwork, with ~0.6% mean channel error.
    // Bound rendered image error to 1%, rather than comparing TIFF encodings
    // or requiring equality through that system color/alpha conversion.
    let actualPixels = try iconPixels(actual), expectedPixels = try iconPixels(expected)
    let meanError = zip(actualPixels, expectedPixels).reduce(0.0) {
      $0 + Double(abs(Int($1.0) - Int($1.1)))
    } / Double(actualPixels.count * 255)
    XCTAssertLessThan(meanError, 0.01, "The running icon must render the bundled infinity artwork")
    XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "CFBundleIconFile") as? String, "AppIcon")
  }

  @MainActor
  func testMissingIconResourcePreservesTheCurrentRunningIcon() throws {
    let application = NSApplication.shared
    let before = application.applicationIconImage
    defer { application.applicationIconImage = before }
    let expected = try XCTUnwrap(before?.tiffRepresentation)
    XCTAssertFalse(AppDelegate.applyApplicationIcon(to: application, bundle: Bundle(for: RunnerTests.self)))
    XCTAssertEqual(application.applicationIconImage?.tiffRepresentation, expected)
  }

  @MainActor
  func testUnansweredQuitHasBoundedFallbackAndIgnoresStaleReply() {
    let window = QuitTestWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
    window.requestClose()
    window.requestClose()
    XCTAssertEqual(window.replies.count, 1, "Repeated Quit requests coalesce while Dart has not replied")
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.08))
    XCTAssertEqual(window.fallbacks, 1)
    window.requestClose()
    XCTAssertTrue(window.closeRequestPending)
    window.replies[0](true)
    XCTAssertTrue(window.closeRequestPending, "A late response cannot acknowledge the newer request")
    window.replies[1](true)
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.08))
    XCTAssertEqual(window.fallbacks, 1)
    XCTAssertFalse(window.closeRequestPending)
  }

  @MainActor
  func testQuitAcknowledgementOwnsDartFlowAndUnsupportedHandlerFallsBack() {
    let window = QuitTestWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
    window.requestClose()
    window.replies[0](true)
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.08))
    XCTAssertEqual(window.fallbacks, 0)
    window.requestClose()
    window.replies[1](FlutterMethodNotImplemented)
    RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.08))
    XCTAssertEqual(window.fallbacks, 1)
  }

  @MainActor
  func testGameControllerKeyboardShortcutEvents() async throws {
    let window = InputTestWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
    let controller = GCController.withExtendedGamepad()
    let pad = try XCTUnwrap(controller.extendedGamepad)
    window.observe(controller)
    let buttons: [(GCControllerButtonInput, String)] = [
      (pad.buttonY, "space"), (pad.buttonX, "search"),
      (try XCTUnwrap(pad.leftThumbstickButton), "caps"),
      (pad.leftShoulder, "caret-left"), (pad.rightShoulder, "caret-right"),
      (pad.buttonMenu, "home"), (pad.rightTrigger, "keyboard-enter"),
    ]
    for (button, action) in buttons {
      window.events.removeAll()
      try await setButton(button, pressed: true)
      XCTAssertEqual(window.events, [action])
      try await setButton(button, pressed: false)
      XCTAssertEqual(window.events, [action])
    }
  }

  @MainActor
  func testHeldShiftWaitsForEveryControllerRelease() async throws {
    let window = InputTestWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
    let a = GCController.withExtendedGamepad(), b = GCController.withExtendedGamepad()
    window.observe(a); window.observe(b)
    let first = try XCTUnwrap(a.extendedGamepad).leftTrigger
    let second = try XCTUnwrap(b.extendedGamepad).leftTrigger
    for (button, pressed) in [(first, true), (second, true), (first, false)] {
      try await setButton(button, pressed: pressed)
    }
    XCTAssertEqual(window.events, ["shift-down"])
    try await setButton(second, pressed: false)
    XCTAssertEqual(window.events, ["shift-down", "shift-up"])
  }

  @MainActor
  func testQueuedControllerShortcutWaitsForDeliveryAndCanBePressedAgain() async throws {
    let window = InputTestWindow(contentRect: .zero, styleMask: [], backing: .buffered, defer: true)
    let controller = GCController.withExtendedGamepad()
    let queue = DispatchQueue(label: "broomm.tests.controller-delivery")
    controller.handlerQueue = queue
    let button = try XCTUnwrap(controller.extendedGamepad).buttonY
    window.observe(controller)
    let handler = try XCTUnwrap(button.pressedChangedHandler)
    let blocked = expectation(description: "Controller callback queue held")
    let delivered = expectation(description: "Queued shortcut delivered on main")
    let resume = DispatchSemaphore(value: 0)
    queue.async { blocked.fulfill(); resume.wait() }
    // Always release the queue, including on a failed assertion or timeout.
    defer { resume.signal() }
    await fulfillment(of: [blocked], timeout: 1)
    button.pressedChangedHandler = { button, value, down in
      // Match production's main-queue input delivery in this background-queue
      // fixture; the normal shortcut test uses GameController's main queue.
      DispatchQueue.main.async {
        handler(button, value, down)
        delivered.fulfill()
      }
    }
    button.setValue(1)
    XCTAssertTrue(window.events.isEmpty, "Queued input must not be treated as delivered")
    resume.signal()
    await fulfillment(of: [delivered], timeout: 1)
    button.pressedChangedHandler = handler
    XCTAssertEqual(window.events, ["space"])
    // Return to the default delivery queue before touching the test window.
    controller.handlerQueue = .main
    try await setButton(button, pressed: false)
    XCTAssertEqual(window.events, ["space"], "Release must not type another space")
    try await setButton(button, pressed: true)
    try await setButton(button, pressed: false)
    XCTAssertEqual(window.events, ["space", "space"])
  }
  func testArtworkKeyIsSeparateFromRomMSignIn() throws {
    let key = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    let artwork = "sgdb-\(key)"
    defer {
      _ = try? BroommKeychain.perform(method: "delete", key: key, value: nil)
      _ = try? BroommKeychain.perform(method: "delete", key: artwork, value: nil)
    }
    _ = try BroommKeychain.perform(method: "write", key: key, value: "disposable-romm-token")
    _ = try BroommKeychain.perform(method: "write", key: artwork, value: "disposable-artwork-key")
    XCTAssertEqual(try BroommKeychain.perform(method: "read", key: artwork, value: nil), "disposable-artwork-key")
    _ = try BroommKeychain.perform(method: "delete", key: artwork, value: nil)
    XCTAssertNil(try BroommKeychain.perform(method: "read", key: artwork, value: nil))
    XCTAssertEqual(try BroommKeychain.perform(method: "read", key: key, value: nil), "disposable-romm-token")
    XCTAssertThrowsError(try BroommKeychain.perform(method: "read", key: "sgdb-../../bad", value: nil))
  }

  func testSecureSignInStorageKeepsProfilesSeparateAndSupportsRemoval() throws {
    let key = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    let other = UUID().uuidString.replacingOccurrences(of: "-", with: "").lowercased()
    defer { _ = try? BroommKeychain.perform(method: "delete", key: key, value: nil) }
    XCTAssertNil(try BroommKeychain.perform(method: "read", key: key, value: nil))
    _ = try BroommKeychain.perform(method: "write", key: key, value: "disposable-test-token")
    XCTAssertEqual(try BroommKeychain.perform(method: "read", key: key, value: nil), "disposable-test-token")
    XCTAssertNil(try BroommKeychain.perform(method: "read", key: other, value: nil))
    _ = try BroommKeychain.perform(method: "write", key: key, value: "rotated-test-token")
    XCTAssertEqual(try BroommKeychain.perform(method: "read", key: key, value: nil), "rotated-test-token")
    _ = try BroommKeychain.perform(method: "delete", key: key, value: nil)
    XCTAssertNil(try BroommKeychain.perform(method: "read", key: key, value: nil))
    XCTAssertThrowsError(try BroommKeychain.perform(method: "write", key: "../bad-key", value: "fixture"))
  }

  @MainActor
  func testPairingAndReturnPreserveDecorationsAndUserFrame() throws {
    let window = try XCTUnwrap(NSApp.windows.compactMap { $0 as? MainFlutterWindow }.first)
    let original = window.frame
    defer { window.setFrame(original, display: true); window.present(overlay: false) }
    // Hosted runners can have a smaller screen than a developer's monitor.
    // Exercise a user frame which fits that screen: AppKit otherwise constrains
    // an oversized requested frame when ordering the window front.
    let visible = try XCTUnwrap(window.screen ?? NSScreen.main).visibleFrame
    let chosen = NSRect(x: visible.minX + 16, y: visible.minY + 16,
                        width: min(1100, visible.width - 32), height: min(760, visible.height - 32))
    window.setFrame(chosen, display: true)
    let accepted = window.frame
    XCTAssertEqual(accepted, chosen, "The fixture must fit the visible screen: \(visible)")
    for overlay in [true, true, false, true, false] {
      window.present(overlay: overlay)
      XCTAssertEqual(window.frame, accepted, "overlay=\(overlay), visible screen=\(visible)")
      XCTAssertTrue(window.styleMask.contains([.titled, .closable, .miniaturizable, .resizable]))
      XCTAssertFalse(window.styleMask.contains(.fullSizeContentView))
      XCTAssertEqual(window.level, overlay ? .statusBar : .normal)
      if overlay {
        XCTAssertTrue(window.collectionBehavior.contains([.canJoinAllSpaces, .fullScreenAuxiliary]))
        if #available(macOS 13.0, *) {
          XCTAssertTrue(window.collectionBehavior.contains(.canJoinAllApplications))
        }
      } else {
        XCTAssertEqual(window.collectionBehavior, [.managed])
      }
    }
  }
  @MainActor
  func testRepeatedHideAndForegroundWithFlutterRendering() throws {
    let window = try XCTUnwrap(NSApp.windows.compactMap { $0 as? MainFlutterWindow }.first)
    let frame = window.frame
    XCTAssertEqual(Bundle.main.object(forInfoDictionaryKey: "FLTEnableImpeller") as? Bool, false)
    for _ in 0..<30 {
      window.orderOut(nil)
      RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
      window.present(overlay: true)
      RunLoop.main.run(until: Date(timeIntervalSinceNow: 0.02))
      window.present(overlay: false)
      XCTAssertEqual(window.frame, frame)
      XCTAssertTrue(window.isVisible)
    }
  }
}
