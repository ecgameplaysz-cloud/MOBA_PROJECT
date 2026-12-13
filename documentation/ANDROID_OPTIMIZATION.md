# Otimização Android

Medido em computador (Godot 4.7.2, Compatibility, 1280x720, renderização por software), partida recém-iniciada, quadro 400:

| | 0.6.0 (antes) | 0.7.0 |
|---|---|---|
| Chamadas de desenho | 677 | 353 |
| Primitivas | 500.857 | 204.340 |
| Objetos | 805 | 481 |

Durante partidas simuladas na 0.7.0, o pico observado foi de 571 chamadas, com muitos minions vivos.

## O que foi feito
- Vegetação, pedras, grama, flores e bandeiras em MultiMesh, divididos em fatias para o corte pela câmera.
- Removidos os véus transparentes (segunda passada) de árvores e minions; a cor agora vai no material.
- Sem sombra em grama, arbustos, plantas do rio, mata da borda e montanhas.
- Efeitos com CPUParticles3D, no máximo 24 ao mesmo tempo.

## Pendente
Não há medição de FPS, memória ou temperatura em celular real. Os minions (várias malhas animadas cada) são o próximo alvo se houver lentidão. Falta opção de qualidade baixa.
