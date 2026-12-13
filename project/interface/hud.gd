extends CanvasLayer

## Interface: versão, nome e vida do herói, mensagem de fim de jogo e tela de escolha do herói.
## Tudo é criado por código em construir().

signal heroi_escolhido(id: String)
signal joystick_movimento(direcao: Vector2)
signal habilidade_usada()

const HeroisDados = preload("res://systems/herois_dados.gd")
const Joystick = preload("res://interface/joystick.gd")

var construido := false
var rotulo_versao: Label
var rotulo_nome: Label
var barra_vida: ProgressBar
var rotulo_mensagem: Label
var painel_status: VBoxContainer
var painel_selecao: CenterContainer
var painel_controles: Control
var joystick
var botao_habilidade: Button
var rotulo_habilidade: Label

func construir() -> void:
	if construido:
		return
	construido = true
	var raiz := Control.new()
	raiz.anchor_right = 1.0
	raiz.anchor_bottom = 1.0
	raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(raiz)
	_criar_status(raiz)
	_criar_mensagem(raiz)
	_criar_selecao(raiz)
	_criar_controles(raiz)

func _rotulo(texto: String, tamanho: int) -> Label:
	var r := Label.new()
	r.text = texto
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	r.add_theme_font_size_override("font_size", tamanho)
	r.add_theme_constant_override("outline_size", 8)
	r.add_theme_color_override("font_outline_color", Color.BLACK)
	return r

func _criar_status(raiz: Control) -> void:
	painel_status = VBoxContainer.new()
	painel_status.position = Vector2(48.0, 40.0)
	painel_status.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(painel_status)
	rotulo_versao = _rotulo("", 30)
	painel_status.add_child(rotulo_versao)
	rotulo_nome = _rotulo("", 44)
	painel_status.add_child(rotulo_nome)
	barra_vida = ProgressBar.new()
	barra_vida.custom_minimum_size = Vector2(600.0, 44.0)
	barra_vida.show_percentage = false
	for par in [["background", Color(0.05, 0.05, 0.07, 0.85)], ["fill", Color(0.25, 0.8, 0.3)]]:
		var estilo := StyleBoxFlat.new()
		estilo.bg_color = par[1]
		estilo.set_corner_radius_all(10)
		barra_vida.add_theme_stylebox_override(par[0], estilo)
	barra_vida.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel_status.add_child(barra_vida)
	painel_status.visible = false

func _criar_mensagem(raiz: Control) -> void:
	rotulo_mensagem = _rotulo("", 140)
	rotulo_mensagem.anchor_right = 1.0
	rotulo_mensagem.anchor_bottom = 1.0
	rotulo_mensagem.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotulo_mensagem.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rotulo_mensagem.visible = false
	raiz.add_child(rotulo_mensagem)

func _criar_selecao(raiz: Control) -> void:
	painel_selecao = CenterContainer.new()
	painel_selecao.anchor_right = 1.0
	painel_selecao.anchor_bottom = 1.0
	painel_selecao.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(painel_selecao)
	var caixa := VBoxContainer.new()
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	caixa.add_theme_constant_override("separation", 20)
	painel_selecao.add_child(caixa)
	caixa.add_child(_rotulo("Escolha seu herói", 64))
	for id in HeroisDados.ORDEM:
		var d: Dictionary = HeroisDados.obter(id)
		var botao := Button.new()
		botao.custom_minimum_size = Vector2(1300.0, 170.0)
		botao.text = "%s\n%s" % [d["nome"], HeroisDados.resumo(id)]
		botao.add_theme_font_size_override("font_size", 36)
		botao.pressed.connect(_ao_escolher.bind(id))
		caixa.add_child(botao)

func _criar_controles(raiz: Control) -> void:
	painel_controles = Control.new()
	painel_controles.anchor_right = 1.0
	painel_controles.anchor_bottom = 1.0
	painel_controles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(painel_controles)

	joystick = Joystick.new()
	joystick.position = Vector2(48.0, 1080.0 - joystick.custom_minimum_size.y - 48.0)
	joystick.movimento.connect(_ao_movimento_joystick)
	painel_controles.add_child(joystick)

	var caixa := VBoxContainer.new()
	caixa.anchor_left = 1.0
	caixa.anchor_right = 1.0
	caixa.anchor_top = 1.0
	caixa.anchor_bottom = 1.0
	caixa.position = Vector2(-420.0, -230.0)
	caixa.custom_minimum_size = Vector2(360.0, 180.0)
	caixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel_controles.add_child(caixa)

	rotulo_habilidade = _rotulo("", 28)
	rotulo_habilidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caixa.add_child(rotulo_habilidade)

	botao_habilidade = Button.new()
	botao_habilidade.text = "Habilidade"
	botao_habilidade.custom_minimum_size = Vector2(360.0, 120.0)
	botao_habilidade.add_theme_font_size_override("font_size", 34)
	botao_habilidade.pressed.connect(_ao_habilidade)
	caixa.add_child(botao_habilidade)
	painel_controles.visible = false

func _ao_movimento_joystick(direcao: Vector2) -> void:
	joystick_movimento.emit(direcao)

func _ao_habilidade() -> void:
	habilidade_usada.emit()

func _ao_escolher(id: String) -> void:
	painel_selecao.visible = false
	painel_status.visible = true
	painel_controles.visible = true
	var dados: Dictionary = HeroisDados.obter(id)
	definir_habilidade(dados["habilidade"])
	heroi_escolhido.emit(id)

func definir_habilidade(dados: Dictionary) -> void:
	rotulo_habilidade.text = dados["nome"]
	botao_habilidade.tooltip_text = dados["descricao"]

func atualizar_habilidade(recarga: float, nome: String = "") -> void:
	if nome != "":
		rotulo_habilidade.text = nome
	botao_habilidade.disabled = recarga > 0.0
	if recarga > 0.0:
		botao_habilidade.text = "Habilidade %.1fs" % recarga
	else:
		botao_habilidade.text = "Habilidade"

func definir_versao(texto: String) -> void:
	rotulo_versao.text = texto

func atualizar_vida(nome: String, vida: int, vida_max: int, vivo: bool) -> void:
	rotulo_nome.text = nome if vivo else nome + " (derrotado)"
	barra_vida.max_value = vida_max
	barra_vida.value = vida

func mostrar_mensagem(texto: String) -> void:
	rotulo_mensagem.text = texto
	rotulo_mensagem.visible = texto != ""
