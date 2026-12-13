extends Node3D

## Monta o cenário por código: chão, rio, 3 lanes, bases, muros, floresta, torres e nexos.
## O time azul (jogador) fica em +Z; o time vermelho (inimigo) em -Z.

const EstruturaCena = preload("res://characters/estrutura.tscn")
const Pecas = preload("res://systems/pecas.gd")
const Instancias = preload("res://systems/instancias.gd")
const Guardiao = preload("res://characters/guardiao.gd")
const CHAO := preload("res://environments/chao.gdshader")
const AGUA := preload("res://environments/agua.gdshader")
const CENARIO := "res://assets/cenario/%s.gltf"
const NATUREZA := "res://assets/natureza/%s.gltf"
## Escurece o verde das árvores para combinar com o chão.
const TOM_MATA := Color(0.72, 0.68, 0.5)
## Um acampamento de monstro em cada metade da selva.
const ACAMPAMENTOS := [Vector3(6.0, 0.0, 15.0), Vector3(-6.0, 0.0, -15.0)]

const LARGURA := 40.0
const COMPRIMENTO := 72.0
const LANES_X := [-12.0, 0.0, 12.0]
const TORRES_Z := [10.0, 22.0]
const NEXO_Z := 32.0
const NUM_ARVORES := 90
const INTERVALO_IA := 0.1

var estruturas: Array = []
var construido := false
var ia_ativa := false
var _tempo_ia := 0.0
var total_instancias := 0
var _instancias := Instancias.new()

func iniciar_ia() -> void:
	ia_ativa = true
	_tempo_ia = 0.0

func _physics_process(delta: float) -> void:
	if not ia_ativa:
		return
	_tempo_ia += delta
	if _tempo_ia < INTERVALO_IA:
		return
	var delta_ia := _tempo_ia
	_tempo_ia = 0.0
	var azuis := get_tree().get_nodes_in_group("time_azul")
	var vermelhos := get_tree().get_nodes_in_group("time_vermelha")
	for estrutura in estruturas:
		var alvos: Array = vermelhos if estrutura.equipe == "azul" else azuis
		estrutura.atacar_inimigos(alvos, delta_ia)
	var herois := get_tree().get_nodes_in_group("herois")
	for guardiao in get_tree().get_nodes_in_group("monstros"):
		guardiao.agir(herois, delta_ia)

func construir() -> void:
	if construido:
		return
	construido = true
	_terreno()
	_arvores()
	_arbustos()
	_grama_e_flores()
	_pedras()
	_rio()
	_bordas()
	_bases()
	_estruturas()
	_monstros()
	total_instancias = _instancias.montar(self)

func _terreno() -> void:
	# Um só plano: o shader pinta grama, terra das lanes e pedra das bases.
	var chao := ShaderMaterial.new()
	chao.shader = CHAO
	for nome in ["grama", "terra", "pedra"]:
		chao.set_shader_parameter(nome, load("res://assets/texturas/%s.png" % nome))
	_plano(Vector2(LARGURA + 24.0, COMPRIMENTO + 24.0), 0.0, chao)
	var agua := ShaderMaterial.new()
	agua.shader = AGUA
	_plano(Vector2(LARGURA, 4.4), 0.04, agua)

func _plano(tamanho: Vector2, y: float, material: Material) -> void:
	var malha := PlaneMesh.new()
	malha.size = tamanho
	var mi := MeshInstance3D.new()
	mi.mesh = malha
	mi.material_override = material
	mi.position.y = y
	add_child(mi)

func _pedras() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var nomes := ["rock_single_A", "rock_single_C", "rock_single_E"]
	# Margens do rio e beiradas das lanes
	for i in 60:
		var x := rng.randf_range(-LARGURA / 2.0 + 1.0, LARGURA / 2.0 - 1.0)
		var z := (2.6 if i % 2 == 0 else -2.6) + rng.randf_range(-0.4, 0.4)
		if LANES_X.any(func(lx): return absf(x - lx) < 2.5):
			continue
		_instancias.adicionar(CENARIO % nomes[i % 3], rng.randf_range(1.5, 3.0), Vector3(x, 0.0, z), rng.randf() * TAU)

## Vitórias-régias e plantas aquáticas no rio, fora da passagem das lanes.
func _rio() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 31
	var nomes := ["waterlily_A", "waterplant_A", "waterplant_B"]
	for i in 26:
		var x := rng.randf_range(-LARGURA / 2.0 + 1.0, LARGURA / 2.0 - 1.0)
		if LANES_X.any(func(lx): return absf(x - lx) < 2.5):
			continue
		var z := rng.randf_range(-1.6, 1.6)
		_instancias.adicionar(NATUREZA % nomes[i % 3], rng.randf_range(1.2, 1.9), Vector3(x, 0.05, z), rng.randf() * TAU, Color.WHITE, false)

## Mata fechada em volta do mapa e, atrás dela, colinas e montanhas.
func _bordas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var pontos: Array = []
	for coluna in [1.2, 3.6]:
		for z in range(-38, 39, 3):
			pontos.append(Vector3(-LARGURA / 2.0 - coluna, 0.0, z))
			pontos.append(Vector3(LARGURA / 2.0 + coluna, 0.0, z))
	for fila in [1.2, 3.6]:
		for x in range(-19, 20, 3):
			pontos.append(Vector3(x, 0.0, -COMPRIMENTO / 2.0 - fila))
	for p in pontos:
		var nome := "trees_A_medium" if rng.randf() < 0.5 else "trees_B_medium"
		var desvio := Vector3(rng.randf_range(-0.6, 0.6), 0.0, rng.randf_range(-0.6, 0.6))
		_instancias.adicionar(CENARIO % nome, rng.randf_range(1.8, 2.5), p + desvio, rng.randf() * TAU, TOM_MATA, false)
	var montes := ["mountain_A_grass", "mountain_B_grass_trees", "mountain_C_grass_trees", "hills_A_trees", "hills_B_trees"]
	var fundo: Array = []
	for z in range(-40, 41, 7):
		fundo.append(Vector3(-LARGURA / 2.0 - 8.0, 0.0, z))
		fundo.append(Vector3(LARGURA / 2.0 + 8.0, 0.0, z))
	for x in range(-21, 22, 7):
		fundo.append(Vector3(x, 0.0, -COMPRIMENTO / 2.0 - 8.0))
	for i in fundo.size():
		_instancias.adicionar(NATUREZA % montes[rng.randi() % montes.size()], rng.randf_range(3.8, 5.2), fundo[i], float(rng.randi() % 6) * PI / 3.0, TOM_MATA, false)

## Floresta entre as lanes. A semente fixa faz o mapa ser sempre igual.
## O lado vermelho tem pinheiros avermelhados e árvores secas.
func _arvores() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261212
	var colocadas := 0
	var tentativas := 0
	while colocadas < NUM_ARVORES and tentativas < 2000:
		tentativas += 1
		var x := rng.randf_range(-LARGURA / 2.0 + 1.5, LARGURA / 2.0 - 1.5)
		var z := rng.randf_range(-COMPRIMENTO / 2.0 + 8.0, COMPRIMENTO / 2.0 - 8.0)
		var escala := rng.randf_range(0.8, 1.4)
		if not _lugar_livre(x, z):
			continue
		_arvore(Vector3(x, 0.0, z), escala, colocadas)
		colocadas += 1

## Fora das lanes (largura 4 + folga), fora do rio e fora dos acampamentos.
func _lugar_livre(x: float, z: float) -> bool:
	if absf(z) < 3.0:
		return false
	for lx in LANES_X:
		if absf(x - lx) < 3.0:
			return false
	for c in ACAMPAMENTOS:
		if Vector2(x - c.x, z - c.z).length() < 3.6:
			return false
	return true

func _arvore(pos: Vector3, escala: float, n: int) -> void:
	if pos.z < -3.0 and n % 3 == 0:
		var seca := "tree_dead_large" if n % 2 == 0 else "tree_dead_medium"
		_instancias.adicionar(NATUREZA % seca, escala * 0.8, pos, pos.z)
	elif pos.z < -3.0 and n % 3 == 1:
		var pinho := "tree_pine_orange_large" if n % 2 == 0 else "tree_pine_orange_medium"
		_instancias.adicionar(NATUREZA % pinho, escala * 0.7, pos, pos.z)
	else:
		var nome := "tree_single_A" if int(absf(pos.x * 7.0)) % 2 == 0 else "tree_single_B"
		_instancias.adicionar(CENARIO % nome, escala * 2.0, pos, pos.z, TOM_MATA)

## Arbustos (árvores pequenas reduzidas) junto das árvores e na beira das lanes.
func _arbustos() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 512
	var colocados := 0
	for i in 600:
		var x := rng.randf_range(-LARGURA / 2.0 + 1.0, LARGURA / 2.0 - 1.0)
		var z := rng.randf_range(-COMPRIMENTO / 2.0 + 9.0, COMPRIMENTO / 2.0 - 9.0)
		if colocados >= 45 or not _lugar_livre(x, z):
			continue
		var nome := "trees_A_small" if i % 2 == 0 else "trees_B_small"
		_instancias.adicionar(NATUREZA % nome, rng.randf_range(0.6, 0.9), Vector3(x, 0.0, z), rng.randf() * TAU, TOM_MATA, false)
		colocados += 1

## Tufos de grama e flores (originais, gerados por código).
func _grama_e_flores() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2048
	var grama := _tufo(Color(0.24, 0.52, 0.16), 0.11, 0.32)
	var flores := [_tufo(Color(0.95, 0.85, 0.3), 0.14, 0.2), _tufo(Color(0.75, 0.55, 1.0), 0.14, 0.2), _tufo(Color(1.0, 0.95, 0.95), 0.14, 0.2)]
	for i in 1400:
		var x := rng.randf_range(-LARGURA / 2.0, LARGURA / 2.0)
		var z := rng.randf_range(-COMPRIMENTO / 2.0 + 4.0, COMPRIMENTO / 2.0 - 4.0)
		var na_lane := LANES_X.any(func(lx): return absf(x - lx) < 2.7)
		var na_base := absf(x) < 10.5 and absf(z) > 25.5
		if na_lane or na_base or absf(z) < 2.6:
			continue
		var malha: Mesh = flores[rng.randi() % 3] if rng.randf() < 0.08 else grama
		var t := Transform3D(Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3.ONE * rng.randf_range(0.7, 1.3)), Vector3(x, 0.0, z))
		_instancias.adicionar_malha(malha, t)

## Três lâminas triangulares.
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

## Bandeiras das bases e cristais sobre os nexos.
func _bases() -> void:
	for equipe in ["azul", "vermelha"]:
		var lado := 1.0 if equipe == "azul" else -1.0
		var sufixo := "blue" if equipe == "azul" else "red"
		for x in [-9.0, -5.0, 5.0, 9.0]:
			_instancias.adicionar(NATUREZA % ("flag_" + sufixo), 4.0, Vector3(x, 0.0, lado * 34.0), PI / 2.0)

func _monstros() -> void:
	for c in ACAMPAMENTOS:
		var g = Guardiao.new()
		g.configurar(c)
		add_child(g)

func _estruturas() -> void:
	for lx in LANES_X:
		for tz in TORRES_Z:
			_estrutura("torre", "azul", Vector3(lx, 0.0, tz))
			_estrutura("torre", "vermelha", Vector3(lx, 0.0, -tz))
	_estrutura("nexo", "azul", Vector3(0.0, 0.0, NEXO_Z))
	_estrutura("nexo", "vermelha", Vector3(0.0, 0.0, -NEXO_Z))

func _estrutura(tipo: String, equipe: String, pos: Vector3) -> void:
	var e = EstruturaCena.instantiate()
	e.configurar(tipo, equipe)
	e.position = pos
	add_child(e)
	estruturas.append(e)
