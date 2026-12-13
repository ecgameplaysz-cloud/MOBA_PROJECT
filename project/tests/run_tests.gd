extends SceneTree

const Movimento = preload("res://systems/movimento.gd")
const Combate = preload("res://systems/combate.gd")
const HeroisDados = preload("res://systems/herois_dados.gd")
const ModeloHeroi = preload("res://characters/modelo_heroi.gd")
const Modelos = preload("res://systems/modelos.gd")
const Minion = preload("res://characters/minion.gd")
const Ondas = preload("res://systems/ondas.gd")
const Guardiao = preload("res://characters/guardiao.gd")
const Graficos = preload("res://systems/graficos.gd")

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
	_testar_graficos()
	_testar_assets()
	conferir(bool(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false)), "compressão Android ativa")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)

func _testar_scripts() -> void:
	for caminho in ["res://scripts/main.gd", "res://characters/heroi.gd", "res://characters/alvo.gd", "res://characters/estrutura.gd", "res://characters/modelo_heroi.gd", "res://environments/mapa.gd", "res://environments/loading_screen.gd", "res://interface/hud.gd", "res://interface/joystick.gd", "res://systems/movimento.gd", "res://systems/combate.gd", "res://systems/herois_dados.gd", "res://systems/pecas.gd", "res://systems/graficos.gd", "res://characters/minion.gd", "res://systems/ondas.gd", "res://systems/modelos.gd", "res://systems/instancias.gd", "res://systems/efeitos.gd", "res://characters/guardiao.gd", "res://environments/cristal.gd"]:
		var codigo: Script = load(caminho)
		conferir(codigo != null and codigo.can_instantiate(), "compila " + caminho)

func _testar_movimento() -> void:
	var passo: Vector3 = Movimento.proximo_passo(Vector3.ZERO, Vector3(10, 0, 0), 6.0, 0.5)
	conferir(aprox(passo.x, 3.0), "passo = velocidade x tempo")
	var chegada: Vector3 = Movimento.proximo_passo(Vector3.ZERO, Vector3(2, 0, 0), 6.0, 0.5)
	conferir(aprox(chegada.x, 2.0), "passo não ultrapassa o alvo")
	var limitado: Vector3 = Movimento.limitar_ao_mapa(Vector3(50, 1, -50))
	conferir(aprox(limitado.x, 19.0) and aprox(limitado.z, -35.0) and aprox(limitado.y, 1.0), "limita ao mapa")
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
	conferir(Combate.dano_com_defesa(100, 0.0) == 100, "defesa zero preserva o dano")
	conferir(Combate.dano_com_defesa(100, 100.0) == 50, "defesa reduz dano recebido")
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
		for chave in ["nome", "vida", "mana", "defesa_fisica", "defesa_magica", "regeneracao_mana", "velocidade", "dano", "tipo_dano", "alcance", "intervalo", "cor", "descricao"]:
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
	conferir(heroi.mana == heroi.mana_max and heroi.defesa_fisica > heroi.defesa_magica, "guerreiro tem mana e defesa própria")
	conferir(aprox(heroi.velocidade, 5.5) and heroi.dano_ataque == 35, "guerreiro tem os números certos")
	heroi.receber_dano(100)
	conferir(heroi.vida == 700 - Combate.dano_com_defesa(100, heroi.defesa_fisica), "defesa física mitiga dano recebido")
	heroi.ganhar_experiencia(100)
	conferir(heroi.nivel == 2 and heroi.vida_max == 735 and heroi.dano_ataque == 39, "experiência evolui atributos no nível")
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
	conferir(aprox(heroi.alvo.x, 19.0) and aprox(heroi.alvo.z, -35.0), "alvo fora do mapa é limitado")

	# Dano, morte e renascimento
	heroi.ponto_inicial = Vector3(0, 0, 27)
	heroi.position = Vector3(5, 0, 5)
	heroi.receber_dano(100)
	conferir(heroi.vida == 700 - Combate.dano_com_defesa(100, heroi.defesa_fisica) and heroi.vivo, "herói perde vida após mitigação")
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
	alvo.recompensa_experiencia = 25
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
	conferir(heroi.experiencia == 25, "herói recebe experiência por eliminar o alvo")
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
	var mana_inicial: float = heroi.mana
	var dano := int(heroi.obter_habilidade()["dano"])
	conferir(heroi.usar_habilidade([alvo]), "habilidade ativa é usada")
	conferir(alvo.vida == alvo.vida_max - dano, "habilidade causa seu dano")
	conferir(heroi.mana == mana_inicial - float(heroi.obter_habilidade()["custo_mana"]), "habilidade consome mana")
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
	conferir(torre.vida == 400 and aprox(torre.raio, 1.2) and torre.get_child_count() > 1, "torre configurada com modelo")
	conferir(torre.get_node("Rotulo").text == "Torre 400/400", "rótulo da torre")
	var eventos := []
	torre.destruida.connect(func(e): eventos.append(e))

	var heroi = cena_heroi.instantiate()
	heroi.configurar("guerreiro")
	heroi.position = Vector3(0, 0, -5)
	torre.atacar_inimigos([heroi], 0.1)
	var dano_torre := Combate.dano_com_defesa(torre.dano, heroi.defesa_fisica)
	conferir(heroi.vida == heroi.vida_max - dano_torre, "torre ataca herói ao alcance")
	torre.atacar_inimigos([heroi], 0.1)
	conferir(heroi.vida == heroi.vida_max - dano_torre, "torre espera o intervalo")
	torre.atacar_inimigos([heroi], torre.intervalo)
	conferir(heroi.vida == heroi.vida_max - 2 * dano_torre, "torre ataca de novo depois do intervalo")
	heroi.position = Vector3(0, 0, 20)
	torre.atacar_inimigos([heroi], torre.intervalo)
	conferir(heroi.vida == heroi.vida_max - 2 * dano_torre, "torre não ataca herói fora do alcance")
	heroi.position = Vector3(0, 0, -5)
	heroi.receber_dano(10000)
	torre.atacar_inimigos([heroi], torre.intervalo)
	conferir(not heroi.vivo and heroi.vida == 0, "torre ignora herói derrotado")

	torre.receber_dano(100)
	var vida_apos_dano := 400 - Combate.dano_com_defesa(100, torre.defesa_fisica)
	conferir(torre.vida == vida_apos_dano and torre.get_node("Rotulo").text == "Torre %d/400" % vida_apos_dano, "torre perde vida")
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
	conferir(v.vida == v.vida_max - Combate.dano_com_defesa(a.dano, v.defesa_fisica), "minion ataca inimigo ao alcance")
	a.agir([v], [], 0.1)
	conferir(v.vida == v.vida_max - Combate.dano_com_defesa(a.dano, v.defesa_fisica), "minion espera o intervalo")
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
	torre.position = Vector3(1, 0, 0)
	var heroi = load("res://characters/heroi.tscn").instantiate()
	heroi.configurar("guerreiro")
	heroi.position = Vector3(1, 0, 0)
	var alvo = _minion("vermelha", Vector3(5, 0, 0))
	var seletor = _minion("azul", Vector3.ZERO)
	conferir(seletor.escolher_inimigo([torre, alvo]) == alvo, "minions priorizam unidades a torres")
	torre.atacar_inimigos([heroi, alvo], 0.1)
	conferir(alvo.vida == alvo.vida_max - Combate.dano_com_defesa(torre.dano, alvo.defesa_fisica) and heroi.vida == heroi.vida_max, "torre prioriza minion antes do herói")
	var cacador = _minion("vermelha", Vector3(2.0, 0, 0))
	cacador.agir([heroi], [], 0.1)
	conferir(heroi.vida == heroi.vida_max - Combate.dano_com_defesa(cacador.dano, heroi.defesa_fisica), "minion ataca o herói")
	cacador.free()
	for no in [a, v, longe, junto, torre, heroi, alvo, seletor]:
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
	var azul := Ondas.caminho("azul", 12.0)
	var vermelha := Ondas.caminho("vermelha", 12.0)
	conferir(azul[-1].z < 0.0 and vermelha[-1].z > 0.0, "cada time caminha até o nexo inimigo")

func _testar_cena_principal() -> void:
	var cena: PackedScene = load("res://environments/main.tscn")
	conferir(cena != null, "cena principal carrega")
	conferir(ProjectSettings.get_setting("application/run/main_scene") == "res://environments/loading_screen.tscn", "tela de carregamento é a cena inicial")
	var loading: PackedScene = load("res://environments/loading_screen.tscn")
	conferir(loading != null, "tela de carregamento carrega")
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
	conferir(mapa.estruturas.size() == 14, "mapa tem 14 estruturas")
	var nexos := 0
	var torres_vermelhas := 0
	var torres_azuis := 0
	var dentro := true
	for e in mapa.estruturas:
		if e.tipo == "nexo":
			nexos += 1
		elif e.equipe == "vermelha":
			torres_vermelhas += 1
		else:
			torres_azuis += 1
		if absf(e.position.x) > Movimento.LIMITE_X or absf(e.position.z) > Movimento.LIMITE_Z:
			dentro = false
	conferir(nexos == 2 and torres_vermelhas == 6 and torres_azuis == 6, "2 nexos e 6 torres por time")
	conferir(dentro, "estruturas ficam dentro do mapa")
	# A vegetação agora é desenhada por MultiMesh: conta as cópias, não os nós.
	conferir(mapa.total_instancias > 500, "mapa tem floresta, pedras e vegetação (%d cópias)" % mapa.total_instancias)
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
	conferir(aprox(hud.joystick.anchor_top, 1.0) and hud.joystick.position.y < 0.0, "joystick fica ancorado ao rodapé")
	var escolhidos := []
	hud.heroi_escolhido.connect(func(id): escolhidos.append(id))
	hud._ao_escolher("mago")
	conferir(escolhidos == ["mago"], "botão emite o herói escolhido")
	conferir(not hud.painel_selecao.visible and hud.painel_status.visible, "escolher troca a tela de escolha pelo status")
	conferir(hud.painel_controles.visible and hud.rotulo_habilidade.text == "Orbe Solar", "controles mostram a habilidade do herói")
	hud.atualizar_habilidade(5.0, "Orbe Solar")
	conferir(hud.botao_habilidade.disabled and hud.botao_habilidade.text == "Habilidade 5.0s", "HUD mostra recarga da habilidade")
	hud.atualizar_habilidade(0.0, "Orbe Solar", false)
	conferir(hud.botao_habilidade.disabled and hud.botao_habilidade.text == "Sem mana", "HUD bloqueia habilidade sem mana")
	hud.atualizar_vida("Mago", 150, 400, true)
	conferir(aprox(hud.barra_vida.max_value, 400.0) and aprox(hud.barra_vida.value, 150.0), "barra de vida acompanha o herói")
	hud.atualizar_recursos(120.0, 500, 3, 40, 300)
	conferir(aprox(hud.barra_mana.value, 120.0) and hud.rotulo_nivel.text == "Nível 3" and aprox(hud.barra_experiencia.value, 40.0), "HUD mostra mana, nível e experiência")
	conferir(hud.seletor_grafico.item_count == 3, "HUD oferece três perfis gráficos")
	hud.atualizar_vida("Mago", 0, 400, false)
	conferir(hud.rotulo_nome.text == "Mago (derrotado)", "nome mostra herói derrotado")
	hud.mostrar_mensagem("VITÓRIA!")
	conferir(hud.rotulo_mensagem.visible and hud.rotulo_mensagem.text == "VITÓRIA!", "mensagem de fim aparece")
	hud.mostrar_mensagem("")
	conferir(not hud.rotulo_mensagem.visible, "mensagem some quando vazia")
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
	conferir(heroi.vida == heroi.vida_max - Combate.dano_com_defesa(g.dano, heroi.defesa_fisica), "guardião revida")
	heroi.position = Vector3(0, 0, 27)
	g.agir([heroi], 0.1)
	conferir(not g.irritado and g.vida == g.vida_max, "guardião desiste e se cura quando o herói foge")
	g.receber_dano(1000)
	conferir(not g.vivo and not g.visible, "guardião morre")
	g.agir([], Guardiao.TEMPO_REVIVER)
	conferir(g.vivo and g.vida == g.vida_max and g.visible, "guardião reaparece")
	g.free()
	heroi.free()

func _testar_graficos() -> void:
	conferir(Graficos.PERFIL_PADRAO == "Médio", "perfil gráfico padrão é Médio")
	conferir(Graficos.PERFIS.size() == 3 and Graficos.PERFIS.has("Baixo") and Graficos.PERFIS.has("Alto"), "perfis gráficos Baixo, Médio e Alto")
	conferir(not Graficos.PERFIS["Baixo"]["sombras"] and Graficos.PERFIS["Baixo"]["escala"] < 1.0, "perfil Baixo reduz sombras e escala 3D")
	conferir(Graficos.PERFIS["Alto"]["sombras"] and Graficos.PERFIS["Alto"]["escala"] > 1.0, "perfil Alto prioriza qualidade visual")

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
