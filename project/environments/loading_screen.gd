extends Control

const CENA_MENU := "res://environments/main.tscn"
const IMAGEM_OFICIAL := "res://assets/interface/bravak_loading.png"

@onready var arte: TextureRect = $Arte
@onready var aviso_arte: Label = $AvisoArte
@onready var progresso: ProgressBar = $Progresso

var _transicionando := false

func _ready() -> void:
	if ResourceLoader.exists(IMAGEM_OFICIAL):
		arte.texture = load(IMAGEM_OFICIAL) as Texture2D
		arte.visible = arte.texture != null
		if arte.texture == null:
			push_error("A imagem oficial existe, mas não pôde ser carregada: %s" % IMAGEM_OFICIAL)
			aviso_arte.text = "BRAVAK\nNão foi possível carregar:\nproject/assets/interface/bravak_loading.png"
			aviso_arte.visible = true
		else:
			aviso_arte.visible = false
	else:
		aviso_arte.text = "BRAVAK\nImagem oficial ausente:\nproject/assets/interface/bravak_loading.png"
		aviso_arte.visible = true
	var erro := ResourceLoader.load_threaded_request(CENA_MENU)
	if erro != OK:
		push_error("Não foi possível iniciar o carregamento de %s: %s" % [CENA_MENU, error_string(erro)])
		set_process(false)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, 0.35)

func _process(_delta: float) -> void:
	var porcentagem: Array = []
	var status := ResourceLoader.load_threaded_get_status(CENA_MENU, porcentagem)
	if not porcentagem.is_empty():
		progresso.value = float(porcentagem[0]) * 100.0
	match status:
		ResourceLoader.THREAD_LOAD_LOADED:
			if not _transicionando:
				_transicionando = true
				set_process(false)
				var transicao := create_tween()
				transicao.tween_property(self, "modulate:a", 0.0, 0.35)
				transicao.tween_callback(_abrir_menu)
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			push_error("Falha ao carregar a cena principal: %s" % CENA_MENU)
			set_process(false)

func _abrir_menu() -> void:
	var cena := ResourceLoader.load_threaded_get(CENA_MENU) as PackedScene
	if cena == null:
		push_error("A cena principal carregada não é uma PackedScene: %s" % CENA_MENU)
		return
	var erro := get_tree().change_scene_to_packed(cena)
	if erro != OK:
		push_error("Não foi possível abrir a cena principal: %s" % error_string(erro))
