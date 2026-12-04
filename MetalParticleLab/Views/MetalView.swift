import SwiftUI
import MetalKit

struct MetalView: NSViewRepresentable {
	func makeCoordinator() -> Renderer {
		Renderer()
	}

	func makeNSView(context: Context) -> MTKView {
		let view = InteractiveMetalView()

		view.renderer = context.coordinator
		view.device = context.coordinator.device
		view.delegate = context.coordinator
		view.preferredFramesPerSecond = 60
		view.colorPixelFormat = .bgra8Unorm

		view.clearColor = MTLClearColor(
			red: 0.02,
			green: 0.02,
			blue: 0.04,
			alpha: 1.0
		)

		return view
	}

	func updateNSView(_ nsView: MTKView, context: Context) {}
}
