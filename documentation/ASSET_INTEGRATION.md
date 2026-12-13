# Integração

| Recurso | Onde aparece | Código |
|---|---|---|
| Heróis animados | escolha do herói | `characters/modelo_heroi.gd`, `heroi.gd` |
| Minions | lanes | `characters/minion.gd` |
| Guardião (monstro neutro) | um em cada metade da selva | `characters/guardiao.gd` |
| Torres, nexos, cristais | posições já existentes | `characters/estrutura.gd`, `environments/cristal.gd` |
| Árvores, arbustos, pedras, plantas do rio, montanhas, bandeiras | mapa | `environments/mapa.gd`, `systems/instancias.gd` |
| Flecha, fogo, energia, impactos, explosões | ataques e destruição | `systems/efeitos.gd` |
| Vitrine | `environments/demonstracao.tscn` | `demonstracao.gd` |

Pastas: mantidas as que já existiam (`herois`, `minions`, `cenario`, `texturas`); novas: `monstros`, `natureza`, `efeitos`, `licencas`.

## Mudanças de jogo (pequenas)
- Guardião: 300 de vida, 20 de dano. Só ataca depois de apanhar; desiste se o herói se afastar 7 m do acampamento; volta 30 s depois de morrer. Minions e torres o ignoram.
- Herói nasce ao lado do nexo (antes ficava escondido atrás do castelo).
- Castelo do nexo menor (escala 2.1 para 1.35). Raio e altura de toque não mudaram.
- Efeitos são só visuais: o dano continua imediato.

## Baixar os assets de novo
`python3 tools/baixar_assets.py` (commits fixos; não sobrescreve arquivo diferente).
Para o Godot importar depois: abrir o projeto ou `godot --headless --path project --import`.
