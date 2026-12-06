import Cocoa
import AVFoundation

final class CameraView: NSView {
    let previewLayer: AVCaptureVideoPreviewLayer
    /// Red X over the video, toggled by click, to mark screencast footage to cut later.
    let cutMark = CAShapeLayer()

    init(session: AVCaptureSession) {
        self.previewLayer = AVCaptureVideoPreviewLayer(session: session)
        super.init(frame: .zero)
        wantsLayer = true
        layer = CALayer()
        layer?.cornerRadius = 12
        layer?.masksToBounds = true
        previewLayer.videoGravity = .resizeAspectFill
        layer?.addSublayer(previewLayer)
        cutMark.strokeColor = NSColor.systemRed.cgColor
        cutMark.lineWidth = 12
        cutMark.lineCap = .round
        cutMark.isHidden = true
        layer?.addSublayer(cutMark)
    }

    required init?(coder: NSCoder) { fatalError() }

    override func layout() {
        super.layout()
        CATransaction.setDisableActions(true)
        previewLayer.frame = bounds
        cutMark.frame = bounds
        let r = bounds.insetBy(dx: cutMark.lineWidth, dy: cutMark.lineWidth)
        let x = CGMutablePath()
        x.move(to: CGPoint(x: r.minX, y: r.minY))
        x.addLine(to: CGPoint(x: r.maxX, y: r.maxY))
        x.move(to: CGPoint(x: r.minX, y: r.maxY))
        x.addLine(to: CGPoint(x: r.maxX, y: r.minY))
        cutMark.path = x
    }

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }

    /// Drags the window, or toggles `cutMark` if the mouse didn't move (click).
    override func mouseDown(with event: NSEvent) {
        guard let window else { return }
        let start = NSEvent.mouseLocation
        let origin = window.frame.origin
        while let e = window.nextEvent(matching: [.leftMouseDragged, .leftMouseUp]), e.type == .leftMouseDragged {
            let p = NSEvent.mouseLocation
            window.setFrameOrigin(NSPoint(x: origin.x + p.x - start.x, y: origin.y + p.y - start.y))
        }
        if window.frame.origin == origin {
            CATransaction.setDisableActions(true)
            cutMark.isHidden.toggle()
        }
    }

    override func rightMouseDown(with event: NSEvent) {
        let menu = NSMenu()
        menu.addItem(withTitle: "Quit", action: #selector(NSApp.terminate(_:)), keyEquivalent: "q")
        NSMenu.popUpContextMenu(menu, with: event, for: self)
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    var window: NSWindow!
    var session: AVCaptureSession!
    var statusItem: NSStatusItem!

    func applicationDidFinishLaunching(_ notification: Notification) {
        setupStatusItem()
        AVCaptureDevice.requestAccess(for: .video) { granted in
            DispatchQueue.main.async {
                if granted { self.setupCamera() } else { NSApp.terminate(nil) }
            }
        }
    }

    func setupStatusItem() {
        statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        statusItem.button?.title = "📷"
        let menu = NSMenu()
        menu.addItem(withTitle: "Quit HapaxCam", action: #selector(NSApp.terminate(_:)), keyEquivalent: "q")
        statusItem.menu = menu
    }

    func setupCamera() {
        session = AVCaptureSession()
        session.sessionPreset = .high

        guard let device = AVCaptureDevice.default(for: .video),
              let input = try? AVCaptureDeviceInput(device: device),
              session.canAddInput(input) else {
            NSApp.terminate(nil)
            return
        }
        session.addInput(input)

        let width: CGFloat = 320
        let height: CGFloat = 240
        let margin: CGFloat = 20
        let screen = NSScreen.main!.visibleFrame
        let rect = NSRect(
            x: screen.maxX - width - margin,
            y: screen.minY + margin,
            width: width,
            height: height
        )

        window = NSWindow(
            contentRect: rect,
            styleMask: [.borderless, .resizable],
            backing: .buffered,
            defer: false
        )
        window.level = .floating
        window.isOpaque = false
        window.backgroundColor = .clear
        window.hasShadow = true
        window.collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]

        window.contentView = CameraView(session: session)
        window.makeKeyAndOrderFront(nil)

        DispatchQueue.global(qos: .userInitiated).async {
            self.session.startRunning()
        }
    }
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
