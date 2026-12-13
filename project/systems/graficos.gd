extends RefCounted

const PERFIS := {
	"Baixo": {"sombras": false, "msaa": Viewport.MSAA_DISABLED, "escala": 0.8, "distancia_sombra": 25.0},
	"Médio": {"sombras": true, "msaa": Viewport.MSAA_2X, "escala": 1.0, "distancia_sombra": 40.0},
	"Alto": {"sombras": true, "msaa": Viewport.MSAA_4X, "escala": 1.1, "distancia_sombra": 60.0},
}
const CAMINHO_CONFIG := "user://config.cfg"
const PERFIL_PADRAO := "Médio"

static func carregar_perfil() -> String:
	var arquivo := ConfigFile.new()
	var erro := arquivo.load(CAMINHO_CONFIG)
	if erro == ERR_FILE_NOT_FOUND:
		return PERFIL_PADRAO
	if erro != OK:
		push_warning("Não foi possível ler o perfil gráfico salvo: %s" % error_string(erro))
		return PERFIL_PADRAO
	var perfil := String(arquivo.get_value("video", "perfil", PERFIL_PADRAO))
	if not PERFIS.has(perfil):
		push_warning("Perfil gráfico salvo inválido; usando o perfil Médio.")
		return PERFIL_PADRAO
	return perfil

static func salvar_perfil(perfil: String) -> void:
	if not PERFIS.has(perfil):
		push_error("Perfil gráfico desconhecido: %s" % perfil)
		return
	var arquivo := ConfigFile.new()
	var erro := arquivo.load(CAMINHO_CONFIG)
	if erro != OK and erro != ERR_FILE_NOT_FOUND:
		push_error("Não foi possível ler as configurações gráficas: %s" % error_string(erro))
		return
	arquivo.set_value("video", "perfil", perfil)
	erro = arquivo.save(CAMINHO_CONFIG)
	if erro != OK:
		push_error("Não foi possível salvar as configurações gráficas: %s" % error_string(erro))

static func aplicar(cena: Node, perfil: String) -> void:
	if not PERFIS.has(perfil):
		push_error("Perfil gráfico desconhecido: %s" % perfil)
		return
	var opcoes: Dictionary = PERFIS[perfil]
	var luz := cena.get_node_or_null("Luz") as DirectionalLight3D
	if luz != null:
		luz.shadow_enabled = opcoes["sombras"]
		luz.directional_shadow_max_distance = opcoes["distancia_sombra"]
	var viewport := cena.get_viewport()
	viewport.msaa_3d = opcoes["msaa"]
	viewport.scaling_3d_scale = opcoes["escala"]
