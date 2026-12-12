# Missão 03 — relatório (12/12/2026)
## Feito
Alvo com vida e rótulo, ataque básico do herói (perseguir, ficar ao alcance e bater com intervalo), toque no alvo, regras de combate isoladas e testes novos (combate, alvo, ataque).
## Verificado localmente
Referências entre cenas e scripts, caminhos, ids de recursos e indentação conferidos por leitura.
## NÃO verificado
Godot não está instalado no ambiente de escrita: código e testes novos só são validados quando o workflow roda no GitHub. A sensação do toque no alvo (raio de 1,2 m) e o texto flutuante só se confirmam no APK.
## Como testar no celular
Instale o APK e toque no cilindro vermelho: o herói anda até ele e ataca, e o rótulo mostra a vida caindo de 20 em 20. Depois de derrotado, o alvo some e reaparece em 3 segundos. Tocar no chão cancela o ataque.
