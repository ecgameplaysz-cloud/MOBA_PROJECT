extends SceneTree

const Movimento = preload("res://systems/movimento.gd")
const Combate = preload("res://systems/combate.gd")

var falhas := 0

func conferir(condicao: bool, nome: String) -> void:
	print(("PASSOU " if condicao else "FALHOU ") + nome)
	if not condicao:
		falhas += 1

func aprox(a: float, b: float) -> bool:
	return absf(a - b) < 0.001

func _initialize() -> void:
	_testar_cena_principal()
	_testar_scripts()
	_testar_movimento()
	_testar_combate()
	_testar_heroi()
	_testar_alvo()
	_testar_ataque()
	conferir(bool(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false)), "compressão Android ativa")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)

func _testar_cena_principal() -> void:
	var cena: PackedScene = load("res://environments/main.tscn")
	conferir(cena != null, "cena principal carrega")
	if cena == null:
		return
	var no := cena.instantiate()
	conferir(no is Node3D, "cena principal é 3D")
	conferir(no.has_node("Camera"), "cena tem câmera")
	conferir(no.has_node("Heroi"), "cena tem herói")
	conferir(no.has_node("Alvo"), "cena tem alvo")
	conferir(no.has_node("Marcador"), "cena tem marcador de destino")
	conferir(no.get_script() != null and no.get_script().can_instantiate(), "script principal compila")
	no.free()

func _testar_scripts() -> void:
	for caminho in ["res://scripts/main.gd", "res://characters/heroi.gd", "res://characters/alvo.gd", "res://systems/movimento.gd", "res://systems/combate.gd"]:
		var codigo: Script = load(caminho)
		conferir(codigo != null and codigo.can_instantiate(), "compila " + caminho)

func _testar_movimento() -> void:
	var passo: Vector3 = Movimento.proximo_passo(Vector3.ZERO, Vector3(10, 0, 0), 6.0, 0.5)
	conferir(aprox(passo.x, 3.0), "passo = velocidade x tempo")
	var chegada: Vector3 = Movimento.proximo_passo(Vector3.ZERO, Vector3(2, 0, 0), 6.0, 0.5)
	conferir(aprox(chegada.x, 2.0), "passo não ultrapassa o alvo")
	var limitado: Vector3 = Movimento.limitar_ao_mapa(Vector3(50, 1, -50))
	conferir(aprox(limitado.x, 9.5) and aprox(limitado.z, -9.5) and aprox(limitado.y, 1.0), "limita ao mapa")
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

## O herói é testado fora da árvore da cena (usa posição local), chamando o passo de física à mão.
func _testar_heroi() -> void:
	var cena: PackedScene = load("res://characters/heroi.tscn")
	conferir(cena != null, "herói carrega")
	if cena == null:
		return
	var heroi = cena.instantiate()
	heroi.position = Vector3(0, 0.9, 0)
	conferir(not heroi.movendo, "herói começa parado")
	heroi.mover_para(Vector3(3, 0, 0))
	conferir(heroi.movendo, "herói anda depois de mover_para")
	heroi._physics_process(0.25)
	conferir(aprox(heroi.position.x, 1.5), "herói anda velocidade x tempo")
	conferir(aprox(heroi.position.y, 0.9), "herói mantém a altura")
	heroi._physics_process(1.0)
	conferir(aprox(heroi.position.x, 3.0), "herói para exatamente no alvo")
	conferir(not heroi.movendo, "herói para ao chegar")
	heroi.mover_para(Vector3(50, 0, -50))
	conferir(aprox(heroi.alvo.x, 9.5) and aprox(heroi.alvo.z, -9.5), "alvo fora do mapa é limitado")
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
	conferir(alvo.get_node("Rotulo").text == "Alvo 70/100", "rótulo mostra a vida")
	alvo.receber_dano(500)
	conferir(alvo.vida == 0 and not alvo.vivo, "alvo morre com vida zero")
	conferir(not alvo.visible, "alvo morto some")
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

	# Alvo ao alcance: ataca de imediato e depois respeita o intervalo.
	var heroi = cena_heroi.instantiate()
	var alvo = cena_alvo.instantiate()
	heroi.position = Vector3(0, 0.9, 0)
	alvo.position = Vector3(1.5, 0, 0)
	heroi.atacar(alvo)
	conferir(heroi.inimigo == alvo, "herói escolhe o alvo")
	heroi._physics_process(0.1)
	conferir(alvo.vida == 80, "primeiro ataque causa 20 de dano")
	heroi._physics_process(0.1)
	conferir(alvo.vida == 80, "herói espera o intervalo entre ataques")
	heroi._physics_process(0.8)
	conferir(alvo.vida == 60, "segundo ataque depois do intervalo")
	conferir(aprox(heroi.position.x, 0.0), "herói não anda quando já está ao alcance")
	heroi._physics_process(0.8)
	heroi._physics_process(0.8)
	heroi._physics_process(0.8)
	conferir(alvo.vida == 0 and not alvo.vivo, "herói derrota o alvo")
	heroi._physics_process(0.8)
	conferir(heroi.inimigo == null, "herói solta o alvo derrotado")
	heroi.atacar(alvo)
	conferir(heroi.inimigo == null, "herói não ataca alvo derrotado")
	heroi.free()
	alvo.free()

	# Alvo longe: o herói persegue e só ataca quando chega ao alcance.
	var heroi2 = cena_heroi.instantiate()
	var alvo2 = cena_alvo.instantiate()
	heroi2.position = Vector3(0, 0.9, 0)
	alvo2.position = Vector3(7, 0, 0)
	heroi2.atacar(alvo2)
	heroi2._physics_process(0.5)
	conferir(aprox(heroi2.position.x, 3.0) and alvo2.vida == 100, "herói persegue o alvo longe")
	heroi2._physics_process(0.5)
	conferir(aprox(heroi2.position.x, 6.0) and alvo2.vida == 100, "herói continua perseguindo")
	heroi2._physics_process(0.1)
	conferir(alvo2.vida == 80, "herói ataca ao chegar ao alcance")

	# Mandar andar cancela o ataque.
	heroi2.mover_para(Vector3(0, 0, 0))
	conferir(heroi2.inimigo == null and heroi2.movendo, "mover cancela o ataque")
	heroi2.free()
	alvo2.free()
