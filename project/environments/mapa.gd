extends Node3D

## Monta o cenário por código: chão, rio, 3 lanes, bases, muros, floresta, torres e nexos.
## O time azul (jogador) fica em +Z; o time vermelho (inimigo) em -Z.

const EstruturaCena = preload("res://characters/estrutura.tscn")
const Pecas = preload("res://systems/pecas.gd")

const LARGURA := 40.0
const COMPRIMENTO := 72.0
const LANES_X := [-12.0, 0.0, 12.0]
const TORRES_Z := [10.0, 22.0]
const NEXO_Z := 32.0
const NUM_ARVORES := 50

var estruturas: Array = []
var construido := false

func construir() -> void:
	if construido:
		return
	construido = true
	_terreno()
	_arvores()
	_estruturas()

func _terreno() -> void:
	# Chão de grama (topo em y = 0)
	Pecas.caixa(self, Vector3(LARGURA, 0.2, COMPRIMENTO), Color(0.25, 0.45, 0.25), Vector3(0.0, -0.1, 0.0))
	# Rio no meio do mapa
	Pecas.caixa(self, Vector3(LARGURA, 0.02, 4.0), Color(0.2, 0.45, 0.8), Vector3(0.0, 0.01, 0.0))
	# Áreas das bases
	Pecas.caixa(self, Vector3(20.0, 0.03, 10.0), Color(0.35, 0.5, 0.8), Vector3(0.0, 0.015, 31.0))
	Pecas.caixa(self, Vector3(20.0, 0.03, 10.0), Color(0.8, 0.35, 0.35), Vector3(0.0, 0.015, -31.0))
	# As três lanes (caminhos de terra)
	for lx in LANES_X:
		Pecas.caixa(self, Vector3(4.0, 0.04, 66.0), Color(0.72, 0.62, 0.4), Vector3(lx, 0.02, 0.0))
	# Muros nas bordas
	var muro := Color(0.45, 0.45, 0.5)
	Pecas.caixa(self, Vector3(LARGURA + 2.0, 1.5, 1.0), muro, Vector3(0.0, 0.75, COMPRIMENTO / 2.0 + 0.5))
	Pecas.caixa(self, Vector3(LARGURA + 2.0, 1.5, 1.0), muro, Vector3(0.0, 0.75, -COMPRIMENTO / 2.0 - 0.5))
	Pecas.caixa(self, Vector3(1.0, 1.5, COMPRIMENTO), muro, Vector3(LARGURA / 2.0 + 0.5, 0.75, 0.0))
	Pecas.caixa(self, Vector3(1.0, 1.5, COMPRIMENTO), muro, Vector3(-LARGURA / 2.0 - 0.5, 0.75, 0.0))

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

func _arvore(pos: Vector3, escala: float) -> void:
	Pecas.cilindro(self, 0.22, 0.28, 1.2 * escala, Color(0.4, 0.27, 0.15), pos + Vector3(0.0, 0.6 * escala, 0.0))
	Pecas.cilindro(self, 0.0, 1.0 * escala, 2.2 * escala, Color(0.12, 0.4, 0.15), pos + Vector3(0.0, 2.3 * escala, 0.0))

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
