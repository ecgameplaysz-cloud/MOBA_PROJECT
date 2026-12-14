extends Node3D

const Movimento = preload("res://systems/movimento.gd")
const Combate = preload("res://systems/combate.gd")
const HeroisDados = preload("res://systems/herois_dados.gd")
const Ondas = preload("res://systems/ondas.gd")

## Onde o herói do jogador nasce (base azul) e a distância da câmera em relação a ele.
## Ao lado do nexo, para o castelo não tampar o herói no começo.
const PONTO_INICIAL := Vector3(-5.0, 0.0, 96.0)
const DESLOCAMENTO_CAMERA := Vector3(0.0, 30.0, 20.0)

## Folga de toque ao redor de um inimigo, em metros (além do tamanho dele).
const FOLGA_TOQUE := 1.5

@onready var camera: Camera3D = $Camera
@onready var heroi = $Heroi
@onready var marcador: MeshInstance3D = $Marcador
@onready var mapa = $Mapa
@onready var hud = $Hud

var jogo_ativo := false
var fim := false
var ondas: Node3D
var direcao_joystick := Vector2.ZERO

func _ready() -> void:
	mapa.construir()
	for estrutura in mapa.estruturas:
		estrutura.destruida.connect(_ao_destruir_estrutura)
	ondas = Ondas.new()
	ondas.name = "Minions"
	add_child(ondas)
	hud.construir()
	hud.definir_versao("MOBA_PROJECT %s - toque no chão: mover | toque no inimigo: atacar" % ProjectSettings.get_setting("application/config/version"))
	hud.heroi_escolhido.connect(_iniciar)
	hud.joystick_movimento.connect(_ao_movimento_joystick)
	hud.habilidade_usada.connect(_ao_usar_habilidade)
	heroi.ponto_inicial = PONTO_INICIAL
	heroi.position = PONTO_INICIAL
	heroi.visible = false
	camera.position = PONTO_INICIAL + DESLOCAMENTO_CAMERA

## Chamado quando o jogador escolhe o herói na tela inicial.
func _iniciar(id: String) -> void:
	heroi.configurar(id)
	heroi.reviver()
	camera.position = heroi.position + DESLOCAMENTO_CAMERA
	jogo_ativo = true
	ondas.iniciar()

func _ao_destruir_estrutura(estrutura) -> void:
	if estrutura.tipo != "nexo":
		return
	fim = true
	heroi.inimigo = null
	heroi.movendo = false
	# Fim de partida: minions, torres e herói param.
	ondas.parar()
	for no in [ondas, mapa, heroi]:
		no.set_deferred("process_mode", Node.PROCESS_MODE_DISABLED)
	hud.mostrar_mensagem("VITÓRIA!" if estrutura.equipe == "vermelha" else "DERROTA")

func _ao_movimento_joystick(direcao: Vector2) -> void:
	direcao_joystick = direcao
	if jogo_ativo and not fim:
		heroi.definir_direcao_joystick(direcao)

func _ao_usar_habilidade() -> void:
	if jogo_ativo and not fim:
		heroi.usar_habilidade()

func _unhandled_input(evento: InputEvent) -> void:
	if not jogo_ativo or fim:
		return
	if evento is InputEventScreenTouch and evento.pressed:
		_ir_para(evento.position)
	elif evento is InputEventScreenDrag:
		_ir_para(evento.position)
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		_ir_para(evento.position)
	elif evento is InputEventMouseMotion and (evento.button_mask & MOUSE_BUTTON_MASK_LEFT) != 0:
		_ir_para(evento.position)

## Converte o toque na tela em um ponto do chão. Se caiu em um inimigo, ataca; senão, move.
func _ir_para(posicao_tela: Vector2) -> void:
	if not heroi.vivo:
		return
	var origem: Vector3 = camera.project_ray_origin(posicao_tela)
	var direcao: Vector3 = camera.project_ray_normal(posicao_tela)
	var ponto = Movimento.ponto_no_chao(origem, direcao)
	if ponto == null:
		return
	var inimigo = _inimigo_perto(ponto)
	if inimigo != null:
		heroi.atacar(inimigo)
		marcador.visible = false
		return
	heroi.mover_para(ponto)
	marcador.global_position = Vector3(heroi.alvo.x, 0.05, heroi.alvo.z)
	marcador.visible = true

## Inimigo vivo mais próximo do ponto tocado (ou null). Considera também o topo do inimigo:
## como a câmera olha na diagonal, tocar no alto de uma torre cai no chão atrás dela.
func _inimigo_perto(ponto: Vector3):
	var melhor = null
	var menor: float = FOLGA_TOQUE
	for candidato in get_tree().get_nodes_in_group("inimigos"):
		if not candidato.vivo:
			continue
		var c: Vector3 = candidato.position
		var d_base: float = Combate.distancia_plana(ponto, c)
		var d_topo: float = Combate.distancia_plana(ponto, Vector3(c.x, 0.0, c.z - float(candidato.altura) * 0.7))
		var folga: float = minf(d_base, d_topo) - float(candidato.raio)
		if folga <= menor:
			menor = folga
			melhor = candidato
	return melhor

func _process(delta: float) -> void:
	if not jogo_ativo:
		return
	var desejada: Vector3 = heroi.position + DESLOCAMENTO_CAMERA
	camera.position = camera.position.lerp(desejada, minf(1.0, 8.0 * delta))
	hud.atualizar_vida(heroi.nome, heroi.vida, heroi.vida_max, heroi.vivo)
	hud.atualizar_habilidade(heroi.recarga_habilidade, heroi.obter_habilidade().get("nome", ""))
	if marcador.visible and not heroi.movendo:
		marcador.visible = false
