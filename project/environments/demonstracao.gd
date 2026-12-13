extends Node3D

## Vitrine dos recursos: mostra o mapa do jogo, heróis, monstro e efeitos com os modelos reais.
## Abra res://environments/demonstracao.tscn no Godot. Não faz parte da partida.

const Mapa = preload("res://environments/mapa.gd")
const ModeloHeroi = preload("res://characters/modelo_heroi.gd")
const HeroisDados = preload("res://systems/herois_dados.gd")
const Modelos = preload("res://systems/modelos.gd")
const Efeitos = preload("res://systems/efeitos.gd")

## Câmeras: nome -> [posição, ponto observado].
const VISTAS := {
	"geral": [Vector3(30, 34, 34), Vector3(0, 0, 2)],
	"herois": [Vector3(0, 4.5, 9.5), Vector3(0, 1, 2)],
	"rio": [Vector3(9, 8, 11), Vector3(3, 0, 0)],
	"monstro": [Vector3(6, 7, 23), Vector3(6, 1, 15)],
	"base_vermelha": [Vector3(11, 11, -19), Vector3(0, 2, -31)],
}

var camera: Camera3D
var _tempo := 0.0

func _ready() -> void:
	var principal: Node = load("res://environments/main.tscn").instantiate()
	for nome in ["Luz", "Ambiente"]:
		var no: Node = principal.get_node(nome)
		principal.remove_child(no)
		no.owner = null
		add_child(no)
	principal.free()
	var mapa := Mapa.new()
	add_child(mapa)
	mapa.construir()
	# Vitrine: nada ataca nem anda.
	for e in mapa.estruturas:
		e.process_mode = Node.PROCESS_MODE_PAUSABLE
		e.dano = 0
	var x := -2.5
	for id in HeroisDados.ORDEM:
		var raiz := Node3D.new()
		raiz.position = Vector3(x, 0.0, 3.0)
		raiz.rotation.y = PI
		add_child(raiz)
		var modelo: Node3D = ModeloHeroi.construir(raiz, id, HeroisDados.obter(id)["cor"])
		Modelos.repetir(Modelos.animador(modelo), "Idle")
		x += 2.5
	camera = Camera3D.new()
	camera.current = true
	add_child(camera)
	ver("geral")

func ver(nome: String) -> void:
	camera.look_at_from_position(VISTAS[nome][0], VISTAS[nome][1])

func _process(delta: float) -> void:
	_tempo += delta
	if _tempo >= 0.5:
		_tempo = 0.0
		Efeitos.projetil(self, Vector3(-4, 1.4, 3), Vector3(-7, 1, -1), "flecha", Color(1, 0.9, 0.6))
		Efeitos.projetil(self, Vector3(4, 1.4, 3), Vector3(7, 1, -1), "fogo", Color(1, 0.45, 0.1))
		Efeitos.projetil(self, Vector3(0, 4, 10), Vector3(0, 1, 4), "energia", Color(0.3, 0.7, 1.0))
		Efeitos.estouro(self, Vector3(6, 1.5, 15), Color(1, 0.85, 0.4), 1.2)
