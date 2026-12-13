extends CharacterBody3D

const Movimento = preload("res://systems/movimento.gd")
const Combate = preload("res://systems/combate.gd")
const HeroisDados = preload("res://systems/herois_dados.gd")
const ModeloHeroi = preload("res://characters/modelo_heroi.gd")
const Modelos = preload("res://systems/modelos.gd")
const Efeitos = preload("res://systems/efeitos.gd")

## Segundos até o herói reaparecer depois de derrotado.
const TEMPO_REVIVER := 5.0

var id_heroi := ""
var nome := ""
var vida_max: int = 500
var vida: int = 500
var mana_max: int = 300
var mana: float = 300.0
var defesa_fisica := 0.0
var defesa_magica := 0.0
var regeneracao_mana := 4.0
var nivel := 1
var experiencia := 0
var experiencia_proximo_nivel := 100
var vivo := true
## Tamanho, usado por inimigos para calcular o alcance.
var raio := 0.5
var tempo_morto := 0.0

var velocidade: float = 6.0
var alcance_ataque: float = 2.0
var dano_ataque: int = 20
var tipo_dano := "fisico"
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
var recarga_habilidade := 0.0
var direcao_joystick := Vector2.ZERO

var _anim: AnimationPlayer
var _visual: Node3D
var _habilidade: Dictionary = {}

func _ready() -> void:
	alvo = position
	add_to_group("herois")
	add_to_group("time_azul")

## Define quem é o herói: números de jogo e modelo 3D.
func configurar(id: String) -> void:
	var d: Dictionary = HeroisDados.obter(id)
	id_heroi = id
	nivel = 1
	experiencia = 0
	experiencia_proximo_nivel = 100
	nome = d["nome"]
	vida_max = d["vida"]
	vida = vida_max
	mana_max = d["mana"]
	mana = float(mana_max)
	defesa_fisica = d["defesa_fisica"]
	defesa_magica = d["defesa_magica"]
	regeneracao_mana = d["regeneracao_mana"]
	velocidade = d["velocidade"]
	dano_ataque = d["dano"]
	tipo_dano = d["tipo_dano"]
	alcance_ataque = d["alcance"]
	intervalo_ataque = d["intervalo"]
	_habilidade = d["habilidade"]
	recarga_habilidade = 0.0
	var modelo: Node3D = get_node("Modelo")
	for filho in modelo.get_children():
		modelo.remove_child(filho)
		filho.free()
	_visual = ModeloHeroi.construir(modelo, id, d["cor"])
	_anim = Modelos.animador(_visual)
	Modelos.repetir(_anim, "Idle")

func receber_dano(dano: int, tipo: String = "fisico") -> void:
	if not vivo:
		return
	var defesa := defesa_magica if tipo == "magico" else defesa_fisica
	vida = Combate.aplicar_dano(vida, Combate.dano_com_defesa(dano, defesa))
	if vida <= 0:
		_morrer()

func ganhar_experiencia(valor: int) -> void:
	if valor <= 0 or nivel >= 18:
		return
	experiencia += valor
	while nivel < 18 and experiencia >= experiencia_proximo_nivel:
		experiencia -= experiencia_proximo_nivel
		nivel += 1
		experiencia_proximo_nivel = nivel * 100
		vida_max += 35
		mana_max += 20
		dano_ataque += 4
		defesa_fisica += 2.0
		defesa_magica += 1.0
		vida = mini(vida_max, vida + 35)
		mana = minf(float(mana_max), mana + 20.0)

func _causar_dano(alvo: Node, dano: int, tipo: String) -> void:
	if alvo == null or not is_instance_valid(alvo):
		return
	var estava_vivo: bool = alvo.vivo
	alvo.receber_dano(dano, tipo)
	if estava_vivo and not alvo.vivo and "recompensa_experiencia" in alvo:
		ganhar_experiencia(int(alvo.recompensa_experiencia))

func _morrer() -> void:
	vivo = false
	vida = 0
	inimigo = null
	movendo = false
	tempo_morto = 0.0
	Efeitos.cadaver(get_parent(), _visual, 2.5)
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

## Define o movimento contínuo fornecido pelo joystick mobile.
func definir_direcao_joystick(direcao: Vector2) -> void:
	direcao_joystick = direcao.limit_length(1.0)
	if direcao_joystick.length() > 0.05:
		inimigo = null
		movendo = false

## Usa a habilidade ativa do herói no inimigo vivo mais próximo dentro do alcance.
func usar_habilidade(candidatos: Array = []) -> bool:
	if not vivo or recarga_habilidade > 0.0:
		return false
	var custo_mana := float(_habilidade.get("custo_mana", 0.0))
	if mana < custo_mana:
		return false
	var alvo_habilidade = null
	var menor: float = float(_habilidade["alcance"])
	var inimigos: Array = candidatos
	if inimigos.is_empty():
		inimigos = get_tree().get_nodes_in_group("inimigos") if is_inside_tree() else []
	for candidato in inimigos:
		if not candidato.vivo:
			continue
		var distancia: float = Combate.distancia_plana(position, candidato.position)
		if distancia <= menor:
			menor = distancia
			alvo_habilidade = candidato
	if alvo_habilidade == null:
		return false
	mana -= custo_mana
	_causar_dano(alvo_habilidade, int(_habilidade["dano"]), String(_habilidade.get("tipo_dano", "fisico")))
	recarga_habilidade = float(_habilidade["tempo_recarga"])
	match id_heroi:
		"arqueiro":
			Efeitos.projetil(get_parent(), position + Vector3(0.0, 1.3, 0.0), alvo_habilidade.position + Vector3(0.0, 0.9, 0.0), "flecha", Color(1.0, 0.95, 0.5))
		"mago":
			Efeitos.projetil(get_parent(), position + Vector3(0.0, 1.3, 0.0), alvo_habilidade.position + Vector3(0.0, 0.9, 0.0), "fogo", Color(1.0, 0.45, 0.1))
		_:
			Efeitos.estouro(get_parent(), alvo_habilidade.position + Vector3(0.0, 0.9, 0.0), Color(0.5, 0.8, 1.0), 1.0)
	return true

func habilidade_disponivel() -> bool:
	return vivo and recarga_habilidade <= 0.0 and mana >= float(_habilidade.get("custo_mana", 0.0))

func obter_habilidade() -> Dictionary:
	return _habilidade

func _physics_process(delta: float) -> void:
	if not vivo:
		tempo_morto += delta
		if tempo_morto >= TEMPO_REVIVER:
			reviver()
		return
	recarga = maxf(0.0, recarga - delta)
	recarga_habilidade = maxf(0.0, recarga_habilidade - delta)
	mana = minf(float(mana_max), mana + regeneracao_mana * delta)
	if direcao_joystick.length() > 0.05:
		var delta_horizontal: float = direcao_joystick.x * velocidade * delta
		var delta_vertical: float = -direcao_joystick.y * velocidade * delta
		var destino: Vector3 = Movimento.limitar_ao_mapa(position + Vector3(delta_horizontal, 0.0, delta_vertical))
		Modelos.repetir(_anim, "Running_A")
		rotation.y = lerp_angle(rotation.y, atan2(-delta_horizontal, -delta_vertical), 12.0 * delta)
		position = destino
		alvo = destino
		return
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
		_efeito_ataque(inimigo.position)
		_causar_dano(inimigo, dano_ataque, tipo_dano)
		recarga = intervalo_ataque

## Efeito visual de cada herói: flecha, bola de fogo ou faíscas do golpe.
func _efeito_ataque(onde: Vector3) -> void:
	var mao := position + Vector3(0.0, 1.3, 0.0)
	var peito := onde + Vector3(0.0, 0.9, 0.0)
	match id_heroi:
		"arqueiro":
			Efeitos.projetil(get_parent(), mao, peito, "flecha", Color(1.0, 0.9, 0.6))
		"mago":
			Efeitos.projetil(get_parent(), mao, peito, "fogo", Color(1.0, 0.45, 0.1))
		_:
			Efeitos.estouro(get_parent(), peito, Color(1.0, 0.85, 0.4), 0.7)
