extends Node3D

## Cena de verificação da infraestrutura: confirma que o APK abre e mostra a versão.
func _ready() -> void:
	$Versao.text = "MOBA_PROJECT %s - infraestrutura" % ProjectSettings.get_setting("application/config/version")
