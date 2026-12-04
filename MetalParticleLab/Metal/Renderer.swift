import MetalKit
import QuartzCore

final class Renderer: NSObject, MTKViewDelegate {
	let device: MTLDevice
	let commandQueue: MTLCommandQueue
	let renderPipeline: MTLRenderPipelineState
	let computePipeline: MTLComputePipelineState

	let particleBuffer: MTLBuffer
	let particleCount: Int = 10_000
	var uniforms = SimulationUniforms()
	var lastFrameTime = CACurrentMediaTime()

	override init() {
		guard
			let device = MTLCreateSystemDefaultDevice(),
			let commandQueue = device.makeCommandQueue(),
			let library = device.makeDefaultLibrary()
		else {
			fatalError("Could not create metal device")
		}

		guard let renderPipeline = Self.prepareRenderPipeline(library: library, device: device) else {
			fatalError("Could not create render pipeline")
		}

		guard let computePipeline = Self.prepareComputePipeline(library: library, device: device) else {
			fatalError("Could not create compute pipeline")
		}

		guard let particleBuffer = Self.prepareParticles(count: particleCount, device: device) else {
			fatalError("Could not create particle buffer")
		}

		self.device = device
		self.commandQueue = commandQueue
		self.renderPipeline = renderPipeline
		self.computePipeline = computePipeline
		self.particleBuffer = particleBuffer

		super.init()
	}

	func mtkView(_ view: MTKView, drawableSizeWillChange size: CGSize) {}

	func draw(in view: MTKView) {
		guard
			let drawable = view.currentDrawable,
			let descriptor = view.currentRenderPassDescriptor,
			let commandBuffer = commandQueue.makeCommandBuffer()
		else {
			return
		}

		let currentTime = CACurrentMediaTime()
		let deltaTime = Float(min(currentTime - lastFrameTime, 1.0 / 30.0))
		lastFrameTime = currentTime

		updateParticles(commandBuffer: commandBuffer, deltaTime: deltaTime)

		guard let encoder = commandBuffer.makeRenderCommandEncoder(descriptor: descriptor) else { return }

		encoder.setRenderPipelineState(renderPipeline)
		encoder.setVertexBuffer(particleBuffer, offset: 0, index: 0)
		encoder.drawPrimitives(type: .point, vertexStart: 0, vertexCount: particleCount)
		encoder.endEncoding()

		commandBuffer.present(drawable)
		commandBuffer.commit()
	}
}

// MARK: Helpers
private extension Renderer {
	func updateParticles(
		commandBuffer: MTLCommandBuffer,
		deltaTime: Float
	) {
		guard let encoder = commandBuffer.makeComputeCommandEncoder() else { return }

		uniforms.deltaTime = deltaTime

		encoder.setComputePipelineState(computePipeline)
		encoder.setBuffer(particleBuffer, offset: 0, index: 0)
		encoder.setBytes(&uniforms, length: MemoryLayout<SimulationUniforms>.stride, index: 1)

		let gridSize = MTLSize(width: particleCount, height: 1, depth: 1)
		let threadgroupSize = MTLSize(width: computePipeline.threadExecutionWidth, height: 1, depth: 1)
		encoder.dispatchThreads(gridSize, threadsPerThreadgroup: threadgroupSize)
		encoder.endEncoding()
	}
}

// MARK: - Property factory
private extension Renderer {
	static func prepareRenderPipeline(library: MTLLibrary, device: MTLDevice) -> MTLRenderPipelineState? {
		let descriptor = MTLRenderPipelineDescriptor()
		descriptor.vertexFunction = library.makeFunction(name: "vertexMain")
		descriptor.fragmentFunction = library.makeFunction(name: "fragmentMain")
		descriptor.colorAttachments[0].pixelFormat = .bgra8Unorm

		return try? device.makeRenderPipelineState(descriptor: descriptor)
	}

	static func prepareComputePipeline(library: MTLLibrary, device: MTLDevice) -> MTLComputePipelineState? {
		guard let computeFunction = library.makeFunction(name: "updateParticles") else { return nil }
		return try? device.makeComputePipelineState(function: computeFunction)
	}

	static func prepareParticles(count: Int, device: MTLDevice) -> MTLBuffer? {
		let particles = (0..<count).map { _ in
			Particle(
				position: .init(
					Float.random(in: -1...1),
					Float.random(in: -1...1)
				),
				velocity: .init(
					Float.random(in: -0.3...0.3),
					Float.random(in: -0.3...0.3)
				)
			)
		}

		return device.makeBuffer(
			bytes: particles,
			length: MemoryLayout<Particle>.stride * count,
			options: .storageModeShared
		)
	}
}
