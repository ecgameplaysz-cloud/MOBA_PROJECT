extends SceneTree

const Movimento = preload("res://systems/movimento.gd")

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
	_testar_heroi()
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
	conferir(no.has_node("Marcador"), "cena tem marcador de destino")
	conferir(no.get_script() != null and no.get_script().can_instantiate(), "script principal compila")
	no.free()

func _testar_scripts() -> void:
	for caminho in ["res://scripts/main.gd", "res://characters/heroi.gd", "res://systems/movimento.gd"]:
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
