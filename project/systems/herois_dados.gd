extends RefCounted

## Perfil de cada herói: números de jogo e cor principal do modelo.

const ORDEM := ["guerreiro", "arqueiro", "mago"]

const HEROIS := {
	"guerreiro": {
		"nome": "Guerreiro",
		"vida": 700,
		"velocidade": 5.5,
		"dano": 35,
		"alcance": 2.0,
		"intervalo": 0.9,
		"cor": Color(0.2, 0.45, 1.0),
		"descricao": "Tanque corpo a corpo: aguenta muito dano.",
		"habilidade": {
			"nome": "Golpe de Cristal",
			"descricao": "Causa dano em um inimigo próximo.",
			"dano": 55,
			"alcance": 3.0,
			"tempo_recarga": 8.0,
		},
	},
	"arqueiro": {
		"nome": "Arqueiro",
		"vida": 450,
		"velocidade": 6.5,
		"dano": 28,
		"alcance": 7.0,
		"intervalo": 0.7,
		"cor": Color(0.2, 0.7, 0.3),
		"descricao": "Ataca de longe, rápido e frágil.",
		"habilidade": {
			"nome": "Flecha Perfurante",
			"descricao": "Dispara uma flecha potente a distância.",
			"dano": 65,
			"alcance": 9.0,
			"tempo_recarga": 7.0,
		},
	},
	"mago": {
		"nome": "Mago",
		"vida": 400,
		"velocidade": 6.0,
		"dano": 45,
		"alcance": 6.0,
		"intervalo": 1.2,
		"cor": Color(0.6, 0.3, 0.9),
		"descricao": "Dano alto à distância, ataques lentos.",
		"habilidade": {
			"nome": "Orbe Solar",
			"descricao": "Lança uma esfera luminosa contra o inimigo próximo.",
			"dano": 80,
			"alcance": 8.0,
			"tempo_recarga": 10.0,
		},
	},
}

static func obter(id: String) -> Dictionary:
	return HEROIS[id]

## Texto curto com os números do herói, para a tela de escolha.
static func resumo(id: String) -> String:
	var d: Dictionary = HEROIS[id]
	return "Vida %d | Velocidade %.1f | Dano %d | Alcance %.1f\n%s" % [d["vida"], d["velocidade"], d["dano"], d["alcance"], d["descricao"]]
