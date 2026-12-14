shader_type spatial;

uniform sampler2D grama : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D terra : source_color, repeat_enable, filter_linear_mipmap;
uniform sampler2D pedra : source_color, repeat_enable, filter_linear_mipmap;

varying vec3 pos;

float distancia_segmento(vec2 p, vec2 a, vec2 b) {
	vec2 ab = b - a;
	float t = clamp(dot(p - a, ab) / dot(ab, ab), 0.0, 1.0);
	return length(p - (a + ab * t));
}

void vertex() {
	pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = pos.xz;
	vec3 g = texture(grama, p / 12.0).rgb;
	vec3 t = texture(terra, p / 10.0).rgb;
	vec3 s = texture(pedra, p / 8.0).rgb;
	float topo = min(
		min(distancia_segmento(p, vec2(-10.0, 99.0), vec2(-54.0, 76.0)), distancia_segmento(p, vec2(-54.0, 76.0), vec2(-72.0, 38.0))),
		min(distancia_segmento(p, vec2(-72.0, 38.0), vec2(-72.0, -38.0)), min(distancia_segmento(p, vec2(-72.0, -38.0), vec2(-54.0, -76.0)), distancia_segmento(p, vec2(-54.0, -76.0), vec2(10.0, -99.0))))
	);
	float meio = min(
		min(distancia_segmento(p, vec2(-8.0, 99.0), vec2(-24.0, 66.0)), distancia_segmento(p, vec2(-24.0, 66.0), vec2(-8.0, 32.0))),
		min(distancia_segmento(p, vec2(-8.0, 32.0), vec2(28.0, 0.0)), min(distancia_segmento(p, vec2(28.0, 0.0), vec2(12.0, -34.0)), min(distancia_segmento(p, vec2(12.0, -34.0), vec2(-20.0, -68.0)), distancia_segmento(p, vec2(-20.0, -68.0), vec2(8.0, -99.0)))))
	);
	float baixo = min(
		min(distancia_segmento(p, vec2(10.0, 99.0), vec2(54.0, 76.0)), distancia_segmento(p, vec2(54.0, 76.0), vec2(72.0, 38.0))),
		min(distancia_segmento(p, vec2(72.0, 38.0), vec2(72.0, -38.0)), min(distancia_segmento(p, vec2(72.0, -38.0), vec2(54.0, -76.0)), distancia_segmento(p, vec2(54.0, -76.0), vec2(-10.0, -99.0))))
	);
	float conexao_norte = min(
		distancia_segmento(p, vec2(-72.0, 55.0), vec2(-48.0, 58.0)),
		min(distancia_segmento(p, vec2(-48.0, 58.0), vec2(-32.0, 53.0)), distancia_segmento(p, vec2(-32.0, 53.0), vec2(-14.0, 44.0)))
	);
	float conexao_sul = min(
		distancia_segmento(p, vec2(-3.0, -50.0), vec2(20.0, -54.0)),
		min(distancia_segmento(p, vec2(20.0, -54.0), vec2(45.0, -51.0)), distancia_segmento(p, vec2(45.0, -51.0), vec2(72.0, -55.0)))
	);
	float ruido = (texture(terra, p / 19.0).r - 0.5) * 2.0;
	float principais = min(min(topo, meio), baixo);
	float caminho_principal = 1.0 - smoothstep(6.5, 9.0, principais + ruido);
	float caminho_secundario = 1.0 - smoothstep(3.2, 5.2, min(conexao_norte, conexao_sul) + ruido * 0.6);
	float caminho = max(caminho_principal, caminho_secundario * 0.8);
	vec3 cor = mix(g, t, caminho);
	float base = smoothstep(86.0, 94.0, abs(p.y)) * (1.0 - smoothstep(16.0, 21.0, abs(p.x)));
	vec3 time = p.y > 0.0 ? vec3(0.72, 0.88, 1.12) : vec3(1.12, 0.76, 0.72);
	cor = mix(cor, s * time, base);
	float var = texture(grama, p / 43.0).r;
	ALBEDO = cor * mix(0.92, 1.08, var);
	ROUGHNESS = 0.95;
}
