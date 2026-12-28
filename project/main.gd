extends Node3D

const Braco = preload("res://braco.gd")
const AZUL = 0
const VERMELHO = 1
const TAM = 44
const ARMAS = [
	{"nome": "M4A1", "modelo": "res://assets/armas/rifle_m4.glb", "som": "res://assets/som/m4_1.wav", "cad": 0.09, "dano": 30, "mun": 30, "recuo": 0.008, "mira_y": -0.152},
	{"nome": "AKM", "modelo": "res://assets/armas/rifle_ak.glb", "som": "res://assets/som/ak47_1.wav", "cad": 0.12, "dano": 40, "mun": 30, "recuo": 0.013, "mira_y": -0.118},
]
const SKINS = [
	["Original", Color.WHITE, -1.0],
	["Deserto", Color(1.55, 1.25, 0.85), 0.2],
	["Selva", Color(0.75, 1.05, 0.6), 0.2],
	["Ouro", Color(2.2, 1.6, 0.45), 1.0],
]
const VIZ = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1), Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

var ruido = FastNoiseLite.new()
var jogador: CharacterBody3D
var camera: Camera3D
var porta_arma: Node3D
var modelo_arma: Node3D
var bracos: Node3D
var clarao: Node3D
var soldados = []
var pontos = []
var blocos = []
var campos = []
var tickets = [200.0, 200.0]
var vida = 100.0
var municao = 30
var recarga = 0.0
var espera = 0.0
var morto = 0.0
var passo_t = 0.0
var balanco = 0.0
var recuo_z = 0.0
var mirando = false
var rodando = false
var arma_atual = 0
var skin_atual = 0
var anim_correr: Animation
var anim_parado: Animation

var dedo_mover = -1
var dedo_olhar = -1
var dedo_tiro = -1
var origem = Vector2.ZERO
var eixo = Vector2.ZERO
var tela: Control
var menu: Control
var titulo: Label
var escolha_arma: Button
var escolha_skin: Button
var sons = []
var som_i = 0
var aviso = ""
var aviso_t = 0.0
var acerto_t = 0.0
var dano_t = 0.0

# ---------------- mundo ----------------
func _ready():
	ruido.seed = 11
	ruido.frequency = 0.035
	seed(7)
	criar_ambiente()
	criar_chao()
	criar_cenario()
	criar_pontos()
	criar_navegacao()
	criar_vegetacao()
	randomize()
	anim_correr = animacao("res://assets/soldado/correr.fbx")
	anim_parado = animacao("res://assets/soldado/parado.fbx")
	for i in 8:
		var s = AudioStreamPlayer.new()
		add_child(s)
		sons.append(s)
	criar_jogador()
	for i in 5:
		criar_soldado(AZUL)
	for i in 6:
		criar_soldado(VERMELHO)
	criar_interface()

func altura(x: float, z: float) -> float:
	var h = ruido.get_noise_2d(x, z) * 2.6
	for px in [-26.0, 0.0, 26.0]:
		var k = clamp((Vector2(x - px, z).length() - 7.0) / 7.0, 0.0, 1.0)
		h *= k
	return h

func criar_ambiente():
	var sol = DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-34, 42, 0)
	sol.light_color = Color(1.0, 0.91, 0.78)
	sol.light_energy = 1.25
	sol.shadow_enabled = true
	sol.directional_shadow_max_distance = 55.0
	add_child(sol)
	var env = Environment.new()
	var ceu = Sky.new()
	var pano = PanoramaSkyMaterial.new()
	pano.panorama = load("res://assets/ceu/ceu.hdr")
	ceu.sky_material = pano
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.background_energy_multiplier = 0.9
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_ACES
	env.tonemap_exposure = 0.95
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.66, 0.68)
	env.fog_density = 0.006
	env.fog_sky_affect = 0.15
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.9
	var w = WorldEnvironment.new()
	w.environment = env
	add_child(w)

func mat_tex(nome: String, escala: float, triplanar := true, metal := 0.0) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/tex/%s.jpg" % nome)
	m.roughness = 0.9 if metal == 0.0 else 0.5
	m.metallic = metal
	if triplanar:
		m.uv1_triplanar = true
		m.uv1_world_triplanar = true
	m.uv1_scale = Vector3.ONE * escala
	if ResourceLoader.exists("res://assets/tex/%s_n.jpg" % nome):
		m.normal_enabled = true
		m.normal_texture = load("res://assets/tex/%s_n.jpg" % nome)
	return m

func criar_chao():
	var st = SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 91:
		for i in 91:
			var x = i - 45.0
			var z = j - 45.0
			var terra = clamp(ruido.get_noise_2d(x * 2.3 + 300, z * 2.3) * 3.0, 0.0, 1.0)
			for px in [-26.0, 0.0, 26.0]:
				terra = max(terra, clamp(1.0 - (Vector2(x - px, z).length() - 6.0) / 3.0, 0.0, 1.0))
			st.set_color(Color(terra, 0, 0))
			st.set_uv(Vector2(x, z) / 4.0)
			st.add_vertex(Vector3(x, altura(x, z), z))
	for j in 90:
		for i in 90:
			var a = j * 91 + i
			for k in [a, a + 1, a + 91, a + 1, a + 92, a + 91]:
				st.add_index(k)
	st.generate_normals()
	st.generate_tangents()
	var malha = st.commit()
	var sh = Shader.new()
	sh.code = """shader_type spatial;
uniform sampler2D grama : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D terra : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D grama_n : hint_normal;
uniform sampler2D terra_n : hint_normal;
void fragment(){
	float t = COLOR.r;
	vec3 g = texture(grama, UV).rgb * mix(0.85, 1.15, texture(grama, UV * 0.11).g * 2.0);
	ALBEDO = mix(g, texture(terra, UV).rgb, t);
	NORMAL_MAP = mix(texture(grama_n, UV).rgb, texture(terra_n, UV).rgb, t);
	ROUGHNESS = 0.95;
}"""
	var m = ShaderMaterial.new()
	m.shader = sh
	for n in ["grama", "terra", "grama_n", "terra_n"]:
		m.set_shader_parameter(n, load("res://assets/tex/%s.jpg" % n))
	var mi = MeshInstance3D.new()
	mi.mesh = malha
	mi.material_override = m
	add_child(mi)
	var corpo = StaticBody3D.new()
	var col = CollisionShape3D.new()
	col.shape = malha.create_trimesh_shape()
	corpo.add_child(col)
	add_child(corpo)

func peca(malha: Mesh, mat: Material, pos: Vector3, pai: Node = null) -> MeshInstance3D:
	var mi = MeshInstance3D.new()
	mi.mesh = malha
	mi.material_override = mat
	mi.position = pos
	(pai if pai else self).add_child(mi)
	return mi

func bloco(x: float, z: float, tam: Vector3, mat: Material, solido := true) -> MeshInstance3D:
	var y = altura(x, z)
	var caixa = BoxMesh.new()
	caixa.size = tam + Vector3(0, 0.8, 0)
	var mi = peca(caixa, mat, Vector3(x, y + tam.y / 2.0 - 0.4, z))
	if solido:
		var corpo = StaticBody3D.new()
		var col = CollisionShape3D.new()
		var forma = BoxShape3D.new()
		forma.size = caixa.size
		col.shape = forma
		corpo.add_child(col)
		mi.add_child(corpo)
		blocos.append(Rect2(x - tam.x / 2, z - tam.z / 2, tam.x, tam.z))
	return mi

func criar_cenario():
	var muro = mat_tex("concreto", 0.3)
	var reboco = mat_tex("reboco", 0.35)
	var madeira = mat_tex("madeira", 0.6)
	var saco = mat_tex("saco", 1.2)
	var metais = []
	for cor in [Color(0.9, 0.45, 0.35), Color(0.4, 0.6, 0.75), Color(0.6, 0.65, 0.4)]:
		var m = mat_tex("metal", 0.5, true, 0.4)
		m.albedo_color = cor
		metais.append(m)
	for s in [-1, 1]:
		bloco(45 * s, 0, Vector3(1, 4, 90), muro)
		bloco(0, 45 * s, Vector3(90, 4, 1), muro)
	# casas em ruínas
	for c in [Vector2(-13, 17), Vector2(13, -17), Vector2(-14, -19), Vector2(14, 19)]:
		bloco(c.x, c.y - 3, Vector3(7, 3.2, 0.4), reboco)
		bloco(c.x - 3.5, c.y, Vector3(0.4, 2.6, 5.6), reboco)
		bloco(c.x + 3.5, c.y - 1.5, Vector3(0.4, 1.8, 3), reboco)
		bloco(c.x - 2.2, c.y + 2.8, Vector3(2.6, 1.0, 0.4), reboco)
		for k in 14:
			var e = bloco(c.x + randf_range(-4, 4), c.y + randf_range(-4, 4), Vector3(randf_range(0.2, 0.6), 0.2, randf_range(0.2, 0.5)), muro, false)
			e.rotation = Vector3(randf(), randf() * 3, randf())
	# contêineres
	var i = 0
	for c in [Vector2(-34, 9), Vector2(34, -9), Vector2(-13, -2), Vector2(13, 3), Vector2(-4, 27), Vector2(5, -27), Vector2(-35, -20), Vector2(35, 21)]:
		var deitado = i % 2 == 0
		bloco(c.x, c.y, Vector3(6, 2.6, 2.4) if deitado else Vector3(2.4, 2.6, 6), metais[i % 3])
		i += 1
	# caixas
	for k in 26:
		var p = Vector2(randf_range(-38, 38), randf_range(-30, 30))
		if min(abs(p.x), abs(abs(p.x) - 26.0)) < 6 and abs(p.y) < 6:
			continue
		bloco(p.x, p.y, Vector3(1.2, 1.2, 1.2), madeira)
	# sacos de areia em volta dos pontos
	var capsula = CapsuleMesh.new()
	capsula.radius = 0.22
	capsula.height = 0.9
	for px in [-26.0, 0.0, 26.0]:
		for lado in [-6.5, 6.5]:
			for fila in 3:
				for k in 6 - fila:
					var x = px - 2.0 + k * 0.8 + fila * 0.4
					var m = peca(capsula, saco, Vector3(x, altura(x, lado) + 0.18 + fila * 0.3, lado))
					m.rotation.z = PI / 2
					m.scale = Vector3(1, 1, 1.3)
			bloco(px, lado, Vector3(4.8, 0.9, 0.6), saco, true).visible = false

func criar_pontos():
	var nomes = ["A", "B", "C"]
	for i in 3:
		var pos = Vector3((i - 1) * 26.0, 0, 0)
		var aro = TorusMesh.new()
		aro.inner_radius = 4.85
		aro.outer_radius = 5.0
		var m = StandardMaterial3D.new()
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		var disco = peca(aro, m, pos + Vector3(0, 0.05, 0))
		disco.scale.y = 0.2
		var poste = CylinderMesh.new()
		poste.top_radius = 0.05
		poste.bottom_radius = 0.07
		poste.height = 6.0
		peca(poste, mat_tex("metal", 1.0, true, 0.6), pos + Vector3(0, 3, 0))
		var pano = BoxMesh.new()
		pano.size = Vector3(1.6, 0.9, 0.03)
		var mp = StandardMaterial3D.new()
		peca(pano, mp, pos + Vector3(0.85, 5.4, 0))
		var letra = Label3D.new()
		letra.text = nomes[i]
		letra.font_size = 160
		letra.outline_size = 30
		letra.pixel_size = 0.008
		letra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		letra.position = pos + Vector3(0, 7, 0)
		add_child(letra)
		pontos.append({"nome": nomes[i], "pos": pos, "mat": m, "pano": mp, "valor": 0.0, "dono": -1})

func cartoes(tex: String, tam: float, lista: Array, sombra := true):
	var q = QuadMesh.new()
	q.size = Vector2(tam, tam)
	var m = StandardMaterial3D.new()
	m.albedo_texture = load(tex)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	m.alpha_scissor_threshold = 0.45
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.roughness = 1.0
	m.backlight_enabled = true
	m.backlight = Color(0.25, 0.3, 0.12)
	q.material = m
	instancias(q, lista, sombra)

func instancias(malha: Mesh, lista: Array, sombra := true):
	var mm = MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = malha
	mm.instance_count = lista.size()
	for i in lista.size():
		mm.set_instance_transform(i, lista[i])
	var n = MultiMeshInstance3D.new()
	n.multimesh = mm
	if not sombra:
		n.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)

func criar_vegetacao():
	var capim = []
	for i in 1500:
		var c = Vector2(randf_range(-43, 43), randf_range(-43, 43))
		if not livre_ponto(c):
			continue
		var k = randf_range(0.6, 1.3)
		for a in 2:
			var b = Basis(Vector3.UP, a * PI / 2 + i).scaled(Vector3.ONE * k)
			capim.append(Transform3D(b, Vector3(c.x, altura(c.x, c.y) + 0.28 * k, c.y)))
	cartoes("res://assets/tex/capim.png", 0.65, capim, false)
	var troncos = []
	var folhas = []
	for i in 90:
		var a = i / 90.0 * TAU + randf() * 0.05
		var d = randf_range(48, 66)
		var p = Vector3(cos(a) * d, 0, sin(a) * d)
		if i % 6 == 0:
			p = Vector3(randf_range(36, 42) * (1 if i % 12 == 0 else -1), 0, randf_range(-38, 38))
		var h = randf_range(7, 11)
		p.y = altura(p.x, p.z) if abs(p.x) < 45 and abs(p.z) < 45 else 0.0
		troncos.append(Transform3D(Basis().scaled(Vector3(1, h * 0.75, 1)), p + Vector3(0, h * 0.37, 0)))
		for k in 38:
			var v = Vector3(randf_range(-1, 1), randf_range(-1, 1), randf_range(-1, 1)).limit_length(1.0)
			var b = Basis.from_euler(Vector3(randf_range(-0.8, 0.8), randf() * TAU, randf_range(-0.8, 0.8)))
			folhas.append(Transform3D(b, p + Vector3(v.x * 3.0, h * 0.82 + v.y * 2.3, v.z * 3.0)))
	var tronco = CylinderMesh.new()
	tronco.top_radius = 0.16
	tronco.bottom_radius = 0.38
	tronco.height = 1.0
	tronco.radial_segments = 9
	tronco.material = mat_tex("casca", 0.8)
	instancias(tronco, troncos)
	cartoes("res://assets/tex/folhas.png", 2.2, folhas)

func livre_ponto(p: Vector2, folga := 0.3) -> bool:
	for r in blocos:
		if r.grow(folga).has_point(p):
			return false
	return true

# campo de distâncias até cada ponto, para os soldados contornarem obstáculos
func cel(i: int) -> float:
	return -43.0 + i * 2.0

func idx(v: float) -> int:
	return clampi(roundi((v + 43.0) / 2.0), 0, TAM - 1)

func criar_navegacao():
	var livre = []
	for j in TAM:
		for i in TAM:
			livre.append(livre_ponto(Vector2(cel(i), cel(j)), 0.55))
	for p in pontos:
		var d = []
		d.resize(TAM * TAM)
		d.fill(100000)
		var fila = [Vector2i(idx(p.pos.x), idx(p.pos.z + 3))]
		d[fila[0].y * TAM + fila[0].x] = 0
		var h = 0
		while h < fila.size():
			var c = fila[h]
			h += 1
			for v in VIZ:
				var n = c + v
				if n.x < 0 or n.y < 0 or n.x >= TAM or n.y >= TAM or not livre[n.y * TAM + n.x]:
					continue
				if d[n.y * TAM + n.x] > 99999:
					d[n.y * TAM + n.x] = d[c.y * TAM + c.x] + 1
					fila.append(n)
		campos.append(d)

func rumo(s) -> Vector3:
	var d = campos[s.alvo]
	var p = s.corpo.position
	var c = Vector2i(idx(p.x), idx(p.z))
	var melhor = d[c.y * TAM + c.x]
	var destino = pontos[s.alvo].pos
	for v in VIZ:
		var n = c + v
		if n.x < 0 or n.y < 0 or n.x >= TAM or n.y >= TAM:
			continue
		if d[n.y * TAM + n.x] < melhor:
			melhor = d[n.y * TAM + n.x]
			destino = Vector3(cel(n.x), 0, cel(n.y))
	var r = destino - p
	r.y = 0
	return r.normalized()

# ---------------- personagens ----------------
func animacao(caminho: String) -> Animation:
	var cena = load(caminho).instantiate()
	var ap: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	var a: Animation = ap.get_animation(ap.get_animation_list()[0]).duplicate(true)
	cena.free()
	a.loop_mode = Animation.LOOP_LINEAR
	for t in a.get_track_count():
		if str(a.track_get_path(t)).ends_with(":Bip01") and a.track_get_type(t) == Animation.TYPE_POSITION_3D:
			var ini: Vector3 = a.track_get_key_value(t, 0)
			for k in a.track_get_key_count(t):
				var v: Vector3 = a.track_get_key_value(t, k)
				a.track_set_key_value(t, k, Vector3(ini.x, v.y, ini.z))
	return a

func corpo_capsula(c: CharacterBody3D):
	var col = CollisionShape3D.new()
	var forma = CapsuleShape3D.new()
	forma.radius = 0.4
	forma.height = 1.8
	col.shape = forma
	col.position.y = 0.9
	c.add_child(col)
	c.floor_snap_length = 0.4

func nascimento(time: int) -> Vector3:
	var x = randf_range(-20, 20)
	var z = (1.0 if time == AZUL else -1.0) * randf_range(36, 42)
	return Vector3(x, altura(x, z) + 0.2, z)

func mat_soldado(tex: String, normal: String, tinta: Color) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_texture = load("res://assets/soldado/%s.jpg" % tex)
	m.albedo_color = tinta
	m.roughness = 0.85
	if normal != "":
		m.normal_enabled = true
		m.normal_texture = load("res://assets/soldado/%s.jpg" % normal)
	return m

func criar_soldado(time: int):
	var c = CharacterBody3D.new()
	corpo_capsula(c)
	var modelo = load("res://assets/soldado/soldado.fbx").instantiate()
	modelo.rotation.y = PI
	c.add_child(modelo)
	var tinta = Color(0.72, 0.82, 1.0) if time == AZUL else Color(1.15, 0.88, 0.66)
	var mats = [
		mat_soldado("corpo", "corpo_n", tinta), mat_soldado("cabeca", "", Color.WHITE),
		mat_soldado("capacete", "capacete_n", tinta), mat_soldado("equip", "equip_n", tinta),
		mat_soldado("faca", "", Color.WHITE)]
	var malha: MeshInstance3D = modelo.find_children("*", "MeshInstance3D", true, false)[0]
	for i in malha.mesh.get_surface_count():
		malha.set_surface_override_material(i, mats[min(i, 4)])
	var sk: Skeleton3D = modelo.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	var lib = AnimationLibrary.new()
	lib.add_animation("correr", anim_correr)
	lib.add_animation("parado", anim_parado)
	ap.add_animation_library("m", lib)
	ap.callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL
	ap.play("m/correr")
	var fuzil = load(ARMAS[1 if time == VERMELHO else 0].modelo).instantiate()
	fuzil.position = Vector3(0.11, 1.3, -0.2)
	c.add_child(fuzil)
	if time == AZUL:
		var marca = Label3D.new()
		marca.text = "▼"
		marca.font_size = 48
		marca.modulate = Color(0.35, 0.75, 1.0)
		marca.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		marca.no_depth_test = true
		marca.fixed_size = true
		marca.pixel_size = 0.0009
		marca.position.y = 2.15
		c.add_child(marca)
	c.position = nascimento(time)
	add_child(c)
	var bracos_ids = []
	for l in ["R", "L"]:
		bracos_ids.append([sk.find_bone("Bip01 %s UpperArm" % l), sk.find_bone("Bip01 %s Forearm" % l), sk.find_bone("Bip01 %s Hand" % l)])
	soldados.append({"corpo": c, "time": time, "vida": 100.0, "morto": 0.0, "tiro": randf(), "alvo": randi() % 3,
		"desvio": 0.0, "lado": 1.0, "mirando": 0.0, "sk": sk, "ap": ap, "fuzil": fuzil, "braco": bracos_ids, "anim": "m/correr"})

func pose_soldado(s, delta: float, andando: bool):
	var nome = "m/correr" if andando else "m/parado"
	if s.anim != nome:
		s.anim = nome
		s.ap.play(nome, 0.2)
	s.ap.advance(delta)
	var c: Node3D = s.corpo
	if camera.global_position.distance_to(c.position) > 45.0:
		return
	var f: Node3D = s.fuzil
	var b = c.global_transform.basis
	Braco.alcancar(s.sk, s.braco[0], f.global_transform * Vector3(0.03, -0.06, 0.08), b * Vector3(0.6, -1, 0.3))
	Braco.alcancar(s.sk, s.braco[1], f.global_transform * Vector3(-0.04, -0.05, -0.2), b * Vector3(-0.8, -1, 0))

func criar_jogador():
	jogador = CharacterBody3D.new()
	corpo_capsula(jogador)
	camera = Camera3D.new()
	camera.position.y = 1.65
	camera.fov = 72
	camera.near = 0.03
	jogador.add_child(camera)
	jogador.position = nascimento(AZUL)
	add_child(jogador)
	bracos = load("res://assets/armas/arms_military.glb").instantiate()
	bracos.rotation.y = PI
	bracos.position = Vector3(0.0, -0.3, 0.04)
	camera.add_child(bracos)
	porta_arma = Node3D.new()
	camera.add_child(porta_arma)
	clarao = Node3D.new()
	porta_arma.add_child(clarao)
	clarao.position = Vector3(0, 0.07, -0.56)
	var grad = Gradient.new()
	grad.set_color(0, Color(1, 0.95, 0.7, 1))
	grad.add_point(0.35, Color(1, 0.6, 0.15, 0.8))
	grad.set_color(2, Color(1, 0.4, 0, 0))
	var gt = GradientTexture2D.new()
	gt.gradient = grad
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1, 0.5)
	var spr = Sprite3D.new()
	spr.texture = gt
	spr.pixel_size = 0.0032
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	clarao.add_child(spr)
	var luz = OmniLight3D.new()
	luz.light_color = Color(1, 0.65, 0.25)
	luz.omni_range = 7.0
	luz.light_energy = 2.5
	clarao.add_child(luz)
	clarao.visible = false
	equipar()

func equipar():
	if modelo_arma:
		modelo_arma.queue_free()
	modelo_arma = load(ARMAS[arma_atual].modelo).instantiate()
	porta_arma.add_child(modelo_arma)
	var skin = SKINS[skin_atual]
	for mi in modelo_arma.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var m: StandardMaterial3D = mi.mesh.surface_get_material(i).duplicate()
			m.albedo_color = m.albedo_color * skin[1]
			if skin[2] == 1.0:
				m.metallic = 1.0
				m.metallic_texture = null
				m.roughness = 0.35
				m.roughness_texture = null
			mi.set_surface_override_material(i, m)
	municao = ARMAS[arma_atual].mun
	recarga = 0.0

func pose_bracos():
	var sk: Skeleton3D = bracos.find_children("*", "Skeleton3D", true, false)[0]
	sk.reset_bone_poses()
	var w = porta_arma.global_transform
	var cb = camera.global_transform.basis
	for l in ["R", "L"]:
		var ids = [sk.find_bone("UpperArm." + l), sk.find_bone("LowerArm." + l), sk.find_bone("Wrist." + l)]
		var meio = sk.find_bone("Middle1." + l)
		var ind = sk.find_bone("Index1." + l)
		var mini = sk.find_bone("Pinky1." + l)
		var direita = l == "R"
		var alvo = w * (Vector3(0.035, -0.04, 0.09) if direita else Vector3(-0.05, -0.035, -0.19))
		Braco.alcancar(sk, ids, alvo, cb * (Vector3(0.7, -1, 0.2) if direita else Vector3(-0.7, -1, 0.1)))
		var frente = w.basis * (Vector3(-0.3, -0.25, -1) if direita else Vector3(0.6, 0.25, -0.75))
		var cruz = w.basis * (Vector3(0, -1, 0.3) if direita else Vector3(-0.2, -0.3, 1))
		Braco.mao(sk, ids[2], meio, ind, mini, frente, cruz)
		var sinal = -1.0 if direita else 1.0
		for dedo in ["Index", "Middle", "Ring", "Pinky"]:
			var cadeia = []
			for n in 3:
				cadeia.append(sk.find_bone("%s%d.%s" % [dedo, n + 1, l]))
			var ang = 0.55 if dedo == "Index" and direita else 0.95
			for osso in cadeia:
				Braco.fechar(sk, [osso], ids[2], ind, mini, meio, ang * (0.55 if osso == cadeia[0] else 0.85), sinal)

# ---------------- interface ----------------
func botao_menu(texto: String, y: float, acao: Callable) -> Button:
	var b = Button.new()
	b.text = texto
	b.add_theme_font_size_override("font_size", 34)
	b.set_anchors_preset(Control.PRESET_CENTER_TOP)
	b.position = Vector2(-220, y)
	b.size = Vector2(440, 76)
	b.pressed.connect(acao)
	menu.add_child(b)
	return b

func criar_interface():
	var cl = CanvasLayer.new()
	add_child(cl)
	tela = Control.new()
	tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tela.draw.connect(desenhar_hud)
	cl.add_child(tela)
	menu = ColorRect.new()
	menu.color = Color(0.03, 0.05, 0.08, 0.6)
	menu.set_anchors_preset(Control.PRESET_FULL_RECT)
	cl.add_child(menu)
	titulo = Label.new()
	titulo.text = "CONQUISTA"
	titulo.add_theme_font_size_override("font_size", 72)
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	titulo.set_anchors_preset(Control.PRESET_TOP_WIDE)
	titulo.position.y = 90
	menu.add_child(titulo)
	escolha_arma = botao_menu("Fuzil: " + ARMAS[0].nome, 250, func():
		arma_atual = (arma_atual + 1) % ARMAS.size()
		escolha_arma.text = "Fuzil: " + ARMAS[arma_atual].nome
		equipar())
	escolha_skin = botao_menu("Skin: " + SKINS[0][0], 345, func():
		skin_atual = (skin_atual + 1) % SKINS.size()
		escolha_skin.text = "Skin: " + SKINS[skin_atual][0]
		equipar())
	botao_menu("JOGAR", 460, comecar)
	var cred = Label.new()
	cred.text = "M4A1 por TORI106 (CC-BY 4.0) · Avatares Microsoft Rocketbox (MIT) · AKM, texturas, céu e sons CC0"
	cred.add_theme_font_size_override("font_size", 18)
	cred.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	cred.position = Vector2(20, -40)
	menu.add_child(cred)

func comecar():
	tickets = [200.0, 200.0]
	vida = 100.0
	morto = 0.0
	mirando = false
	equipar()
	jogador.position = nascimento(AZUL)
	jogador.rotation = Vector3.ZERO
	camera.rotation = Vector3.ZERO
	for s in soldados:
		s.vida = 100.0
		s.morto = 0.0
		s.corpo.visible = true
		s.corpo.rotation = Vector3.ZERO
		s.corpo.position = nascimento(s.time)
	for p in pontos:
		p.valor = 0.0
		p.dono = -1
	dedo_mover = -1
	dedo_olhar = -1
	dedo_tiro = -1
	eixo = Vector2.ZERO
	menu.visible = false
	rodando = true

func botoes() -> Dictionary:
	var t = tela.size
	return {"tiro": [t + Vector2(-170, -200), 85.0], "mirar": [t + Vector2(-150, -400), 55.0],
		"pulo": [t + Vector2(-330, -100), 55.0], "recarregar": [t + Vector2(-360, -250), 50.0]}

func disco(p: Vector2, r: float, texto: String, cor: Color):
	tela.draw_circle(p, r, cor)
	tela.draw_arc(p, r, 0, TAU, 40, Color(1, 1, 1, 0.7), 3.0, true)
	escrever(texto, p + Vector2(0, 8), 22)

func escrever(texto: String, p: Vector2, tam: int, cor := Color.WHITE):
	var f = ThemeDB.fallback_font
	var l = f.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam).x
	tela.draw_string_outline(f, p - Vector2(l / 2, 0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, 6, Color(0, 0, 0, 0.7))
	tela.draw_string(f, p - Vector2(l / 2, 0), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tam, cor)

func cor_dono(d: int) -> Color:
	return Color.WHITE if d == -1 else (Color(0.3, 0.65, 1.0) if d == AZUL else Color(1.0, 0.32, 0.25))

func desenhar_hud():
	if not rodando:
		return
	var t = tela.size
	var c = t / 2
	if dano_t > 0:
		tela.draw_rect(Rect2(Vector2.ZERO, t), Color(1, 0, 0, dano_t * 0.5), false, 60.0)
	if not mirando:
		var ab = 10.0 + recuo_z * 200.0
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			tela.draw_line(c + d * ab, c + d * (ab + 12), Color.WHITE, 3.0)
	else:
		tela.draw_circle(c, 3.0, Color(1, 0.2, 0.15))
	if acerto_t > 0:
		for d in [Vector2(1, 1), Vector2(-1, 1), Vector2(1, -1), Vector2(-1, -1)]:
			tela.draw_line(c + d * 10, c + d * 24, Color.WHITE, 4.0)
	# placar e pontos
	escrever("%d" % ceil(max(tickets[0], 0)), Vector2(c.x - 190, 46), 40, cor_dono(AZUL))
	escrever("%d" % ceil(max(tickets[1], 0)), Vector2(c.x + 190, 46), 40, cor_dono(VERMELHO))
	for i in 3:
		var p = pontos[i]
		var q = Vector2(c.x + (i - 1) * 80, 40)
		tela.draw_circle(q, 26, Color(0, 0, 0, 0.45))
		tela.draw_arc(q, 26, -PI / 2, -PI / 2 + TAU * abs(p.valor), 32, cor_dono(AZUL if p.valor > 0 else VERMELHO), 6.0, true)
		escrever(p.nome, q + Vector2(0, 11), 30, cor_dono(p.dono))
	# minimapa
	var m = Vector2(130, 130)
	tela.draw_circle(m, 100, Color(0.02, 0.05, 0.08, 0.6))
	var mapa = func(pos: Vector3, cor: Color, r: float):
		var v = Vector2(pos.x - jogador.position.x, pos.z - jogador.position.z).rotated(jogador.rotation.y) * 2.2
		if v.length() < 94:
			tela.draw_circle(m + v, r, cor)
	for p in pontos:
		mapa.call(p.pos, Color(cor_dono(p.dono), 0.5), 12.0)
	for s in soldados:
		if s.morto <= 0 and (s.time == AZUL or s.mirando > 0):
			mapa.call(s.corpo.position, cor_dono(s.time), 5.0)
	tela.draw_colored_polygon(PackedVector2Array([m + Vector2(0, -10), m + Vector2(7, 8), m + Vector2(-7, 8)]), Color.WHITE)
	# vida e munição
	tela.draw_rect(Rect2(c.x - 150, t.y - 44, 300, 14), Color(0, 0, 0, 0.5))
	tela.draw_rect(Rect2(c.x - 150, t.y - 44, 3.0 * max(vida, 0), 14), Color(0.9, 0.95, 0.9) if vida > 35 else Color(1, 0.3, 0.2))
	escrever("RECARREGANDO" if recarga > 0 else "%s   %d / ∞" % [ARMAS[arma_atual].nome, municao], Vector2(c.x, t.y - 60), 30)
	# controles
	var b = botoes()
	disco(b.tiro[0], b.tiro[1], "TIRO", Color(0.9, 0.25, 0.2, 0.4))
	disco(b.mirar[0], b.mirar[1], "MIRA", Color(0, 0, 0, 0.35))
	disco(b.pulo[0], b.pulo[1], "PULO", Color(0, 0, 0, 0.35))
	disco(b.recarregar[0], b.recarregar[1], "RECAR.", Color(0, 0, 0, 0.35))
	var base = origem if dedo_mover != -1 else Vector2(210, t.y - 190)
	tela.draw_arc(base, 90, 0, TAU, 48, Color(1, 1, 1, 0.45), 4.0, true)
	tela.draw_circle(base + eixo * 90, 36, Color(1, 1, 1, 0.3))
	if aviso_t > 0:
		escrever(aviso, Vector2(c.x, t.y * 0.3), 34, Color(1, 0.85, 0.3))
	if morto > 0:
		escrever("VOCÊ CAIU! Voltando em %d" % ceil(morto), Vector2(c.x, t.y * 0.42), 46)

func _input(e):
	if not rodando:
		return
	if e is InputEventScreenTouch:
		if e.pressed:
			var b = botoes()
			if e.position.distance_to(b.mirar[0]) < b.mirar[1]:
				mirando = not mirando
			elif e.position.distance_to(b.pulo[0]) < b.pulo[1]:
				if jogador.is_on_floor() and morto <= 0:
					jogador.velocity.y = 6.5
			elif e.position.distance_to(b.recarregar[0]) < b.recarregar[1]:
				recarregar()
			elif e.position.distance_to(b.tiro[0]) < b.tiro[1] * 1.2:
				dedo_tiro = e.index
			elif e.position.x < tela.size.x * 0.45 and dedo_mover == -1:
				dedo_mover = e.index
				origem = e.position
			else:
				dedo_olhar = e.index
		else:
			if e.index == dedo_tiro:
				dedo_tiro = -1
			if e.index == dedo_mover:
				dedo_mover = -1
				eixo = Vector2.ZERO
			if e.index == dedo_olhar:
				dedo_olhar = -1
	elif e is InputEventScreenDrag:
		if e.index == dedo_mover:
			eixo = ((e.position - origem) / 90.0).limit_length(1.0)
		elif e.index == dedo_olhar or e.index == dedo_tiro:
			var k = 0.0022 if mirando else 0.0045
			jogador.rotate_y(-e.relative.x * k)
			camera.rotation.x = clamp(camera.rotation.x - e.relative.y * k, -1.2, 1.2)

# ---------------- combate ----------------
func tocar(caminho: String, db := 0.0):
	var s: AudioStreamPlayer = sons[som_i]
	som_i = (som_i + 1) % sons.size()
	s.stream = load(caminho)
	s.volume_db = db
	s.pitch_scale = randf_range(0.95, 1.05)
	s.play()

func efeito(no: Node3D, tempo: float):
	add_child(no)
	get_tree().create_timer(tempo).timeout.connect(no.queue_free)

func traco(de: Vector3, ate: Vector3):
	var d = ate - de
	if d.length() < 1.0:
		return
	var caixa = BoxMesh.new()
	caixa.size = Vector3(0.015, 0.015, d.length())
	var m = StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(1, 0.85, 0.45)
	caixa.material = m
	var mi = MeshInstance3D.new()
	mi.mesh = caixa
	mi.transform = Transform3D(Basis.looking_at(d.normalized()), de + d / 2)
	efeito(mi, 0.05)

func poeira(p: Vector3, cor: Color):
	var fx = CPUParticles3D.new()
	var q = SphereMesh.new()
	q.radius = 0.025
	q.height = 0.05
	var m = StandardMaterial3D.new()
	m.albedo_color = cor
	q.material = m
	fx.mesh = q
	fx.amount = 14
	fx.lifetime = 0.45
	fx.one_shot = true
	fx.explosiveness = 1.0
	fx.spread = 70
	fx.initial_velocity_min = 1.0
	fx.initial_velocity_max = 4.0
	fx.position = p
	efeito(fx, 0.6)

func raio(de: Vector3, ate: Vector3, quem: CollisionObject3D) -> Dictionary:
	var q = PhysicsRayQueryParameters3D.create(de, ate)
	q.exclude = [quem.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)

func ferir(s, dano: float):
	s.vida -= dano
	if s.vida <= 0 and s.morto <= 0:
		s.morto = 6.0
		s.corpo.collision_layer = 0
		tickets[s.time] -= 1

func recarregar():
	if recarga <= 0 and municao < ARMAS[arma_atual].mun and morto <= 0:
		recarga = 2.0
		mirando = false
		tocar("res://assets/som/mag_out_1.wav")

func atirar():
	var a = ARMAS[arma_atual]
	municao -= 1
	espera = a.cad
	tocar(a.som, -4.0)
	clarao.visible = true
	clarao.rotation.z = randf() * TAU
	get_tree().create_timer(0.04).timeout.connect(func(): clarao.visible = false)
	recuo_z = min(recuo_z + 0.035, 0.09)
	var de = camera.global_position
	var frente = -camera.global_transform.basis.z
	var esp = 0.004 if mirando else 0.018
	frente = (frente + Vector3(randf_range(-esp, esp), randf_range(-esp, esp), randf_range(-esp, esp))).normalized()
	var bateu = raio(de, de + frente * 120, jogador)
	var fim = bateu.position if bateu else de + frente * 120
	traco(porta_arma.global_transform * Vector3(0, 0.07, -0.6), fim)
	if bateu:
		var humano = false
		for s in soldados:
			if s.corpo == bateu.collider:
				humano = true
				if s.time == VERMELHO:
					var vivo = s.morto <= 0
					ferir(s, a.dano * (2.0 if bateu.position.y - s.corpo.position.y > 1.5 else 1.0))
					acerto_t = 0.12
					if vivo and s.morto > 0:
						aviso = "INIMIGO ABATIDO  +100"
						aviso_t = 1.3
		poeira(bateu.position, Color(0.35, 0.02, 0.02) if humano else Color(0.55, 0.45, 0.3))
	camera.rotation.x = min(camera.rotation.x + a.recuo * (0.6 if mirando else 1.0), 1.2)
	jogador.rotate_y(randf_range(-a.recuo, a.recuo) * 0.4)
	if municao <= 0:
		recarregar()

func mover_jogador(delta: float):
	if morto > 0:
		morto -= delta
		camera.position.y = lerp(camera.position.y, 0.4, 0.1)
		if morto <= 0:
			vida = 100.0
			equipar()
			jogador.position = nascimento(AZUL)
		return
	var dir = jogador.global_transform.basis * Vector3(eixo.x, 0, eixo.y)
	var vel = 3.0 if mirando else 6.0
	jogador.velocity.x = dir.x * vel
	jogador.velocity.z = dir.z * vel
	jogador.velocity.y -= 18 * delta
	jogador.move_and_slide()
	var andando = eixo.length() > 0.2 and jogador.is_on_floor()
	if andando:
		balanco += delta * 9.0
		passo_t -= delta
		if passo_t <= 0:
			passo_t = 0.36
			tocar("res://assets/som/passo%d.ogg" % (randi() % 3 + 1), -12.0)
	camera.position.y = lerp(camera.position.y, 1.65 + (sin(balanco * 2) * 0.03 if andando else 0.0), 0.5)
	vida = min(100.0, vida + 3.0 * delta)
	espera -= delta
	if recarga > 0:
		recarga -= delta
		if recarga <= 0:
			municao = ARMAS[arma_atual].mun
			tocar("res://assets/som/mag_in_1.wav")
	elif dedo_tiro != -1 and espera <= 0:
		atirar()

func animar_arma(delta: float):
	var a = ARMAS[arma_atual]
	var k = 0.15 if mirando else 1.0
	var alvo = Vector3(0.0, a.mira_y, -0.24) if mirando else Vector3(0.12, -0.2, -0.27)
	alvo += Vector3(cos(balanco) * 0.008, sin(balanco * 2) * 0.006, 0) * k
	if recarga > 0:
		alvo += Vector3(0, -0.14, 0)
	recuo_z = move_toward(recuo_z, 0.0, delta * 0.4)
	porta_arma.position = porta_arma.position.lerp(alvo, min(1.0, delta * 14.0))
	porta_arma.rotation.x = lerp(porta_arma.rotation.x, -0.55 if recarga > 0 else recuo_z * 0.8, 0.2)
	porta_arma.rotation.z = lerp(porta_arma.rotation.z, 0.35 if recarga > 0 else 0.0, 0.15)
	modelo_arma.position.z = recuo_z * 0.6
	camera.fov = lerp(camera.fov, 48.0 if mirando else 72.0, min(1.0, delta * 12.0))
	pose_bracos()

func mover_soldado(s, delta: float):
	var c: CharacterBody3D = s.corpo
	if s.morto > 0:
		s.morto -= delta
		c.rotation.x = move_toward(c.rotation.x, PI / 2, delta * 4.0)
		if s.morto < 3.0:
			c.visible = false
		if s.morto <= 0:
			s.vida = 100.0
			s.alvo = randi() % 3
			c.visible = true
			c.rotation = Vector3.ZERO
			c.collision_layer = 1
			c.position = nascimento(s.time)
		return
	s.tiro -= delta
	s.mirando -= delta
	if s.tiro <= 0:
		s.tiro = randf_range(0.5, 1.1)
		var olho = c.position + Vector3(0, 1.5, 0)
		var alvos = []
		for o in soldados:
			if o.time != s.time and o.morto <= 0:
				alvos.append(o.corpo)
		if s.time == VERMELHO and morto <= 0:
			alvos.append(jogador)
		var visto = null
		var menor = 30.0
		for a in alvos:
			var d = c.position.distance_to(a.position)
			if d < menor:
				var r = raio(olho, a.position + Vector3(0, 1.2, 0), c)
				if r and r.collider == a:
					visto = a
					menor = d
		if visto:
			var v = visto.position - c.position
			c.rotation.y = atan2(-v.x, -v.z)
			s.mirando = 0.6
			traco(s.fuzil.global_transform * Vector3(0, 0.07, -0.55), visto.position + Vector3(randf_range(-0.4, 0.4), 1.2, randf_range(-0.4, 0.4)))
			if camera.global_position.distance_to(c.position) < 35:
				tocar(ARMAS[1 if s.time == VERMELHO else 0].som, -8.0 - menor * 0.5)
			if randf() < 0.4:
				if visto == jogador:
					vida -= 9
					dano_t = 0.5
					if vida <= 0:
						morto = 5.0
						mirando = false
						tickets[AZUL] -= 1
				else:
					for o in soldados:
						if o.corpo == visto:
							ferir(o, 22)
	var p = pontos[s.alvo]
	var dist = Vector2(p.pos.x - c.position.x, p.pos.z - c.position.z).length()
	var dir = Vector3.ZERO
	if dist > 3.5:
		dir = rumo(s)
	elif p.dono == s.time and randf() < delta * 0.2:
		s.alvo = randi() % 3
	if s.mirando > 0:
		dir *= 0.0
	if s.desvio > 0:
		s.desvio -= delta
		dir = dir.rotated(Vector3.UP, 1.3 * s.lado)
	c.velocity.x = dir.x * 3.6
	c.velocity.z = dir.z * 3.6
	c.velocity.y -= 18 * delta
	c.move_and_slide()
	if c.is_on_wall() and s.desvio <= 0:
		s.desvio = randf_range(0.4, 1.0)
		s.lado = 1.0 if randf() < 0.5 else -1.0
	if s.mirando <= 0 and dir.length() > 0.1:
		c.rotation.y = lerp_angle(c.rotation.y, atan2(-dir.x, -dir.z), 0.15)
	pose_soldado(s, delta, dir.length() > 0.1)

func capturar(delta: float):
	for p in pontos:
		var n = [0, 0]
		for s in soldados:
			if s.morto <= 0 and Vector2(s.corpo.position.x - p.pos.x, s.corpo.position.z - p.pos.z).length() < 5:
				n[s.time] += 1
		if morto <= 0 and Vector2(jogador.position.x - p.pos.x, jogador.position.z - p.pos.z).length() < 5:
			n[AZUL] += 1
		p.valor = clamp(p.valor + clamp(n[AZUL] - n[VERMELHO], -3, 3) * delta * 0.12, -1.0, 1.0)
		if p.valor >= 1.0:
			p.dono = AZUL
		elif p.valor <= -1.0:
			p.dono = VERMELHO
		elif (p.dono == AZUL and p.valor <= 0) or (p.dono == VERMELHO and p.valor >= 0):
			p.dono = -1
		p.mat.albedo_color = cor_dono(p.dono)
		p.pano.albedo_color = cor_dono(p.dono)
		if p.dono != -1:
			tickets[1 - p.dono] -= delta * 0.6

func _physics_process(delta):
	if rodando:
		mover_jogador(delta)
		for s in soldados:
			mover_soldado(s, delta)
		capturar(delta)
		aviso_t -= delta
		acerto_t -= delta
		dano_t -= delta
		if tickets[0] <= 0 or tickets[1] <= 0:
			rodando = false
			titulo.text = "VITÓRIA" if tickets[1] <= 0 else "DERROTA"
			menu.visible = true
	animar_arma(delta)
	tela.queue_redraw()
