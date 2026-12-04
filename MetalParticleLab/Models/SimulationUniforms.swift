import simd

struct SimulationUniforms {
	var attractor: SIMD2<Float> = .zero

	var deltaTime: Float = 1.0 / 60.0
	var strength: Float = 0.8
	var damping: Float = 0.5
	var softening: Float = 0.15
	var swirl: Float = 0.3
	var interaction: Float = 0.0
}
