#include <metal_stdlib>
using namespace metal;

struct SimulationUniforms {
	float2 attractor;

	float deltaTime;
	float strength;
	float damping;
	float softening;
	float swirl;
	float interaction;
};

struct Particle {
	float2 position;
	float2 velocity;
};

struct VertexOut {
	float4 position [[position]];
	float pointSize [[point_size]];
	float speed;
};

vertex VertexOut vertexMain(
	const device Particle* particles [[buffer(0)]],
	uint id [[vertex_id]]
) {
	Particle p = particles[id];
	VertexOut out;

	out.position = float4(p.position, 0.0, 1.0);
	out.pointSize = 3.0;
	out.speed = length(p.velocity);

	return out;
}

kernel void updateParticles(
	device Particle* particles [[buffer(0)]],
	constant SimulationUniforms& uniforms [[buffer(1)]],
	uint id [[thread_position_in_grid]]
) {
	Particle p = particles[id];

	float dt = uniforms.deltaTime;

	float2 direction = uniforms.attractor - p.position;

	float distanceSquared = dot(direction, direction);

	float softenedDistance = distanceSquared + uniforms.softening * uniforms.softening;
	float inverseDistance = rsqrt(softenedDistance);

	float2 acceleration = direction * uniforms.strength
	* inverseDistance
	* inverseDistance
	* inverseDistance
	* uniforms.interaction;

	float2 tangent = float2(-direction.y, direction.x);
	float2 swirlForce = tangent * inverseDistance
	* uniforms.swirl
	* abs(uniforms.interaction);

	acceleration += swirlForce;

	p.velocity += acceleration * dt;
	p.velocity *= exp(-uniforms.damping * dt);
	p.position += p.velocity * dt;

	if (p.position.x > 1.0)
		p.position.x = -1.0;

	if (p.position.x < -1.0)
		p.position.x = 1.0;

	if (p.position.y > 1.0)
		p.position.y = -1.0;

	if (p.position.y < -1.0)
		p.position.y = 1.0;

	particles[id] = p;
}

fragment float4 fragmentMain(VertexOut in [[stage_in]]) {
	float t = clamp(in.speed / 2.0, 0.0, 1.0);

	float3 cold = float3(0.1, 0.3, 0.9);
	float3 hot = float3(1.0, 0.35, 0.05);
	float3 color = mix(cold, hot, t);

	return float4(color, 1.0);
}
