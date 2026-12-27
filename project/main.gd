extends Node3D

const AZUL = 0
const VERMELHO = 1
const CORES = [Color(0.2, 0.45, 1.0), Color(1.0, 0.25, 0.2)]

var jogador: CharacterBody3D
var camera: Camera3D
var soldados = []
var pontos = []
var tickets = [200.0, 200.0]
var vida = 100.0
var municao = 30
var recarga = 0.0
var espera_tiro = 0.0
var morto = 0.0
var fim = false

var dedo_mover = -1
var dedo_olhar = -1
var dedo_tiro = -1
var origem = Vector2.ZERO
var eixo = Vector2.ZERO
var hud: Label
var botao: ColorRect
var base_joy: ColorRect

func _ready():
	randomize()
	criar_mundo()
	criar_jogador()
	for i in 5:
		criar_soldado(AZUL)
	for i in 6:
		criar_soldado(VERMELHO)
	criar_hud()

func material(cor):
	var m = StandardMaterial3D.new()
	m.albedo_color = cor
	m.roughness = 0.9
	return m

# textura gerada por ruido, para chao e paredes
func texturizado(cor, escala):
	var ruido = FastNoiseLite.new()
	ruido.frequency = 0.03
	ruido.fractal_octaves = 5
	var faixa = Gradient.new()
	faixa.set_color(0, cor.darkened(0.65))
	faixa.set_color(1, cor.darkened(0.1))
	var tex = NoiseTexture2D.new()
	tex.seamless = true
	tex.noise = ruido
	tex.color_ramp = faixa
	var m = material(Color.WHITE)
	m.albedo_texture = tex
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * escala
	return m

func bloco(pos, tam, cor):
	var corpo = StaticBody3D.new()
	var malha = MeshInstance3D.new()
	var caixa = BoxMesh.new()
	caixa.size = tam
	malha.mesh = caixa
	malha.material_override = texturizado(cor, 0.12 if tam.x > 20 else 0.4)
	var col = CollisionShape3D.new()
	var forma = BoxShape3D.new()
	forma.size = tam
	col.shape = forma
	corpo.add_child(malha)
	corpo.add_child(col)
	corpo.position = pos
	add_child(corpo)

func criar_mundo():
	var luz = DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-38, 35, 0)
	luz.light_color = Color(1.0, 0.9, 0.75)
	luz.light_energy = 0.8
	luz.shadow_enabled = true
	luz.directional_shadow_max_distance = 60.0
	add_child(luz)
	var amb = WorldEnvironment.new()
	var env = Environment.new()
	var ceu = Sky.new()
	var mat_ceu = ProceduralSkyMaterial.new()
	mat_ceu.sky_top_color = Color(0.22, 0.38, 0.6)
	mat_ceu.sky_horizon_color = Color(0.72, 0.75, 0.76)
	mat_ceu.ground_horizon_color = Color(0.72, 0.75, 0.76)
	ceu.sky_material = mat_ceu
	env.background_mode = Environment.BG_SKY
	env.sky = ceu
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.45
	env.tonemap_exposure = 0.75
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.7, 0.72, 0.74)
	env.fog_density = 0.008
	amb.environment = env
	add_child(amb)
	bloco(Vector3(0, -0.5, 0), Vector3(90, 1, 90), Color(0.45, 0.55, 0.35))
	for s in [-1, 1]:
		bloco(Vector3(45 * s, 2, 0), Vector3(1, 4, 90), Color.DIM_GRAY)
		bloco(Vector3(0, 2, 45 * s), Vector3(90, 4, 1), Color.DIM_GRAY)
	seed(7)
	for i in 45:
		var p = Vector3(randf_range(-38, 38), 1, randf_range(-28, 28))
		bloco(p, Vector3(randf_range(1.5, 4), 2, randf_range(1.5, 4)), Color(0.6, 0.5, 0.35))
	randomize()
	var nomes = ["A", "B", "C"]
	for i in 3:
		var pos = Vector3((i - 1) * 26, 0.05, 0)
		var disco = MeshInstance3D.new()
		var cil = CylinderMesh.new()
		cil.top_radius = 5.0
		cil.bottom_radius = 5.0
		cil.height = 0.1
		disco.mesh = cil
		disco.material_override = material(Color.WHITE)
		disco.position = pos
		add_child(disco)
		var letra = Label3D.new()
		letra.text = nomes[i]
		letra.font_size = 400
		letra.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		letra.position = pos + Vector3(0, 5, 0)
		add_child(letra)
		pontos.append({"nome": nomes[i], "pos": pos, "disco": disco, "valor": 0.0, "dono": -1})

func capsula(corpo):
	var col = CollisionShape3D.new()
	var forma = CapsuleShape3D.new()
	forma.radius = 0.45
	forma.height = 1.8
	col.shape = forma
	col.position.y = 0.9
	corpo.add_child(col)

func nascimento(time):
	var lado = 1 if time == AZUL else -1
	return Vector3(randf_range(-20, 20), 0.2, lado * randf_range(36, 42))

func criar_jogador():
	jogador = CharacterBody3D.new()
	capsula(jogador)
	camera = Camera3D.new()
	camera.position.y = 1.6
	camera.fov = 75
	jogador.add_child(camera)
	var arma = MeshInstance3D.new()
	var caixa = BoxMesh.new()
	caixa.size = Vector3(0.12, 0.16, 0.7)
	arma.mesh = caixa
	arma.material_override = material(Color(0.1, 0.1, 0.1))
	arma.position = Vector3(0.25, -0.25, -0.6)
	camera.add_child(arma)
	jogador.position = nascimento(AZUL)
	add_child(jogador)

func criar_soldado(time):
	var c = CharacterBody3D.new()
	capsula(c)
	var malha = MeshInstance3D.new()
	var m = CapsuleMesh.new()
	m.radius = 0.45
	m.height = 1.8
	malha.mesh = m
	malha.material_override = material(CORES[time])
	malha.position.y = 0.9
	c.add_child(malha)
	c.position = nascimento(time)
	add_child(c)
	soldados.append({"corpo": c, "time": time, "vida": 100.0, "morto": 0.0, "tiro": randf(), "alvo": randi() % 3, "desvio": 0.0, "lado": 1.0})

func quadro(pai, pos, tam, cor):
	var r = ColorRect.new()
	r.position = pos
	r.size = tam
	r.color = cor
	pai.add_child(r)
	return r

func criar_hud():
	var tela = CanvasLayer.new()
	add_child(tela)
	hud = Label.new()
	hud.position = Vector2(30, 20)
	hud.add_theme_font_size_override("font_size", 30)
	tela.add_child(hud)
	var centro = get_viewport().get_visible_rect().size / 2
	quadro(tela, centro - Vector2(12, 2), Vector2(24, 4), Color.WHITE)
	quadro(tela, centro - Vector2(2, 12), Vector2(4, 24), Color.WHITE)
	var t = get_viewport().get_visible_rect().size
	botao = quadro(tela, t - Vector2(240, 240), Vector2(170, 170), Color(1, 0.3, 0.2, 0.5))
	base_joy = quadro(tela, Vector2(80, t.y - 240), Vector2(160, 160), Color(1, 1, 1, 0.2))

func _input(e):
	if e is InputEventScreenTouch:
		if e.pressed:
			if fim:
				get_tree().reload_current_scene()
			elif botao.get_global_rect().has_point(e.position):
				dedo_tiro = e.index
			elif e.position.x < get_viewport().get_visible_rect().size.x / 2:
				dedo_mover = e.index
				origem = e.position
				base_joy.position = origem - base_joy.size / 2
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
			jogador.rotate_y(-e.relative.x * 0.005)
			camera.rotation.x = clamp(camera.rotation.x - e.relative.y * 0.005, -1.2, 1.2)

func raio(de, ate, quem):
	var q = PhysicsRayQueryParameters3D.create(de, ate)
	q.exclude = [quem.get_rid()]
	return get_world_3d().direct_space_state.intersect_ray(q)

func ferir(s, dano):
	s.vida -= dano
	if s.vida <= 0 and s.morto <= 0:
		s.morto = 5.0
		s.corpo.position = Vector3(0, -50, 0)
		tickets[s.time] -= 1

func atirar():
	municao -= 1
	espera_tiro = 0.13
	var de = camera.global_position
	var bateu = raio(de, de - camera.global_transform.basis.z * 80, jogador)
	if bateu:
		for s in soldados:
			if s.corpo == bateu.collider and s.time == VERMELHO:
				ferir(s, 34)
	camera.rotation.x = min(camera.rotation.x + 0.008, 1.2)
	if municao <= 0:
		recarga = 1.8

func mover_jogador(delta):
	if morto > 0:
		morto -= delta
		if morto <= 0:
			vida = 100.0
			municao = 30
			recarga = 0.0
			jogador.position = nascimento(AZUL)
		return
	var dir = jogador.global_transform.basis * Vector3(eixo.x, 0, eixo.y)
	jogador.velocity.x = dir.x * 7
	jogador.velocity.z = dir.z * 7
	jogador.velocity.y -= 20 * delta
	jogador.move_and_slide()
	espera_tiro -= delta
	if recarga > 0:
		recarga -= delta
		if recarga <= 0:
			municao = 30
	elif dedo_tiro != -1 and espera_tiro <= 0:
		atirar()

func mover_soldado(s, delta):
	var c = s.corpo
	if s.morto > 0:
		s.morto -= delta
		if s.morto <= 0:
			s.vida = 100.0
			s.alvo = randi() % 3
			c.position = nascimento(s.time)
		return
	var olho = c.position + Vector3(0, 1.5, 0)
	var inimigos = []
	for o in soldados:
		if o.time != s.time and o.morto <= 0:
			inimigos.append(o.corpo)
	if s.time == VERMELHO and morto <= 0:
		inimigos.append(jogador)
	var visto = null
	var menor = 30.0
	for i in inimigos:
		var d = c.position.distance_to(i.position)
		if d < menor:
			var r = raio(olho, i.position + Vector3(0, 1.2, 0), c)
			if r and r.collider == i:
				visto = i
				menor = d
	s.tiro -= delta
	if visto and s.tiro <= 0:
		s.tiro = randf_range(0.6, 1.2)
		if randf() < 0.45:
			if visto == jogador:
				vida -= 9
				if vida <= 0:
					morto = 5.0
					jogador.position = Vector3(0, 0.2, 43)
					tickets[AZUL] -= 1
			else:
				for o in soldados:
					if o.corpo == visto:
						ferir(o, 20)
	var p = pontos[s.alvo]
	var dir = p.pos - c.position
	dir.y = 0
	if dir.length() < 3:
		dir = Vector3.ZERO
		if p.dono == s.time and randf() < delta * 0.2:
			s.alvo = randi() % 3
	dir = dir.normalized()
	if s.desvio > 0:
		s.desvio -= delta
		dir = dir.rotated(Vector3.UP, 1.4 * s.lado)
	c.velocity.x = dir.x * 4
	c.velocity.z = dir.z * 4
	c.velocity.y -= 20 * delta
	c.move_and_slide()
	if c.is_on_wall() and s.desvio <= 0:
		s.desvio = randf_range(0.5, 1.4)
		s.lado = 1.0 if randf() < 0.5 else -1.0

func capturar(delta):
	for p in pontos:
		var n = [0, 0]
		for s in soldados:
			if s.morto <= 0 and s.corpo.position.distance_to(p.pos) < 5:
				n[s.time] += 1
		if morto <= 0 and jogador.position.distance_to(p.pos) < 5:
			n[AZUL] += 1
		p.valor = clamp(p.valor + clamp(n[AZUL] - n[VERMELHO], -3, 3) * delta * 0.12, -1.0, 1.0)
		if p.valor >= 1.0:
			p.dono = AZUL
		elif p.valor <= -1.0:
			p.dono = VERMELHO
		elif (p.dono == AZUL and p.valor <= 0) or (p.dono == VERMELHO and p.valor >= 0):
			p.dono = -1
		p.disco.material_override.albedo_color = Color.WHITE if p.dono == -1 else CORES[p.dono]
		if p.dono != -1:
			tickets[1 - p.dono] -= delta * 0.6

func _physics_process(delta):
	if fim:
		return
	mover_jogador(delta)
	for s in soldados:
		mover_soldado(s, delta)
	capturar(delta)
	var texto = "AZUL %d  x  %d VERMELHO\n" % [max(tickets[0], 0), max(tickets[1], 0)]
	for p in pontos:
		var quem = "livre" if p.dono == -1 else ("azul" if p.dono == AZUL else "vermelho")
		texto += "%s: %s (%d%%)   " % [p.nome, quem, abs(p.valor) * 100]
	texto += "\nVida %d   Municao %s" % [max(vida, 0), "recarregando" if recarga > 0 else str(municao)]
	if morto > 0:
		texto += "\nVoce caiu! Voltando em %d" % ceil(morto)
	if tickets[0] <= 0 or tickets[1] <= 0:
		fim = true
		texto += "\n\n%s  Toque para jogar de novo." % ("VITORIA!" if tickets[1] <= 0 else "DERROTA")
	hud.text = texto
