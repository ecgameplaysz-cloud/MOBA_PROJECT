extends Node3D

## Constrói a arena BRAVAK com rotas, fortalezas, selvas e rio central.

const EstruturaCena = preload("res://characters/estrutura.tscn")
const Pecas = preload("res://systems/pecas.gd")
const Instancias = preload("res://systems/instancias.gd")
const Ondas = preload("res://systems/ondas.gd")
const Guardiao = preload("res://characters/guardiao.gd")
const CHAO := preload("res://environments/chao.gdshader")
const AGUA := preload("res://environments/agua.gdshader")
const CENARIO := "res://assets/cenario/%s.gltf"
const NATUREZA := "res://assets/natureza/%s.gltf"
const TOM_MATA := Color(0.72, 0.68, 0.5)

const LARGURA := 240.0
const COMPRIMENTO := 240.0
const ACAMPAMENTOS := [Vector3(-45.0, 0.0, 8.0), Vector3(45.0, 0.0, -8.0)]
const BASE_AZUL := Vector3(0.0, 0.0, 108.0)
const BASE_VERMELHA := Vector3(0.0, 0.0, -108.0)
const NUM_ARVORES := 1000

var estruturas: Array = []
var construido := false
var total_instancias := 0
var _instancias := Instancias.new()

func construir() -> void:
	if construido:
		return
	construido = true
	_terreno()
	_rio()
	_pontes()
	_arvores()
	_arbustos()
	_grama_e_flores()
	_pedras()
	_bordas()
	_acampamentos()
	_bases()
	_estruturas()
	_monstros()
	total_instancias = _instancias.montar(self)

func _terreno() -> void:
	var chao := ShaderMaterial.new()
	chao.shader = CHAO
	for nome in ["grama", "terra", "pedra"]:
		chao.set_shader_parameter(nome, load("res://assets/texturas/%s.png" % nome))
	_plano(Vector2(LARGURA, COMPRIMENTO), 0.0, chao)
	var agua := ShaderMaterial.new()
	agua.shader = AGUA
	_plano(Vector2(LARGURA, 8.0), 0.04, agua)

func _plano(tamanho: Vector2, y: float, material: Material) -> void:
	var malha := PlaneMesh.new()
	malha.size = tamanho
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.material_override = material
	mi.position.y = y
	add_child(mi)

func _rio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var nomes := ["waterlily_A", "waterplant_A", "waterplant_B"]
	for i in 180:
		var x := rng.randf_range(-LARGURA / 2.0 + 2.0, LARGURA / 2.0 - 2.0)
		var pos := Vector3(x, 0.05, rng.randf_range(-3.2, 3.2))
		if _perto_de_travessia(pos):
			continue
		_instancias.adicionar(NATUREZA % nomes[i % nomes.size()], rng.randf_range(1.0, 1.8), pos, rng.randf() * TAU, Color.WHITE, false)
	for lado in [-1.0, 1.0]:
		for i in 120:
			var x := rng.randf_range(-LARGURA / 2.0, LARGURA / 2.0)
			var z: float = float(lado) * rng.randf_range(4.5, 6.8)
			var pos := Vector3(x, 0.0, z)
			if _perto_de_travessia(pos):
				continue
			var pedra: String = ["rock_single_A", "rock_single_C", "rock_single_E"][rng.randi_range(0, 2)]
			_instancias.adicionar(CENARIO % pedra, rng.randf_range(0.7, 1.8), pos, rng.randf() * TAU)

func _perto_de_travessia(pos: Vector3) -> bool:
	for lane in Ondas.LANES_X:
		var cruzamento := Ondas.ponto_rota_em_z(lane, 0.0)
		if Vector2(pos.x - cruzamento.x, pos.z - cruzamento.z).length() < 8.0:
			return true
	return false

func _pontes() -> void:
	for lane in Ondas.LANES_X:
		var cruzamento := Ondas.ponto_rota_em_z(lane, 0.0)
		var direcao := Ondas.direcao_rota_em_z(lane, 0.0)
		var ponte := Node3D.new()
		ponte.name = "Ponte_%s" % str(lane)
		ponte.position = cruzamento + Vector3(0.0, 0.12, 0.0)
		ponte.rotation.y = atan2(direcao.x, direcao.z)
		add_child(ponte)
		var pedra := Pecas.material(Color(0.42, 0.43, 0.39))
		var laje := BoxMesh.new()
		laje.size = Vector3(9.0, 0.45, 10.0)
		var piso := MeshInstance3D.new()
		piso.name = "Tabuleiro"
		piso.mesh = laje
		piso.material_override = pedra
		piso.position.y = -0.2
		ponte.add_child(piso)
		for lado in [-1.0, 1.0]:
			var guarda := BoxMesh.new()
			guarda.size = Vector3(0.4, 1.1, 10.0)
			var mureta := MeshInstance3D.new()
			mureta.mesh = guarda
			mureta.material_override = pedra
			mureta.position = Vector3(lado * 4.25, 0.72, 0.0)
			ponte.add_child(mureta)
			for ponta in [-1.0, 1.0]:
				Pecas.cilindro(ponte, 0.65, 0.85, 1.0, Color(0.34, 0.35, 0.32), Vector3(lado * 4.25, 0.8, ponta * 4.2))

func _pedras() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var nomes := ["rock_single_A", "rock_single_C", "rock_single_E"]
	for i in 360:
		var x := rng.randf_range(-LARGURA / 2.0 + 4.0, LARGURA / 2.0 - 4.0)
		var z := rng.randf_range(-COMPRIMENTO / 2.0 + 4.0, COMPRIMENTO / 2.0 - 4.0)
		if not _lugar_livre(x, z, 10.0):
			continue
		_instancias.adicionar(CENARIO % nomes[i % nomes.size()], rng.randf_range(0.8, 2.4), Vector3(x, 0.0, z), rng.randf() * TAU)

func _bordas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var nomes := ["trees_A_medium", "trees_B_medium"]
	for z in range(-116, 117, 5):
		for lado in [-1.0, 1.0]:
			var p := Vector3(lado * rng.randf_range(111.0, 119.0), 0.0, z + rng.randf_range(-1.5, 1.5))
			_instancias.adicionar(CENARIO % nomes[rng.randi_range(0, 1)], rng.randf_range(1.8, 2.8), p, rng.randf() * TAU, TOM_MATA, false)
	for x in range(-116, 117, 6):
		for lado in [-1.0, 1.0]:
			var p := Vector3(x + rng.randf_range(-1.5, 1.5), 0.0, lado * rng.randf_range(111.0, 119.0))
			_instancias.adicionar(CENARIO % nomes[rng.randi_range(0, 1)], rng.randf_range(1.8, 2.8), p, rng.randf() * TAU, TOM_MATA, false)
	var montes := ["mountain_A_grass", "mountain_B_grass_trees", "mountain_C_grass_trees", "hills_A_trees", "hills_B_trees"]
	for i in range(-5, 6, 2):
		var z := float(i) * 20.0
		for lado in [-1.0, 1.0]:
			_instancias.adicionar(NATUREZA % montes[rng.randi_range(0, montes.size() - 1)], rng.randf_range(2.4, 3.1), Vector3(lado * 103.0, 0.0, z), float(rng.randi_range(0, 5)) * PI / 3.0, TOM_MATA, false)

func _arvores() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261212
	var colocadas := 0
	var tentativas := 0
	while colocadas < NUM_ARVORES and tentativas < 6000:
		tentativas += 1
		var x := rng.randf_range(-108.0, 108.0)
		var z := rng.randf_range(-105.0, 105.0)
		if not _lugar_livre(x, z, 12.0):
			continue
		var escala := rng.randf_range(0.85, 1.5)
		_arvore(Vector3(x, 0.0, z), escala, colocadas)
		colocadas += 1

func _lugar_livre(x: float, z: float, folga_rota: float) -> bool:
	if absf(z) > 88.0 and absf(x) < 20.0:
		return false
	if absf(z) < 8.0 or Ondas.distancia_a_rota(Vector2(x, z)) < folga_rota or Ondas.distancia_a_conexao(Vector2(x, z)) < folga_rota * 0.7:
		return false
	for c in ACAMPAMENTOS:
		if Vector2(x - c.x, z - c.z).length() < 14.0:
			return false
	return true

func _arvore(pos: Vector3, escala: float, n: int) -> void:
	if pos.z < -8.0 and n % 4 == 0:
		var seca := "tree_dead_large" if n % 2 == 0 else "tree_dead_medium"
		_instancias.adicionar(NATUREZA % seca, escala * 0.8, pos, pos.z)
	elif pos.z < -8.0 and n % 4 == 1:
		var pinho := "tree_pine_orange_large" if n % 2 == 0 else "tree_pine_orange_medium"
		_instancias.adicionar(NATUREZA % pinho, escala * 0.7, pos, pos.z)
	else:
		var nome := "tree_single_A" if n % 2 == 0 else "tree_single_B"
		_instancias.adicionar(CENARIO % nome, escala * 1.7, pos, pos.z, TOM_MATA)

func _arbustos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 512
	var colocados := 0
	for i in 5000:
		if colocados >= 650:
			break
		var x := rng.randf_range(-108.0, 108.0)
		var z := rng.randf_range(-104.0, 104.0)
		var distancia_rota := Ondas.distancia_a_rota(Vector2(x, z))
		if distancia_rota < 7.0 or distancia_rota > 19.0 or Ondas.distancia_a_conexao(Vector2(x, z)) < 4.5 or absf(z) < 10.0:
			continue
		var nome := "trees_A_small" if i % 2 == 0 else "trees_B_small"
		_instancias.adicionar(NATUREZA % nome, rng.randf_range(0.7, 1.15), Vector3(x, 0.0, z), rng.randf() * TAU, TOM_MATA, false)
		colocados += 1

func _grama_e_flores() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2048
	var grama := _tufo(Color(0.24, 0.52, 0.16), 0.11, 0.32)
	var flores := [_tufo(Color(0.95, 0.85, 0.3), 0.14, 0.2), _tufo(Color(0.75, 0.55, 1.0), 0.14, 0.2), _tufo(Color(1.0, 0.95, 0.95), 0.14, 0.2)]
	var colocados := 0
	for i in 9000:
		if colocados >= 5200:
			break
		var x := rng.randf_range(-110.0, 110.0)
		var z := rng.randf_range(-110.0, 110.0)
		if Ondas.distancia_a_rota(Vector2(x, z)) < 8.0 or Ondas.distancia_a_conexao(Vector2(x, z)) < 3.5 or absf(z) < 5.0 or (absf(z) > 88.0 and absf(x) < 20.0):
			continue
		var malha: Mesh = flores[rng.randi() % flores.size()] if rng.randf() < 0.08 else grama
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.3)), Vector3(x, 0.0, z))
		_instancias.adicionar_malha(malha, t)
		colocados += 1

func _tufo(cor: Color, largura: float, altura: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 3:
		var giro := Basis(Vector3.UP, i * TAU / 3.0)
		var centro := giro * Vector3(0.0, 0.0, 0.1)
		for v in [Vector3(-largura / 2.0, 0.0, 0.0), Vector3(largura / 2.0, 0.0, 0.0), Vector3(0.0, altura, 0.06)]:
			st.set_normal(Vector3.UP)
			st.add_vertex(centro + giro * v)
	var m := StandardMaterial3D.new()
	m.albedo_color = cor
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	st.set_material(m)
	return st.commit()

func _acampamentos() -> void:
	for i in ACAMPAMENTOS.size():
		var c: Vector3 = ACAMPAMENTOS[i]
		Pecas.toro(self, 3.4, 4.0, Color(0.34, 0.3, 0.2), c + Vector3(0.0, 0.04, 0.0))
		var nome := "rock_single_A" if i == 0 else "rock_single_E"
		for angulo in [0.0, TAU / 3.0, TAU * 2.0 / 3.0]:
			var deslocamento := Vector3(cos(angulo) * 4.6, 0.0, sin(angulo) * 4.6)
			_instancias.adicionar(CENARIO % nome, 1.2, c + deslocamento, angulo)

func _bases() -> void:
	for equipe in ["azul", "vermelha"]:
		var lado := 1.0 if equipe == "azul" else -1.0
		var sufixo := "blue" if equipe == "azul" else "red"
		var cor := Color(0.28, 0.58, 1.0) if equipe == "azul" else Color(0.95, 0.27, 0.22)
		for x in [-12.0, -6.0, 6.0, 12.0]:
			_instancias.adicionar(NATUREZA % ("flag_" + sufixo), 4.0, Vector3(x, 0.0, lado * 106.0), PI / 2.0)
		Pecas.toro(self, 3.0, 3.6, cor, Vector3(-5.0, 0.05, lado * 96.0))

func _monstros() -> void:
	for c in ACAMPAMENTOS:
		var g = Guardiao.new()
		g.configurar(c)
		add_child(g)

func _estruturas() -> void:
	for lane in Ondas.LANES_X:
		var comprimento := Ondas.comprimento_rota(lane)
		for progresso in [0.25, 0.42]:
			_estrutura("torre", "azul", Ondas.ponto_rota_distancia(lane, comprimento * progresso))
			_estrutura("torre", "vermelha", Ondas.ponto_rota_distancia(lane, comprimento * (1.0 - progresso)))
	_estrutura("nexo", "azul", BASE_AZUL)
	_estrutura("nexo", "vermelha", BASE_VERMELHA)

func _estrutura(tipo: String, equipe: String, pos: Vector3) -> void:
	var e = EstruturaCena.instantiate()
	e.configurar(tipo, equipe)
	e.position = pos
	add_child(e)
	estruturas.append(e)
