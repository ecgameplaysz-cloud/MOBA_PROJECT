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
var _titulo_selecao: Label
var _caixa_habilidade: VBoxContainer
var _botoes_selecao: Array[Button] = []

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
	var viewport := get_viewport()
	if viewport != null:
		viewport.size_changed.connect(_ajustar_layout)
		_aplicar_layout(viewport.get_visible_rect().size)
	else:
		_aplicar_layout(Vector2(1920.0, 1080.0))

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
	_titulo_selecao = _rotulo("Escolha seu herói", 64)
	caixa.add_child(_titulo_selecao)
	_botoes_selecao.clear()
	for id in HeroisDados.ORDEM:
		var d: Dictionary = HeroisDados.obter(id)
		var botao := Button.new()
		botao.text = "%s\n%s" % [d["nome"], HeroisDados.resumo(id)]
		botao.pressed.connect(_ao_escolher.bind(id))
		caixa.add_child(botao)
		_botoes_selecao.append(botao)

func _criar_controles(raiz: Control) -> void:
	painel_controles = Control.new()
	painel_controles.anchor_right = 1.0
	painel_controles.anchor_bottom = 1.0
	painel_controles.mouse_filter = Control.MOUSE_FILTER_IGNORE
	raiz.add_child(painel_controles)

	joystick = Joystick.new()
	joystick.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	joystick.movimento.connect(_ao_movimento_joystick)
	painel_controles.add_child(joystick)

	_caixa_habilidade = VBoxContainer.new()
	_caixa_habilidade.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_caixa_habilidade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel_controles.add_child(_caixa_habilidade)

	rotulo_habilidade = _rotulo("", 28)
	rotulo_habilidade.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caixa_habilidade.add_child(rotulo_habilidade)

	botao_habilidade = Button.new()
	botao_habilidade.text = "Habilidade"
	botao_habilidade.custom_minimum_size = Vector2(360.0, 120.0)
	botao_habilidade.add_theme_font_size_override("font_size", 34)
	botao_habilidade.pressed.connect(_ao_habilidade)
	_caixa_habilidade.add_child(botao_habilidade)
	painel_controles.visible = false

func _ajustar_layout() -> void:
	var viewport := get_viewport()
	if viewport != null:
		_aplicar_layout(viewport.get_visible_rect().size)

func _aplicar_layout(tamanho: Vector2) -> void:
	if tamanho.x <= 0.0 or tamanho.y <= 0.0:
		return
	var escala := clampf(tamanho.y / 1080.0, 0.55, 1.0)
	var margens := Vector4(32.0, 32.0, 32.0, 32.0)
	if OS.get_name() == "Android":
		var tela := DisplayServer.screen_get_size()
		var area := DisplayServer.get_display_safe_area()
		if tela.x > 0 and tela.y > 0 and area.size != Vector2i.ZERO:
			var fator := tamanho / Vector2(tela)
			margens.x = maxf(margens.x, float(area.position.x) * fator.x)
			margens.y = maxf(margens.y, float(area.position.y) * fator.y)
			margens.z = maxf(margens.z, float(tela.x - area.end.x) * fator.x)
			margens.w = maxf(margens.w, float(tela.y - area.end.y) * fator.y)

	painel_status.position = Vector2(margens.x, margens.y)
	rotulo_versao.add_theme_font_size_override("font_size", roundi(30.0 * escala))
	rotulo_nome.add_theme_font_size_override("font_size", roundi(44.0 * escala))
	barra_vida.custom_minimum_size = Vector2(minf(600.0 * escala, tamanho.x * 0.42), 44.0 * escala)
	rotulo_mensagem.add_theme_font_size_override("font_size", roundi(minf(140.0 * escala, tamanho.y * 0.16)))

	var largura_selecao := minf(1300.0 * escala, maxf(0.0, tamanho.x - margens.x - margens.z - 32.0))
	_titulo_selecao.add_theme_font_size_override("font_size", roundi(64.0 * escala))
	for botao in _botoes_selecao:
		botao.custom_minimum_size = Vector2(largura_selecao, 170.0 * escala)
		botao.add_theme_font_size_override("font_size", roundi(36.0 * escala))

	var lado_joystick := 220.0 * escala
	joystick.raio_base = 110.0 * escala
	joystick.raio_knob = 42.0 * escala
	joystick.custom_minimum_size = Vector2.ONE * lado_joystick
	joystick.offset_left = margens.x
	joystick.offset_right = margens.x + lado_joystick
	joystick.offset_top = -margens.w - lado_joystick
	joystick.offset_bottom = -margens.w

	var largura_habilidade := minf(360.0 * escala, tamanho.x * 0.36)
	var altura_habilidade := 180.0 * escala
	_caixa_habilidade.custom_minimum_size = Vector2(largura_habilidade, altura_habilidade)
	_caixa_habilidade.offset_left = -margens.z - largura_habilidade
	_caixa_habilidade.offset_right = -margens.z
	_caixa_habilidade.offset_top = -margens.w - altura_habilidade
	_caixa_habilidade.offset_bottom = -margens.w
	rotulo_habilidade.add_theme_font_size_override("font_size", roundi(28.0 * escala))
	botao_habilidade.custom_minimum_size = Vector2(largura_habilidade, 120.0 * escala)
	botao_habilidade.add_theme_font_size_override("font_size", roundi(34.0 * escala))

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
	if rotulo_habilidade.text != dados["nome"]:
		rotulo_habilidade.text = dados["nome"]
	botao_habilidade.tooltip_text = dados["descricao"]

func atualizar_habilidade(recarga: float, nome: String = "") -> void:
	if nome != "" and rotulo_habilidade.text != nome:
		rotulo_habilidade.text = nome
	var desabilitado := recarga > 0.0
	if botao_habilidade.disabled != desabilitado:
		botao_habilidade.disabled = desabilitado
	if recarga > 0.0:
		var texto := "Habilidade %.1fs" % recarga
		if botao_habilidade.text != texto:
			botao_habilidade.text = texto
	else:
		if botao_habilidade.text != "Habilidade":
			botao_habilidade.text = "Habilidade"

func definir_versao(texto: String) -> void:
	if rotulo_versao.text != texto:
		rotulo_versao.text = texto

func atualizar_vida(nome: String, vida: int, vida_max: int, vivo: bool) -> void:
	var texto_nome := nome if vivo else nome + " (derrotado)"
	if rotulo_nome.text != texto_nome:
		rotulo_nome.text = texto_nome
	if not is_equal_approx(barra_vida.max_value, float(vida_max)):
		barra_vida.max_value = vida_max
	if not is_equal_approx(barra_vida.value, float(vida)):
		barra_vida.value = vida

func mostrar_mensagem(texto: String) -> void:
	if rotulo_mensagem.text != texto:
		rotulo_mensagem.text = texto
	rotulo_mensagem.visible = texto != ""
