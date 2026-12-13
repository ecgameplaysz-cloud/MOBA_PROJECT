shader_type spatial;

uniform sampler2D grama : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D terra : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D pedra : source_color, repeat_enable, filter_linear_mipmap;

varying vec3 pos;

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = pos.xz;
	vec3 g = texture(grama, p / 7.0).rgb;
	vec3 t = texture(terra, p / 6.0).rgb;
	vec3 s = texture(pedra, p / 5.0).rgb;
	// Borda irregular nos caminhos, usando a própria textura como ruído.
	float borda = (texture(terra, p / 13.0).r - 0.5) * 2.5;
	float lane = min(min(abs(p.x + 12.0), abs(p.x)), abs(p.x - 12.0));
	float caminho = 1.0 - smoothstep(1.7, 2.6, lane + borda);
	caminho *= 1.0 - smoothstep(32.0, 34.0, abs(p.y));
	vec3 cor = mix(g, t, caminho);
	float base = (1.0 - smoothstep(9.5, 10.5, abs(p.x) + borda)) * smoothstep(25.5, 26.5, abs(p.y) + borda);
	vec3 time = p.y > 0.0 ? vec3(0.7, 0.82, 1.15) : vec3(1.15, 0.78, 0.74);
	ALBEDO = mix(cor, s * time, base);
	ROUGHNESS = 0.95;
}
