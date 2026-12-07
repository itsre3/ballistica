import GLKit
import UIKit

final class EngineGLViewController: GLKViewController, GLKViewDelegate {
    private(set) var engineStarted = false
    private var lastDrawableSize = CGSize.zero
    private var activeTouches = Set<UITouch>()

    override func viewDidLoad() {
        super.viewDidLoad()

        guard let context = EAGLContext(api: .openGLES3) else {
            fatalError("OpenGL ES 3 is unavailable")
        }

        let glView = GLKView(frame: view.bounds, context: context)
        glView.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        glView.drawableColorFormat = .RGBA8888
        glView.drawableDepthFormat = .format24
        glView.drawableStencilFormat = .format8
        glView.isMultipleTouchEnabled = true
        glView.delegate = self
        view = glView

        preferredFramesPerSecond = 60
        isPaused = false
        UIApplication.shared.isIdleTimerDisabled = true
    }

    func setRenderingPaused(_ paused: Bool) {
        isPaused = paused
    }

    func glkView(_ view: GLKView, drawIn rect: CGRect) {
        guard let glView = view as? GLKView else {
            return
        }

        if !engineStarted {
            let result = BallisticaIOSStartEngine()
            guard result == 0 else {
                NSLog("Ballistica engine startup failed with code %d", result)
                return
            }
            engineStarted = true
        }

        let drawableSize = CGSize(
            width: glView.drawableWidth,
            height: glView.drawableHeight
        )
        if drawableSize != lastDrawableSize {
            lastDrawableSize = drawableSize
            BallisticaIOSSetScreenResolution(
                Int32(drawableSize.width),
                Int32(drawableSize.height)
            )
        }
        _ = BallisticaIOSTryRender()
    }

    override func touchesBegan(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches {
            let firstTouch = activeTouches.isEmpty
            activeTouches.insert(touch)
            sendTouch(touch, type: 0, overall: firstTouch)
        }
    }

    override func touchesMoved(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches where activeTouches.contains(touch) {
            sendTouch(touch, type: 2, overall: false)
        }
    }

    override func touchesEnded(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches where activeTouches.contains(touch) {
            let lastTouch = activeTouches.count == 1
            sendTouch(touch, type: 1, overall: lastTouch)
            activeTouches.remove(touch)
        }
    }

    override func touchesCancelled(_ touches: Set<UITouch>, with event: UIEvent?) {
        for touch in touches where activeTouches.contains(touch) {
            let lastTouch = activeTouches.count == 1
            sendTouch(touch, type: 3, overall: lastTouch)
            activeTouches.remove(touch)
        }
    }

    private func sendTouch(_ touch: UITouch, type: Int32, overall: Bool) {
        guard let glView = view as? GLKView,
              glView.bounds.width > 0,
              glView.bounds.height > 0 else {
            return
        }
        let point = touch.location(in: glView)
        let x = Float(point.x / glView.bounds.width)
        let y = Float(1.0 - point.y / glView.bounds.height)
        let touchPointer = UInt(
            bitPattern: Unmanaged.passUnretained(touch).toOpaque()
        )
        BallisticaIOSPushTouchEvent(
            type,
            UInt(touchPointer),
            overall ? 1 : 0,
            x,
            y
        )
    }
}
