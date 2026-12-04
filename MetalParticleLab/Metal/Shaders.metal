#include <metal_stdlib>
using namespace metal;

struct Particle {
	float2 position;
	float2 velocity;
};

struct VertexOut {
	float4 position [[position]];
	float pointSize [[point_size]];
};

vertex VertexOut vertexMain(
	const device Particle* particles [[buffer(0)]],
	uint id [[vertex_id]]
) {
	Particle particle = particles[id];

	VertexOut out;
	out.position = float4(particle.position, 0.0, 1.0);
	out.pointSize = 3.0;

	return out;
}


kernel void updateParticles(
	device Particle* particles [[buffer(0)]],
	constant float& deltaTime [[buffer(1)]],
	uint id [[thread_position_in_grid]]
) {
	Particle particle = particles[id];

	particle.position += particle.velocity * deltaTime;

	// Horizontal collision
	if (particle.position.x > 1.0) {
		particle.position.x = 1.0;
		particle.velocity.x *= -1.0;
	} else if (particle.position.x < -1.0) {
		particle.position.x = -1.0;
		particle.velocity.x *= -1.0;
	}

	// Vertical collision
	if (particle.position.y > 1.0) {
		particle.position.y = 1.0;
		particle.velocity.y *= -1.0;
	} else if (particle.position.y < -1.0) {
		particle.position.y = -1.0;
		particle.velocity.y *= -1.0;
	}

	particles[id] = particle;
}

fragment float4 fragmentMain() {
	return float4(0.2, 0.7, 1.0, 1.0);
}
