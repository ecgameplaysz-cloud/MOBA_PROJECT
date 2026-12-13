# Missão Arte e Mundo — relatório (13/12/2026)

Base: branch `visual-3d` (0.6.0, ainda fora da `main`). O PR traz as duas etapas.

## Concluído
Heróis (guerreiro, arqueiro, mago), monstros, torres e fortalezas, vegetação, rochas e montanhas, água (shader próprio), animações (parado, andar, correr, atacar, conjurar, morrer), efeitos (flecha, fogo, energia, impacto, explosão).

## Parcial ou pendente
- Terreno: texturas próprias, sem materiais PBR (mapas de normal e rugosidade).
- Monstros: só esqueletos. Sem golem, lobos ou criaturas grandes.
- Heróis: sem assassino e tanque dedicado (o pack tem um Bárbaro, ainda não usado).
- Efeitos: sem gelo e raios. Animação de reação a golpe não ligada.
- Sem cachoeiras nem efeitos sonoros.

## Testes
- `tests/run_tests.gd`: 0 falhas (inclui guardião, integridade SHA-256 do inventário e animações).
- Partida simulada até a vitória sem erros de script.
- Capturas reais em `documentation/evidencias/`.

## Não verificado
Aparência, toque e desempenho em celular real.
