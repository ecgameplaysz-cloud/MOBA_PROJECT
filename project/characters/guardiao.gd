extends Node3D

## Guardião da selva: monstro neutro. Fica no acampamento e só ataca quem bater nele.
## Volta e recupera a vida se o herói se afastar. Reaparece depois de derrotado.

const Combate = preload("res://systems/combate.gd")
const Modelos = preload("res://systems/modelos.gd")
const Efeitos = preload("res://systems/efeitos.gd")

const TEMPO_REVIVER := 30.0
## Distância máxima que ele se afasta do acampamento.
const CORRENTE := 7.0
const VELOCIDADE := 3.5

var vida_max: int = 300
var vida: int = 300
var defesa_fisica := 15.0
var defesa_magica := 5.0
var recompensa_experiencia := 75
var vivo := true
var irritado := false
var raio := 0.9
var altura := 2.6
var alcance := 1.4
var dano: int = 20
var intervalo := 1.3
var recarga := 0.0
var tempo_morto := 0.0
var casa := Vector3.ZERO

var _modelo: Node3D
var _anim: AnimationPlayer
var _rotulo: Label3D

func configurar(posicao: Vector3) -> void:
	casa = posicao
	position = posicao
	add_to_group("inimigos")
	add_to_group("monstros")
	_modelo = Modelos.criar(self, "res://assets/monstros/Skeleton_Warrior.glb", 1.5, Vector3.ZERO, PI)
	_anim = Modelos.animador(_modelo)
	_rotulo = Label3D.new()
	_rotulo.name = "Rotulo"
	_rotulo.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_rotulo.no_depth_test = true
	_rotulo.pixel_size = 0.005
	_rotulo.font_size = 56
	_rotulo.outline_size = 14
	_rotulo.modulate = Color(1.0, 0.85, 0.3)
	_rotulo.position = Vector3(0.0, 3.6, 0.0)
	add_child(_rotulo)
	_atualizar_rotulo()

func _ready() -> void:
	Modelos.repetir(_anim, "Idle")

func receber_dano(valor: int, tipo: String = "fisico") -> void:
	if not vivo:
		return
	var defesa := defesa_magica if tipo == "magico" else defesa_fisica
	vida = Combate.aplicar_dano(vida, Combate.dano_com_defesa(valor, defesa))
	irritado = true
	_atualizar_rotulo()
	if vida <= 0:
		vivo = false
		irritado = false
		tempo_morto = 0.0
		Efeitos.cadaver(get_parent(), _modelo, 2.0)
		visible = false

func reviver() -> void:
	vivo = true
	vida = vida_max
	position = casa
	visible = true
	_atualizar_rotulo()

func agir(alvos: Array, delta: float) -> void:
	if not vivo:
		tempo_morto += delta
		if tempo_morto >= TEMPO_REVIVER:
			reviver()
		return
	recarga = maxf(0.0, recarga - delta)
	var alvo = null
	if irritado:
		for a in alvos:
			if a.vivo and Combate.distancia_plana(casa, a.position) <= CORRENTE:
				alvo = a
				break
	if alvo == null:
		irritado = false
		if Combate.distancia_plana(position, casa) > 0.1:
			_andar(casa, delta)
		else:
			if vida < vida_max:
				vida = vida_max
				_atualizar_rotulo()
			Modelos.repetir(_anim, "Idle")
		return
	if not Combate.em_alcance(position, alvo.position, alcance + float(alvo.raio)):
		_andar(alvo.position, delta)
		return
	_olhar(alvo.position)
	Modelos.repetir(_anim, "Idle")
	if recarga <= 0.0:
		Modelos.uma_vez(_anim, "2H_Melee_Attack_Chop", 1.2)
		alvo.receber_dano(dano)
		recarga = intervalo

func _andar(destino: Vector3, delta: float) -> void:
	_olhar(destino)
	Modelos.repetir(_anim, "Walking_D_Skeletons")
	position = position.move_toward(Vector3(destino.x, position.y, destino.z), VELOCIDADE * delta)

func _olhar(ponto: Vector3) -> void:
	var d: Vector3 = ponto - position
	if Vector2(d.x, d.z).length() > 0.05:
		rotation.y = atan2(-d.x, -d.z)

func _atualizar_rotulo() -> void:
	_rotulo.text = "Guardião %d/%d" % [vida, vida_max]
