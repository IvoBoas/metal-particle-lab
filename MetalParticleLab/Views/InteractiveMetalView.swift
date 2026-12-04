import MetalKit
import AppKit

final class InteractiveMetalView: MTKView {
	weak var renderer: Renderer?

	override func mouseDragged(with event: NSEvent) {
		updateMouse(event)
	}

	override func mouseDown(with event: NSEvent) {
		updateMouse(event)
		renderer?.uniforms.interaction = 1
	}

	override func mouseUp(with event: NSEvent) {
		renderer?.uniforms.interaction = 0
	}

	override func rightMouseDragged(with event: NSEvent) {
		updateMouse(event)
	}

	override func rightMouseDown(with event: NSEvent) {
		updateMouse(event)
		renderer?.uniforms.interaction = -1
	}

	override func rightMouseUp(with event: NSEvent) {
		renderer?.uniforms.interaction = 0
	}
}

// MARK: Helpers
private extension InteractiveMetalView {
	func updateMouse(_ event: NSEvent) {
		guard bounds.width > 0, bounds.height > 0 else { return }

		let location = convert(event.locationInWindow, from: nil)
		let x = Float(location.x / bounds.width) * 2 - 1
		let y = Float(location.y / bounds.height) * 2 - 1

		renderer?.uniforms.attractor = SIMD2<Float>(x, y)
	}
}
