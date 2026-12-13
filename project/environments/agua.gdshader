shader_type spatial;

varying vec3 pos;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	float onda = sin(pos.x * 0.9 + sin(pos.z * 1.7 + TIME) + TIME * 1.2) * 0.6 + sin(pos.x * 2.7 - pos.z * 3.9 + TIME * 2.0) * 0.25;
	float margem = smoothstep(1.4, 2.2, abs(pos.z) + onda * 0.15);
	vec3 funda = vec3(0.04, 0.22, 0.38);
	vec3 rasa = vec3(0.14, 0.48, 0.58);
	vec3 cor = mix(funda, rasa, clamp(0.45 + onda * 0.25, 0.0, 1.0));
	ALBEDO = mix(cor, vec3(0.75, 0.9, 0.9), margem * 0.6);
	ROUGHNESS = 0.15;
	ALPHA = 1.0 - smoothstep(1.95, 2.2, abs(pos.z));
}
