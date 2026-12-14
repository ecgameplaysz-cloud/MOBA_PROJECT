extends SceneTree

const Movimento = preload("res://systems/movimento.gd")
const Combate = preload("res://systems/combate.gd")
const HeroisDados = preload("res://systems/herois_dados.gd")
const ModeloHeroi = preload("res://characters/modelo_heroi.gd")
const Modelos = preload("res://systems/modelos.gd")
const Minion = preload("res://characters/minion.gd")
const Ondas = preload("res://systems/ondas.gd")
const Guardiao = preload("res://characters/guardiao.gd")

var falhas := 0

func conferir(condicao: bool, nome: String) -> void:
	print(("PASSOU " if condicao else "FALHOU ") + nome)
	if not condicao:
		falhas += 1

func aprox(a: float, b: float) -> bool:
	return absf(a - b) < 0.001

func _initialize() -> void:
	_testar_scripts()
	_testar_movimento()
	_testar_combate()
	_testar_dados_e_modelos()
	_testar_heroi()
	_testar_alvo()
	_testar_ataque()
	_testar_habilidade()
	_testar_estrutura()
	_testar_minion()
	_testar_ondas()
	_testar_cena_principal()
	_testar_mapa()
	_testar_hud()
	_testar_guardiao()
	_testar_assets()
	conferir(bool(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false)), "compressão Android ativa")
	_testar_configuracao_android()
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)

func _testar_configuracao_android() -> void:
	conferir(ProjectSettings.get_setting("application/config/name") == "BRAVAK", "nome de aplicativo BRAVAK")
	conferir(ProjectSettings.get_setting("application/config/version") == "0.9.0", "versão de aplicativo configurada")
	conferir(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile") == "gl_compatibility", "renderer mobile compatível")
	conferir(ProjectSettings.get_setting("display/window/handheld/orientation") == 0, "orientação horizontal configurada")
	var preset := ConfigFile.new()
	var erro := preset.load("res://export_presets.cfg")
	conferir(erro == OK, "preset de exportação Android legível")
	if erro != OK:
		return
	conferir(preset.get_value("preset.0.options", "package/unique_name") == "com.bravak.game", "identificador Android BRAVAK")
	conferir(preset.get_value("preset.0.options", "package/name") == "BRAVAK", "nome Android BRAVAK")
	conferir(preset.get_value("preset.0.options", "permissions/internet") == false, "sem permissão de rede desnecessária")
	var icones := [
		["icons/icon_1024x1024", "res://assets/bravak_icon.png"],
		["launcher_icons/main_192x192", "res://assets/bravak_icon_192.png"],
		["launcher_icons/adaptive_background_432x432", "res://assets/bravak_icon_background.png"],
		["launcher_icons/adaptive_foreground_432x432", "res://assets/bravak_icon_foreground.png"],
		["launcher_icons/adaptive_monochrome_432x432", "res://assets/bravak_icon_monochrome.png"],
	]
	var icones_validos := true
	for item in icones:
		if preset.get_value("preset.0.options", item[0]) != item[1] or not FileAccess.file_exists(item[1]):
			icones_validos = false
	conferir(icones_validos, "ícones Android legados e adaptativos configurados")

func _testar_scripts() -> void:
	for caminho in ["res://scripts/main.gd", "res://characters/heroi.gd", "res://characters/alvo.gd", "res://characters/estrutura.gd", "res://characters/modelo_heroi.gd", "res://environments/mapa.gd", "res://interface/hud.gd", "res://interface/joystick.gd", "res://systems/movimento.gd", "res://systems/combate.gd", "res://systems/herois_dados.gd", "res://systems/pecas.gd", "res://characters/minion.gd", "res://systems/ondas.gd", "res://systems/modelos.gd", "res://systems/instancias.gd", "res://systems/efeitos.gd", "res://characters/guardiao.gd", "res://environments/cristal.gd"]:
		var codigo: Script = load(caminho)
		conferir(codigo != null and codigo.can_instantiate(), "compila " + caminho)

func _testar_movimento() -> void:
	var passo: Vector3 = Movimento.proximo_passo(Vector3.ZERO, Vector3(10, 0, 0), 6.0, 0.5)
	conferir(aprox(passo.x, 3.0), "passo = velocidade x tempo")
	var chegada: Vector3 = Movimento.proximo_passo(Vector3.ZERO, Vector3(2, 0, 0), 6.0, 0.5)
	conferir(aprox(chegada.x, 2.0), "passo não ultrapassa o alvo")
	var limitado: Vector3 = Movimento.limitar_ao_mapa(Vector3(50, 1, -50))
	conferir(aprox(limitado.x, 50.0) and aprox(limitado.z, -50.0) and aprox(limitado.y, 1.0), "limita ponto válido na arena ampliada")
	var fora: Vector3 = Movimento.limitar_ao_mapa(Vector3(150, 1, -150))
	conferir(aprox(fora.x, 118.0) and aprox(fora.z, -118.0), "limita ao perímetro da arena")
	var reto = Movimento.ponto_no_chao(Vector3(0, 10, 0), Vector3(0, -1, 0))
	conferir(reto != null and aprox(reto.x, 0.0) and aprox(reto.y, 0.0) and aprox(reto.z, 0.0), "raio para baixo acerta o chão")
	var inclinado = Movimento.ponto_no_chao(Vector3(0, 10, 0), Vector3(1, -1, 0).normalized())
	conferir(inclinado != null and aprox(inclinado.x, 10.0), "raio inclinado acerta o chão")
	var para_cima = Movimento.ponto_no_chao(Vector3(0, 10, 0), Vector3(0, 1, 0))
	conferir(para_cima == null, "raio para cima não acerta o chão")

func _testar_combate() -> void:
	conferir(Combate.aplicar_dano(100, 30) == 70, "dano reduz a vida")
	conferir(Combate.aplicar_dano(10, 30) == 0, "vida não fica negativa")
	conferir(Combate.aplicar_dano(50, -20) == 50, "dano negativo é ignorado")
	conferir(aprox(Combate.distancia_plana(Vector3(0, 5, 0), Vector3(3, 0, 4)), 5.0), "distância no chão ignora a altura")
	conferir(Combate.em_alcance(Vector3.ZERO, Vector3(2, 0, 0), 2.0), "alvo no limite está ao alcance")
	conferir(not Combate.em_alcance(Vector3.ZERO, Vector3(2.5, 0, 0), 2.0), "alvo longe está fora do alcance")

func _contagem_modelo(id: String) -> int:
	var raiz := Node3D.new()
	ModeloHeroi.construir(raiz, id, Color(1, 0, 0))
	var n: int = raiz.get_child_count()
	raiz.free()
	return n

func _testar_dados_e_modelos() -> void:
	var contagens := []
	for id in HeroisDados.ORDEM:
		var d: Dictionary = HeroisDados.obter(id)
		var completo := true
		for chave in ["nome", "vida", "velocidade", "dano", "alcance", "intervalo", "cor", "descricao"]:
			if not d.has(chave):
				completo = false
		conferir(d.has("habilidade") and d["habilidade"].has("nome") and d["habilidade"].has("tempo_recarga"), "habilidade configurada em " + id)
		conferir(completo, "perfil completo de " + id)
		conferir(HeroisDados.resumo(id).length() > 10, "resumo de " + id)
		var raiz := Node3D.new()
		var modelo: Node3D = ModeloHeroi.construir(raiz, id, d["cor"])
		var anim: AnimationPlayer = Modelos.animador(modelo)
		conferir(anim != null and anim.has_animation("Idle") and anim.has_animation("Running_A") and anim.has_animation(ModeloHeroi.VISUAIS[id]["ataque"]), "modelo 3D animado de " + id)
		contagens.append(ModeloHeroi.VISUAIS[id]["cena"])
		raiz.free()
	conferir(contagens[0] != contagens[1] and contagens[1] != contagens[2] and contagens[0] != contagens[2], "os três modelos são diferentes")

## O herói é testado fora da árvore da cena (usa posição local), chamando o passo de física à mão.
func _testar_heroi() -> void:
	var cena: PackedScene = load("res://characters/heroi.tscn")
	conferir(cena != null, "herói carrega")
	if cena == null:
		return
	var heroi = cena.instantiate()
	heroi.configurar("guerreiro")
	conferir(heroi.nome == "Guerreiro" and heroi.vida == 700 and heroi.vida_max == 700, "guerreiro configurado")
	conferir(aprox(heroi.velocidade, 5.5) and heroi.dano_ataque == 35, "guerreiro tem os números certos")
	conferir(heroi.get_node("Modelo").get_child_count() == _contagem_modelo("guerreiro"), "guerreiro tem modelo 3D")
	heroi.configurar("mago")
	conferir(heroi.nome == "Mago" and heroi.vida == 400, "reconfigurar vira mago")
	conferir(heroi.get_node("Modelo").get_child_count() == _contagem_modelo("mago"), "modelo antigo é trocado pelo novo")
	heroi.configurar("guerreiro")

	heroi.position = Vector3.ZERO
	conferir(not heroi.movendo, "herói começa parado")
	heroi.mover_para(Vector3(3, 0, 0))
	conferir(heroi.movendo, "herói anda depois de mover_para")
	heroi._physics_process(0.25)
	conferir(aprox(heroi.position.x, heroi.velocidade * 0.25), "herói anda velocidade x tempo")
	conferir(aprox(heroi.position.y, 0.0), "herói mantém a altura")
	heroi._physics_process(1.0)
	conferir(aprox(heroi.position.x, 3.0), "herói para exatamente no alvo")
	conferir(not heroi.movendo, "herói para ao chegar")
	heroi.mover_para(Vector3(50, 0, -50))
	conferir(aprox(heroi.alvo.x, 50.0) and aprox(heroi.alvo.z, -50.0), "herói alcança novas áreas da arena")

	# Dano, morte e renascimento
	heroi.ponto_inicial = Vector3(0, 0, 27)
	heroi.position = Vector3(5, 0, 5)
	heroi.receber_dano(100)
	conferir(heroi.vida == 600 and heroi.vivo, "herói perde vida")
	heroi.receber_dano(1000)
	conferir(heroi.vida == 0 and not heroi.vivo and not heroi.visible, "herói morre e some")
	heroi._physics_process(2.0)
	conferir(not heroi.vivo, "herói ainda não renasceu")
	heroi._physics_process(3.5)
	conferir(heroi.vivo and heroi.vida == heroi.vida_max and heroi.visible, "herói renasce com vida cheia")
	conferir(heroi.position.is_equal_approx(Vector3(0, 0, 27)), "herói renasce na base")
	heroi.free()

func _testar_alvo() -> void:
	var cena: PackedScene = load("res://characters/alvo.tscn")
	conferir(cena != null, "alvo carrega")
	if cena == null:
		return
	var alvo = cena.instantiate()
	conferir(alvo.vivo and alvo.vida == 100, "alvo começa vivo com vida cheia")
	alvo.receber_dano(30)
	conferir(alvo.vida == 70 and alvo.vivo, "alvo perde vida ao receber dano")
	conferir(alvo.get_node("Rotulo").text == "Boneco 70/100", "rótulo mostra a vida")
	alvo.receber_dano(500)
	conferir(alvo.vida == 0 and not alvo.vivo and not alvo.visible, "alvo morre e some")
	alvo.receber_dano(10)
	conferir(alvo.vida == 0, "alvo morto não recebe dano")
	alvo._process(1.0)
	conferir(not alvo.vivo, "alvo ainda não reapareceu")
	alvo._process(2.5)
	conferir(alvo.vivo and alvo.vida == 100 and alvo.visible, "alvo reaparece com vida cheia")
	alvo.free()

func _testar_ataque() -> void:
	var cena_heroi: PackedScene = load("res://characters/heroi.tscn")
	var cena_alvo: PackedScene = load("res://characters/alvo.tscn")
	if cena_heroi == null or cena_alvo == null:
		conferir(false, "cenas do ataque carregam")
		return

	# Corpo a corpo, alvo ao alcance: ataca de imediato e depois respeita o intervalo.
	var heroi = cena_heroi.instantiate()
	var alvo = cena_alvo.instantiate()
	heroi.configurar("guerreiro")
	heroi.position = Vector3.ZERO
	alvo.position = Vector3(1.5, 0, 0)
	heroi.atacar(alvo)
	conferir(heroi.inimigo == alvo, "herói escolhe o alvo")
	heroi._physics_process(0.1)
	conferir(alvo.vida == 100 - heroi.dano_ataque, "primeiro ataque causa dano")
	heroi._physics_process(0.1)
	conferir(alvo.vida == 100 - heroi.dano_ataque, "herói espera o intervalo entre ataques")
	heroi._physics_process(heroi.intervalo_ataque)
	conferir(alvo.vida == 100 - 2 * heroi.dano_ataque, "segundo ataque depois do intervalo")
	conferir(aprox(heroi.position.x, 0.0), "herói não anda quando já está ao alcance")
	heroi._physics_process(heroi.intervalo_ataque)
	conferir(alvo.vida == 0 and not alvo.vivo, "herói derrota o alvo")
	heroi._physics_process(heroi.intervalo_ataque)
	conferir(heroi.inimigo == null, "herói solta o alvo derrotado")
	heroi.atacar(alvo)
	conferir(heroi.inimigo == null, "herói não ataca alvo derrotado")
	heroi.free()
	alvo.free()

	# Alvo longe: o herói persegue e só ataca quando chega ao alcance.
	var heroi2 = cena_heroi.instantiate()
	var alvo2 = cena_alvo.instantiate()
	heroi2.configurar("guerreiro")
	heroi2.position = Vector3.ZERO
	alvo2.position = Vector3(7, 0, 0)
	heroi2.atacar(alvo2)
	heroi2._physics_process(0.5)
	conferir(aprox(heroi2.position.x, heroi2.velocidade * 0.5) and alvo2.vida == 100, "herói persegue o alvo longe")
	heroi2._physics_process(0.5)
	conferir(aprox(heroi2.position.x, heroi2.velocidade) and alvo2.vida == 100, "herói continua perseguindo")
	heroi2._physics_process(0.1)
	conferir(alvo2.vida == 100 - heroi2.dano_ataque, "herói ataca ao chegar ao alcance")
	heroi2.mover_para(Vector3.ZERO)
	conferir(heroi2.inimigo == null and heroi2.movendo, "mover cancela o ataque")
	heroi2.free()
	alvo2.free()

	# Herói de longe: ataca sem andar.
	var heroi3 = cena_heroi.instantiate()
	var alvo3 = cena_alvo.instantiate()
	heroi3.configurar("arqueiro")
	heroi3.position = Vector3.ZERO
	alvo3.position = Vector3(6, 0, 0)
	heroi3.atacar(alvo3)
	heroi3._physics_process(0.1)
	conferir(aprox(heroi3.position.x, 0.0) and alvo3.vida == 100 - heroi3.dano_ataque, "arqueiro ataca de longe sem andar")
	heroi3.free()
	alvo3.free()

	# Herói morto não ataca.
	var heroi4 = cena_heroi.instantiate()
	var alvo4 = cena_alvo.instantiate()
	heroi4.configurar("guerreiro")
	heroi4.receber_dano(10000)
	heroi4.atacar(alvo4)
	conferir(heroi4.inimigo == null, "herói morto não escolhe alvo")
	heroi4.free()
	alvo4.free()

func _testar_habilidade() -> void:
	var cena_heroi: PackedScene = load("res://characters/heroi.tscn")
	var cena_alvo: PackedScene = load("res://characters/alvo.tscn")
	if cena_heroi == null or cena_alvo == null:
		conferir(false, "cenas da habilidade carregam")
		return
	var heroi = cena_heroi.instantiate()
	var alvo = cena_alvo.instantiate()
	get_root().add_child(heroi)
	get_root().add_child(alvo)
	heroi.configurar("mago")
	heroi.position = Vector3.ZERO
	alvo.position = Vector3(3, 0, 0)
	var dano := int(heroi.obter_habilidade()["dano"])
	conferir(heroi.usar_habilidade([alvo]), "habilidade ativa é usada")
	conferir(alvo.vida == alvo.vida_max - dano, "habilidade causa seu dano")
	conferir(not heroi.habilidade_disponivel(), "habilidade entra em recarga")
	conferir(not heroi.usar_habilidade(), "habilidade não é usada durante a recarga")
	heroi.recarga_habilidade = 0.0
	heroi.definir_direcao_joystick(Vector2(1.0, 0.0))
	conferir(heroi.direcao_joystick.is_equal_approx(Vector2(1.0, 0.0)), "joystick define direção")
	heroi.free()
	alvo.free()

func _testar_estrutura() -> void:
	var cena: PackedScene = load("res://characters/estrutura.tscn")
	var cena_heroi: PackedScene = load("res://characters/heroi.tscn")
	conferir(cena != null, "estrutura carrega")
	if cena == null or cena_heroi == null:
		return
	var torre = cena.instantiate()
	torre.configurar("torre", "vermelha")
	torre.position = Vector3(0, 0, -10)
	conferir(torre.vida == 400 and aprox(torre.raio, 1.6) and torre.get_child_count() > 1, "torre configurada com modelo e colisão")
	conferir(torre.get_node("Rotulo").text == "Torre 400/400", "rótulo da torre")
	var eventos := []
	torre.destruida.connect(func(e): eventos.append(e))

	var heroi = cena_heroi.instantiate()
	heroi.configurar("guerreiro")
	heroi.position = Vector3(0, 0, -5)
	torre.atacar_inimigos([heroi], 0.1)
	conferir(heroi.vida == heroi.vida_max - torre.dano, "torre ataca herói ao alcance")
	torre.atacar_inimigos([heroi], 0.1)
	conferir(heroi.vida == heroi.vida_max - torre.dano, "torre espera o intervalo")
	torre.atacar_inimigos([heroi], torre.intervalo)
	conferir(heroi.vida == heroi.vida_max - 2 * torre.dano, "torre ataca de novo depois do intervalo")
	heroi.position = Vector3(0, 0, 20)
	torre.atacar_inimigos([heroi], torre.intervalo)
	conferir(heroi.vida == heroi.vida_max - 2 * torre.dano, "torre não ataca herói fora do alcance")
	heroi.position = Vector3(0, 0, -5)
	heroi.receber_dano(10000)
	torre.atacar_inimigos([heroi], torre.intervalo)
	conferir(not heroi.vivo and heroi.vida == 0, "torre ignora herói derrotado")

	torre.receber_dano(100)
	conferir(torre.vida == 300 and torre.get_node("Rotulo").text == "Torre 300/400", "torre perde vida")
	torre.receber_dano(1000)
	conferir(not torre.vivo and not torre.visible and eventos.size() == 1, "torre destruída emite o sinal uma vez")
	torre.receber_dano(10)
	conferir(eventos.size() == 1, "torre destruída não emite de novo")
	heroi.free()
	torre.free()

	var nexo = cena.instantiate()
	nexo.configurar("nexo", "azul")
	conferir(nexo.vida == 800 and nexo.dano == 0 and nexo.tipo == "nexo", "nexo configurado")
	var heroi2 = cena_heroi.instantiate()
	heroi2.configurar("mago")
	heroi2.position = Vector3(0, 0, 3)
	nexo.atacar_inimigos([heroi2], 1.0)
	conferir(heroi2.vida == heroi2.vida_max, "nexo não ataca")
	heroi2.free()
	nexo.free()

func _minion(equipe: String, pos: Vector3, rota: Array = []):
	var m = Minion.new()
	m.configurar(equipe, rota)
	m.position = pos
	return m

func _testar_minion() -> void:
	var a = _minion("azul", Vector3.ZERO, [Vector3(0, 0, -10)])
	a.agir([], [], 1.0)
	conferir(aprox(a.position.z, -a.velocidade), "minion segue o caminho")
	var v = _minion("vermelha", Vector3(0, 0, -4))
	a.agir([v], [], 0.1)
	conferir(v.vida == v.vida_max - a.dano, "minion ataca inimigo ao alcance")
	a.agir([v], [], 0.1)
	conferir(v.vida == v.vida_max - a.dano, "minion espera o intervalo")
	v.receber_dano(1000)
	a.agir([v], [], 1.0)
	conferir(not v.vivo and a.position.z < -a.velocidade - 1.0, "minion volta ao caminho depois do combate")
	var longe = _minion("vermelha", Vector3(15, 0, 0))
	conferir(a.escolher_inimigo([longe]) == null, "minion ignora inimigo distante")
	var junto = _minion("azul", a.position + Vector3(0.1, 0, 0))
	var antes: float = a.position.distance_to(junto.position)
	a._separar([junto])
	conferir(a.position.distance_to(junto.position) > antes, "minions aliados se afastam")

	var torre = load("res://characters/estrutura.tscn").instantiate()
	torre.configurar("torre", "azul")
	var heroi = load("res://characters/heroi.tscn").instantiate()
	heroi.configurar("guerreiro")
	heroi.position = Vector3(1, 0, 0)
	var alvo = _minion("vermelha", Vector3(5, 0, 0))
	torre.atacar_inimigos([heroi, alvo], 0.1)
	conferir(alvo.vida == alvo.vida_max - torre.dano and heroi.vida == heroi.vida_max, "torre prioriza minion antes do herói")
	var cacador = _minion("vermelha", Vector3(2.0, 0, 0))
	cacador.agir([heroi], [], 0.1)
	conferir(heroi.vida == heroi.vida_max - cacador.dano, "minion ataca o herói")
	cacador.free()
	for no in [a, v, longe, junto, torre, heroi, alvo]:
		no.free()

func _testar_ondas() -> void:
	var ondas = Ondas.new()
	ondas.criar_onda()
	conferir(ondas.vivos("azul") == 9 and ondas.vivos("vermelha") == 9, "onda tem 3 minions por lane por time")
	ondas.criar_onda()
	ondas.criar_onda()
	conferir(ondas.vivos("azul") == Ondas.MAXIMO_POR_TIME, "limite de minions vivos")
	ondas.free()
	ondas = Ondas.new()
	ondas._physics_process(100.0)
	conferir(ondas.get_child_count() == 0, "sem ondas antes da partida")
	ondas.iniciar()
	ondas._physics_process(Ondas.PRIMEIRA_ONDA)
	conferir(ondas.get_child_count() == 18, "primeira onda sai logo")
	ondas._physics_process(Ondas.INTERVALO - 1.0)
	conferir(ondas.get_child_count() == 18, "próxima onda espera o intervalo")
	ondas._physics_process(1.0)
	conferir(ondas.get_child_count() == 36, "onda a cada 30 s")
	ondas.free()
	var azul := Ondas.caminho("azul", -72.0)
	var vermelha := Ondas.caminho("vermelha", -72.0)
	conferir(azul[azul.size() - 1].z < 0.0 and vermelha[vermelha.size() - 1].z > 0.0, "cada time caminha até o nexo inimigo")

	var cena_heroi: PackedScene = load("res://characters/heroi.tscn")
	var percursos_completos := true
	if cena_heroi != null:
		for lane in Ondas.LANES_X:
			var heroi = cena_heroi.instantiate()
			heroi.configurar("guerreiro")
			var rota: Array = Ondas.caminho("azul", lane)
			heroi.position = rota[0]
			for ponto in rota:
				heroi.mover_para(ponto)
				heroi._physics_process(100.0)
			if not heroi.position.is_equal_approx(rota[rota.size() - 1]):
				percursos_completos = false
			heroi.free()
	conferir(percursos_completos, "herói percorre integralmente as três rotas")

func _testar_cena_principal() -> void:
	var cena: PackedScene = load("res://environments/main.tscn")
	conferir(cena != null, "cena principal carrega")
	if cena == null:
		return
	var no := cena.instantiate()
	conferir(no is Node3D, "cena principal é 3D")
	for nome in ["Camera", "Mapa", "Heroi", "Boneco", "Marcador", "Hud"]:
		conferir(no.has_node(nome), "cena tem " + nome)
	conferir(no.get_script() != null and no.get_script().can_instantiate(), "script principal compila")
	no.free()

func _testar_mapa() -> void:
	var cena: PackedScene = load("res://environments/main.tscn")
	if cena == null:
		return
	var no := cena.instantiate()
	var mapa = no.get_node("Mapa")
	mapa.construir()
	conferir(aprox(mapa.LARGURA, 240.0) and aprox(mapa.COMPRIMENTO, 240.0), "terreno mede 240 por 240")
	var rotas_completas := true
	for lane in Ondas.LANES_X:
		var azul := Ondas.caminho("azul", lane)
		var vermelha := Ondas.caminho("vermelha", lane)
		if azul.size() < 5 or vermelha.size() != azul.size() or azul[0].z < 90.0 or azul[azul.size() - 1].z > -90.0 or vermelha[0].z > -90.0 or vermelha[vermelha.size() - 1].z < 90.0:
			rotas_completas = false
	conferir(rotas_completas, "três rotas contínuas conectam as bases opostas")
	var central := Ondas.pontos_rota(0.0)
	var desvio_central := 0.0
	for ponto in central:
		desvio_central = maxf(desvio_central, absf(ponto.x))
	conferir(desvio_central > 25.0, "rota central cruza o mapa na diagonal")
	conferir(Ondas.distancia_a_conexao(Vector2(-48.0, 58.0)) < 1.0 and Ondas.distancia_a_conexao(Vector2(45.0, -51.0)) < 1.0, "trilhas secundárias conectam as regiões")
	var torres_equilibradas := true
	for lane in Ondas.LANES_X:
		var distancia := Ondas.comprimento_rota(lane)
		var azul := Ondas.ponto_rota_distancia(lane, distancia * 0.25)
		var vermelha := Ondas.ponto_rota_distancia(lane, distancia * 0.75)
		var recuo_azul := Ondas.distancia_rota_ate_ponto(lane, azul)
		var recuo_vermelho := distancia - Ondas.distancia_rota_ate_ponto(lane, vermelha)
		if not aprox(recuo_azul, recuo_vermelho):
			torres_equilibradas = false
	conferir(torres_equilibradas, "posições defensivas espelhadas por distância de rota")
	var pontes := 0
	for filho in mapa.get_children():
		if filho.name.begins_with("Ponte_") and filho.has_node("Tabuleiro"):
			pontes += 1
	conferir(pontes == 3, "rio possui uma ponte navegável em cada rota")
	conferir(mapa.estruturas.size() == 14, "mapa tem 14 estruturas")
	var nexos := 0
	var torres_vermelhas := 0
	var torres_azuis := 0
	var dentro := true
	var colisoes := true
	for e in mapa.estruturas:
		if e.tipo == "nexo":
			nexos += 1
			if (e.equipe == "azul" and e.position.z < 100.0) or (e.equipe == "vermelha" and e.position.z > -100.0):
				dentro = false
		elif e.equipe == "vermelha":
			torres_vermelhas += 1
		else:
			torres_azuis += 1
		if absf(e.position.x) > Movimento.LIMITE_X or absf(e.position.z) > Movimento.LIMITE_Z:
			dentro = false
		if not e.has_node("Colisao/Forma"):
			colisoes = false
	conferir(nexos == 2 and torres_vermelhas == 6 and torres_azuis == 6, "2 nexos e 6 torres por time")
	conferir(dentro, "estruturas ficam dentro do mapa")
	conferir(colisoes, "torres e nexos têm colisão física")
	# A vegetação agora é desenhada por MultiMesh: conta as cópias, não os nós.
	conferir(mapa.total_instancias > 7000, "mapa instanciado para Android (%d cópias)" % mapa.total_instancias)
	var monstros := 0
	for filho in mapa.get_children():
		if filho is Guardiao:
			monstros += 1
	conferir(monstros == 2, "um guardião em cada metade da selva")
	mapa.construir()
	conferir(mapa.estruturas.size() == 14, "construir duas vezes não duplica")
	no.free()

func _testar_hud() -> void:
	var cena: PackedScene = load("res://environments/main.tscn")
	if cena == null:
		return
	var no := cena.instantiate()
	var hud = no.get_node("Hud")
	hud.construir()
	conferir(hud.painel_selecao.find_children("*", "Button", true, false).size() == 3, "tela de escolha tem 3 botões")
	conferir(hud.painel_controles != null and hud.joystick != null and hud.botao_habilidade != null, "HUD mobile tem joystick e habilidade")
	var escolhidos := []
	hud.heroi_escolhido.connect(func(id): escolhidos.append(id))
	hud._ao_escolher("mago")
	conferir(escolhidos == ["mago"], "botão emite o herói escolhido")
	conferir(not hud.painel_selecao.visible and hud.painel_status.visible, "escolher troca a tela de escolha pelo status")
	conferir(hud.painel_controles.visible and hud.rotulo_habilidade.text == "Orbe Solar", "controles mostram a habilidade do herói")
	hud.atualizar_habilidade(5.0, "Orbe Solar")
	conferir(hud.botao_habilidade.disabled and hud.botao_habilidade.text == "Habilidade 5.0s", "HUD mostra recarga da habilidade")
	hud.atualizar_vida("Mago", 150, 400, true)
	conferir(aprox(hud.barra_vida.max_value, 400.0) and aprox(hud.barra_vida.value, 150.0), "barra de vida acompanha o herói")
	hud.atualizar_vida("Mago", 0, 400, false)
	conferir(hud.rotulo_nome.text == "Mago (derrotado)", "nome mostra herói derrotado")
	hud.mostrar_mensagem("VITÓRIA!")
	conferir(hud.rotulo_mensagem.visible and hud.rotulo_mensagem.text == "VITÓRIA!", "mensagem de fim aparece")
	hud.mostrar_mensagem("")
	conferir(not hud.rotulo_mensagem.visible, "mensagem some quando vazia")
	hud._aplicar_layout(Vector2(1280.0, 720.0))
	conferir(hud.joystick.anchor_bottom == 1.0 and hud.joystick.offset_bottom < 0.0 and hud.joystick.custom_minimum_size.x < 220.0, "joystick redimensiona e permanece ancorado em 1280x720")
	conferir(hud._caixa_habilidade.anchor_right == 1.0 and hud._caixa_habilidade.offset_right < 0.0 and hud.botao_habilidade.custom_minimum_size.x <= 360.0, "habilidade respeita a borda em resolução mobile")
	hud._aplicar_layout(Vector2(2340.0, 1080.0))
	conferir(hud.joystick.anchor_left == 0.0 and hud.joystick.anchor_bottom == 1.0 and hud._botoes_selecao.size() == 3, "HUD mantém layout horizontal em proporção ampla")
	no.free()

func _testar_guardiao() -> void:
	var g = Guardiao.new()
	g.configurar(Vector3(6, 0, 15))
	var heroi = load("res://characters/heroi.tscn").instantiate()
	heroi.configurar("guerreiro")
	heroi.position = Vector3(7, 0, 15)
	g.agir([heroi], 1.0)
	conferir(heroi.vida == heroi.vida_max, "guardião não ataca quem não bateu nele")
	g.receber_dano(50)
	g.agir([heroi], 0.1)
	conferir(heroi.vida == heroi.vida_max - g.dano, "guardião revida")
	heroi.position = Vector3(0, 0, 27)
	g.agir([heroi], 0.1)
	conferir(not g.irritado and g.vida == g.vida_max, "guardião desiste e se cura quando o herói foge")
	g.receber_dano(1000)
	conferir(not g.vivo and not g.visible, "guardião morre")
	g.agir([], Guardiao.TEMPO_REVIVER)
	conferir(g.vivo and g.vida == g.vida_max and g.visible, "guardião reaparece")
	g.free()
	heroi.free()

## Todo arquivo do inventário existe, e os modelos carregam com as animações usadas.
func _testar_assets() -> void:
	var texto := FileAccess.get_file_as_string("res://../documentation/ASSET_INVENTORY.json")
	var itens = JSON.parse_string(texto)
	conferir(itens is Array and itens.size() > 0, "inventário legível")
	if not itens is Array:
		return
	var erros := []
	for item in itens:
		var caminho: String = "res://" + String(item["local"]).trim_prefix("project/")
		if FileAccess.get_sha256(caminho) != item["sha256"]:
			erros.append(caminho)
		elif (item["formato"] == "glb" or item["formato"] == "gltf") and load(caminho) == null:
			erros.append(caminho)
	conferir(erros.is_empty(), "%d arquivos do inventário íntegros e carregáveis %s" % [itens.size(), erros])
	var necessarias := {"res://assets/monstros/Skeleton_Warrior.glb": ["Idle", "Walking_D_Skeletons", "2H_Melee_Attack_Chop", "Death_A"],
		"res://assets/minions/Skeleton_Minion.glb": ["Idle", "Walking_A", "1H_Melee_Attack_Chop", "Death_A"]}
	for id in HeroisDados.ORDEM:
		necessarias[ModeloHeroi.VISUAIS[id]["cena"]] = ["Idle", "Running_A", ModeloHeroi.VISUAIS[id]["ataque"], "Death_A"]
	for caminho in necessarias:
		var no: Node = load(caminho).instantiate()
		var anim: AnimationPlayer = Modelos.animador(no)
		conferir(anim != null and necessarias[caminho].all(func(a): return anim.has_animation(a)), "animações de " + caminho.get_file())
		no.free()
