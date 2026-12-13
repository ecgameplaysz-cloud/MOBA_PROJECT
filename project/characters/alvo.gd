extends Node3D

const Combate = preload("res://systems/combate.gd")
const Modelos = preload("res://systems/modelos.gd")

## Segundos até o alvo reaparecer depois de derrotado.
const TEMPO_REVIVER := 3.0

@export var vida_max: int = 100

var vida: int = 100
var vivo := true
var tempo_morto := 0.0
var recompensa_experiencia := 0

## Tamanho do alvo, usado pelo herói para calcular alcance e toque.
var raio := 0.6
var altura := 1.6

func _ready() -> void:
	add_to_group("inimigos")
	# Troca o cilindro simples por um esqueleto de treino.
	for malha in find_children("*", "MeshInstance3D", true, false):
		malha.visible = false
	var modelo := Modelos.criar(self, "res://assets/minions/Skeleton_Minion.glb", 0.8)
	Modelos.repetir(Modelos.animador(modelo), "Idle")
	vida = vida_max
	_atualizar_rotulo()

func receber_dano(dano: int, _tipo: String = "fisico") -> void:
	if not vivo:
		return
	vida = Combate.aplicar_dano(vida, dano)
	if vida <= 0:
		vivo = false
		tempo_morto = 0.0
		visible = false
	_atualizar_rotulo()

func _process(delta: float) -> void:
	if vivo:
		return
	tempo_morto += delta
	if tempo_morto >= TEMPO_REVIVER:
		reviver()

func reviver() -> void:
	vida = vida_max
	vivo = true
	visible = true
	_atualizar_rotulo()

func _atualizar_rotulo() -> void:
	var rotulo = get_node_or_null("Rotulo")
	if rotulo != null:
		rotulo.text = "Boneco %d/%d" % [vida, vida_max]
