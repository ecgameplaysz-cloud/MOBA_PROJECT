extends CharacterBody3D

const Movimento = preload("res://systems/movimento.gd")
const Combate = preload("res://systems/combate.gd")
const HeroisDados = preload("res://systems/herois_dados.gd")
const ModeloHeroi = preload("res://characters/modelo_heroi.gd")
const Modelos = preload("res://systems/modelos.gd")

## Segundos até o herói reaparecer depois de derrotado.
const TEMPO_REVIVER := 5.0

var id_heroi := ""
var nome := ""
var vida_max: int = 500
var vida: int = 500
var vivo := true
## Tamanho, usado por inimigos para calcular o alcance.
var raio := 0.5
var tempo_morto := 0.0

var velocidade: float = 6.0
var alcance_ataque: float = 2.0
var dano_ataque: int = 20
var intervalo_ataque: float = 0.8

## Onde o herói nasce e reaparece.
var ponto_inicial := Vector3.ZERO

## O herói usa a posição local: ele é filho direto da cena principal, que fica na
## origem, então local e global são iguais (e dá para testar sem a cena na árvore).
var alvo := Vector3.ZERO
var movendo := false

## Inimigo que o herói está perseguindo e atacando (ou null).
var inimigo = null
var recarga := 0.0

var _anim: AnimationPlayer

func _ready() -> void:
	alvo = position
	add_to_group("herois")
	add_to_group("time_azul")

## Define quem é o herói: números de jogo e modelo 3D.
func configurar(id: String) -> void:
	var d: Dictionary = HeroisDados.obter(id)
	id_heroi = id
	nome = d["nome"]
	vida_max = d["vida"]
	vida = vida_max
	velocidade = d["velocidade"]
	dano_ataque = d["dano"]
	alcance_ataque = d["alcance"]
	intervalo_ataque = d["intervalo"]
	var modelo: Node3D = get_node("Modelo")
	for filho in modelo.get_children():
		modelo.remove_child(filho)
		filho.free()
	_anim = Modelos.animador(ModeloHeroi.construir(modelo, id, d["cor"]))
	Modelos.repetir(_anim, "Idle")

func receber_dano(dano: int) -> void:
	if not vivo:
		return
	vida = Combate.aplicar_dano(vida, dano)
	if vida <= 0:
		_morrer()

func _morrer() -> void:
	vivo = false
	vida = 0
	inimigo = null
	movendo = false
	tempo_morto = 0.0
	visible = false

func reviver() -> void:
	vivo = true
	vida = vida_max
	inimigo = null
	movendo = false
	visible = true
	position = ponto_inicial
	alvo = position

## Manda o herói andar até um ponto do chão (limitado ao mapa). Cancela o ataque.
func mover_para(ponto: Vector3) -> void:
	inimigo = null
	var limitado: Vector3 = Movimento.limitar_ao_mapa(ponto)
	alvo = Vector3(limitado.x, position.y, limitado.z)
	movendo = true

## Manda o herói perseguir e atacar um inimigo.
func atacar(novo) -> void:
	if not vivo or novo == null or not novo.vivo:
		return
	inimigo = novo
	movendo = false

func _physics_process(delta: float) -> void:
	if not vivo:
		tempo_morto += delta
		if tempo_morto >= TEMPO_REVIVER:
			reviver()
		return
	recarga = maxf(0.0, recarga - delta)
	if inimigo != null:
		if not is_instance_valid(inimigo) or not inimigo.vivo:
			inimigo = null
			movendo = false
		else:
			_perseguir_e_atacar(delta)
			return
	if not movendo:
		Modelos.repetir(_anim, "Idle")
		return
	Modelos.repetir(_anim, "Running_A")
	var direcao: Vector3 = alvo - position
	if direcao.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-direcao.x, -direcao.z), 12.0 * delta)
	position = Movimento.proximo_passo(position, alvo, velocidade, delta)
	if position.distance_to(alvo) < 0.01:
		position = alvo
		movendo = false

func _perseguir_e_atacar(delta: float) -> void:
	var olhar: Vector3 = inimigo.position - position
	if olhar.length() > 0.05:
		rotation.y = lerp_angle(rotation.y, atan2(-olhar.x, -olhar.z), 12.0 * delta)
	var alcance_total: float = alcance_ataque + float(inimigo.raio)
	if not Combate.em_alcance(position, inimigo.position, alcance_total):
		var destino := Vector3(inimigo.position.x, position.y, inimigo.position.z)
		position = Movimento.proximo_passo(position, destino, velocidade, delta)
		alvo = position
		Modelos.repetir(_anim, "Running_A")
	elif recarga <= 0.0:
		Modelos.uma_vez(_anim, ModeloHeroi.VISUAIS[id_heroi]["ataque"], 1.5)
		inimigo.receber_dano(dano_ataque)
		recarga = intervalo_ataque
