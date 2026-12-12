extends SceneTree

var falhas := 0

func conferir(condicao: bool, nome: String) -> void:
	print(("PASSOU " if condicao else "FALHOU ") + nome)
	if not condicao:
		falhas += 1

func _initialize() -> void:
	var cena: PackedScene = load("res://environments/main.tscn")
	conferir(cena != null, "cena principal carrega")
	if cena != null:
		var no := cena.instantiate()
		conferir(no is Node3D, "cena principal é 3D")
		conferir(no.has_node("Camera"), "cena tem câmera")
		conferir(no.get_script() != null and no.get_script().can_instantiate(), "script principal compila")
		no.free()
	conferir(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false), "compressão Android ativa")
	print("RESULTADO: %d falha(s)" % falhas)
	quit(1 if falhas > 0 else 0)
