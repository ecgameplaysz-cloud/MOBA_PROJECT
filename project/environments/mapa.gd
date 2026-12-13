extends Node3D

## Monta o cenário por código: chão, rio, 3 lanes, bases, muros, floresta, torres e nexos.
## O time azul (jogador) fica em +Z; o time vermelho (inimigo) em -Z.

const EstruturaCena = preload("res://characters/estrutura.tscn")
const Pecas = preload("res://systems/pecas.gd")
const Modelos = preload("res://systems/modelos.gd")
const CHAO := preload("res://environments/chao.gdshader")
const AGUA := preload("res://environments/agua.gdshader")
const CENARIO := "res://assets/cenario/%s.gltf"

const LARGURA := 40.0
const COMPRIMENTO := 72.0
const LANES_X := [-12.0, 0.0, 12.0]
const TORRES_Z := [10.0, 22.0]
const NEXO_Z := 32.0
const NUM_ARVORES := 90

var estruturas: Array = []
var construido := false
var _tom_mata: StandardMaterial3D

func construir() -> void:
	if construido:
		return
	construido = true
	_terreno()
	_arvores()
	_pedras()
	_bordas()
	_estruturas()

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
		Modelos.criar(self, CENARIO % nomes[i % 3], rng.randf_range(1.5, 3.0), Vector3(x, 0.0, z), rng.randf() * TAU)

## Mata fechada e pedras em volta do mapa, no lugar dos muros.
func _bordas() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 99
	var pontos: Array = []
	for coluna in [1.2, 3.6, 6.0]:
		for z in range(-38, 39, 3):
			pontos.append(Vector3(-LARGURA / 2.0 - coluna, 0.0, z))
			pontos.append(Vector3(LARGURA / 2.0 + coluna, 0.0, z))
	for fila in [1.2, 3.6, 6.0]:
		for x in range(-19, 20, 3):
			pontos.append(Vector3(x, 0.0, -COMPRIMENTO / 2.0 - fila))
	for p in pontos:
		var nome := "trees_A_medium" if rng.randf() < 0.5 else "trees_B_medium"
		var desvio := Vector3(rng.randf_range(-0.6, 0.6), 0.0, rng.randf_range(-0.6, 0.6))
		_escurecer(Modelos.criar(self, CENARIO % nome, rng.randf_range(1.8, 2.5), p + desvio, rng.randf() * TAU))

## Floresta entre as lanes. A semente fixa faz o mapa ser sempre igual.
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
		_arvore(Vector3(x, 0.0, z), escala)
		colocadas += 1

## Fora das lanes (largura 4 + folga) e fora do rio.
func _lugar_livre(x: float, z: float) -> bool:
	if absf(z) < 3.0:
		return false
	for lx in LANES_X:
		if absf(x - lx) < 3.0:
			return false
	return true

## Escurece o verde das árvores para combinar com o chão.
func _escurecer(no: Node3D) -> void:
	if _tom_mata == null:
		_tom_mata = StandardMaterial3D.new()
		_tom_mata.blend_mode = BaseMaterial3D.BLEND_MODE_MUL
		_tom_mata.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		_tom_mata.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_tom_mata.albedo_color = Color(0.72, 0.68, 0.5)
	for malha in no.find_children("*", "MeshInstance3D", true, false):
		malha.material_overlay = _tom_mata

func _arvore(pos: Vector3, escala: float) -> void:
	var nome := "tree_single_A" if int(absf(pos.x * 7.0)) % 2 == 0 else "tree_single_B"
	_escurecer(Modelos.criar(self, CENARIO % nome, escala * 2.0, pos, pos.z))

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
