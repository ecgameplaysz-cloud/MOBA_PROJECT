extends SceneTree

const Ondas = preload("res://systems/ondas.gd")

func _initialize() -> void:
	call_deferred("_capturar")

func _capturar() -> void:
	var diretorio := OS.get_environment("BRAVAK_CAPTURE_DIR")
	if diretorio.is_empty():
		push_error("Defina BRAVAK_CAPTURE_DIR para salvar as capturas.")
		quit(2)
		return
	var cena: Node3D = load("res://environments/main.tscn").instantiate()
	root.add_child(cena)
	await process_frame
	await process_frame
	var camera: Camera3D = cena.get_node("Camera")
	var heroi = cena.get_node("Heroi")
	var hud = cena.get_node("Hud")
	hud.visible = false
	cena.get_node("Boneco").visible = false
	heroi.configurar("guerreiro")
	heroi.visible = true
	await _testar_travessia_e_torre(heroi)
	heroi.position = Vector3(-5.0, 0.0, 96.0)
	root.size = Vector2i(1280, 1280)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 290.0
	camera.position = Vector3(0.0, 225.0, 0.0)
	camera.look_at(Vector3.ZERO, Vector3(0.0, 0.0, -1.0))
	await process_frame
	await process_frame
	_salvar("missao05_mapa.png", diretorio)
	root.size = Vector2i(1280, 720)
	DisplayServer.window_set_size(Vector2i(1280, 720))
	camera.projection = Camera3D.PROJECTION_PERSPECTIVE
	camera.fov = 70.0
	camera.position = heroi.position + Vector3(0.0, 30.0, 20.0)
	camera.look_at(heroi.position, Vector3.UP)
	hud.visible = true
	hud._ao_escolher("guerreiro")
	cena.get_node("Minions").criar_onda()
	await process_frame
	await process_frame
	await process_frame
	_salvar("missao05_gameplay.png", diretorio)
	heroi.visible = false
	hud.painel_status.visible = false
	hud.painel_controles.visible = false
	hud.painel_selecao.visible = true
	await process_frame
	await process_frame
	_salvar("missao05_hud.png", diretorio)
	quit()

func _testar_travessia_e_torre(heroi: CharacterBody3D) -> void:
	heroi.position = Vector3(-72.0, 0.0, -6.0)
	heroi.definir_direcao_joystick(Vector2(0.0, -1.0))
	await create_timer(2.0).timeout
	var atravessou := heroi.position.z > 0.0
	print(("PASSOU" if atravessou else "FALHOU"), " movimento atravessa o rio: z=%.2f" % heroi.position.z)
	if not atravessou:
		push_error("O herói não atravessou o rio pelo acesso da rota superior.")
		quit(1)
		return
	heroi.definir_direcao_joystick(Vector2.ZERO)
	var torre := Ondas.ponto_rota_distancia(-72.0, Ondas.comprimento_rota(-72.0) * 0.25)
	heroi.position = Vector3(torre.x, 0.0, torre.z - 7.0)
	await process_frame
	heroi.definir_direcao_joystick(Vector2(0.0, -1.0))
	await create_timer(2.0).timeout
	var bloqueou_torre := heroi.position.z < torre.z - 0.5
	print(("PASSOU" if bloqueou_torre else "FALHOU"), " colisão bloqueia a torre: z=%.2f" % heroi.position.z)
	if not bloqueou_torre:
		push_error("O herói atravessou a colisão física da torre.")
		quit(1)
	heroi.definir_direcao_joystick(Vector2.ZERO)

func _salvar(nome: String, diretorio: String) -> void:
	var imagem: Image = root.get_texture().get_image()
	var caminho := diretorio.path_join(nome)
	var erro := imagem.save_png(caminho)
	if erro != OK:
		push_error("Falha ao salvar %s: %s" % [caminho, erro])
	else:
		print("CAPTURA: %s (%dx%d)" % [caminho, imagem.get_width(), imagem.get_height()])
