# BRAVAK — Missão 05

**Data:** 14/12/2026
**Base validada:** `feature/bravak-map-rework` — `01bd5256c2399341471034752c0ea506260aff59`
**Branch de trabalho:** `feature/bravak-mobile-optimization`

## Auditoria inicial

O trabalho foi iniciado no commit validado da Missão 04. O projeto usa Godot 4.7.2, renderer Compatibility/GL Compatibility e já agrupava vegetação estática em `MultiMesh`. A cena principal contém 81 malhas, 44 materiais únicos e 8 texturas referenciadas; o projeto tem 2 shaders próprios. O mapa constrói 7.630 instâncias MultiMesh; a geração visa 1.000 árvores, até 650 arbustos e até 5.200 tufos/flores. Elementos decorativos não recebem colisões individuais.

Os cinco modelos GLB principais somam cerca de 20,5 MB como arquivos-fonte. A compressão de texturas ETC2/ASTC já estava habilitada; pico de RAM/VRAM durante uma partida não é mensurável neste ambiente sem dispositivo-alvo.

Medição de referência da cena principal no Godot 4.7.2, renderer Compatibility via Mesa llvmpipe:

| Métrica por quadro | Estado inicial | Estado final |
|---|---:|---:|
| Chamadas de desenho | 246 | 225 |
| Objetos renderizados | 504 | 483 |
| Primitivas | 135.117 | 123.404 |
| Instâncias MultiMesh do mapa | 7.630 | 7.630 |

As medições são uma amostra de renderização em software no computador, não são FPS nem previsão de desempenho em celular.

## Problemas identificados e corrigidos

- HUD com coordenadas fixas em 1920 × 1080: controles podiam sair da área útil em resoluções e proporções menores; layout agora usa âncoras, escala do viewport e insets seguros Android.
- Sombra direcional de 2048 px/160 m e câmera sem limite de distância: custo e alcance superiores ao necessário para esta arena; reduzidos sem remover sombras.
- Shader do terreno fazia cinco leituras de textura por fragmento; agora faz três usando amostras compartilhadas.
- Nome, identificador e ícone de exportação eram genéricos/incompletos; substituídos por configuração e identidade BRAVAK.
- Atualizações contínuas do HUD reatribuíam valores iguais; setters agora evitam operações redundantes.

## Alterações

- Preservados o terreno de 240 × 240, as três rotas e conexões, as duas selvas, o rio, as três pontes, os 12 torres, os dois nexos, colisões, minions e guardiões.
- Reduzidos o limite de sombra direcional de 160 m para 120 m e sua resolução de 2048 para 1024; o alcance da câmera foi limitado a 320 m para cortar objetos fora da arena.
- Otimizado o shader do terreno: de cinco para três amostras de textura por fragmento, reutilizando amostras já carregadas.
- Mantida a quantidade de instâncias MultiMesh; a redução de renderização não removeu vegetação nem elementos de jogo.
- HUD agora ancora joystick e habilidade nos cantos inferiores, redimensiona-se conforme o viewport e aplica margens seguras reportadas pelo Android. Atualizações de texto e barras só alteram controles quando o valor visível muda.
- Suavização da câmera passou a usar interpolação independente da taxa de quadros.
- Configurados nome BRAVAK, versão 0.9.0, identificador `com.bravak.game`, orientação horizontal, renderer Compatibility e nenhuma permissão de rede desnecessária.
- Criados ícones próprios PNG para ícone principal, legado e launcher adaptativo (fundo, primeiro plano e monocromático); nenhum asset externo novo foi adicionado.

## Arquivos modificados

- `project/project.godot`, `project/export_presets.cfg`
- `project/environments/chao.gdshader`, `project/environments/main.tscn`
- `project/interface/hud.gd`, `project/scripts/main.gd`
- `project/tests/run_tests.gd`, `project/tests/capture_map.gd` e `project/tests/capture_map.gd.uid`
- `project/assets/bravak_icon*` (fontes vetoriais, PNGs exportados e metadados `.import`)
- `documentation/MISSAO_05_RELATORIO.md`
- `documentation/evidencias/missao05_mapa.png`, `missao05_gameplay.png`, `missao05_hud.png`

## Testes e evidências

- Godot `4.7.2.stable.official.ed1daf0bf`: importação de recursos concluída; suíte `res://tests/run_tests.gd`: **0 falhas**, sem erros/avisos de script.
- Cobertura existente e executada: cena principal, compilação de scripts, herói, HUD, minions e ondas, percursos das três rotas, três pontes, 14 estruturas, colisões de torres/nexos, duas selvas e integridade/animações dos assets.
- Captura automatizada em 1280 × 720: atravessia do rio e bloqueio de torre passaram. O layout também foi verificado por teste em 1280 × 720 e proporção ampla 2340 × 1080.
- PNGs reais renderizados pelo jogo e conferidos:
  - `documentation/evidencias/missao05_mapa.png` (1280 × 1280)
  - `documentation/evidencias/missao05_gameplay.png` (1280 × 720)
  - `documentation/evidencias/missao05_hud.png` (1280 × 720)
- A captura gráfica em Xvfb emitiu avisos de V-Sync não suportado e de áudio sem dispositivo (fallback para driver mudo); não houve erro de script. Esses avisos são do ambiente de execução.

## Android e APK

Os arquivos de projeto e preset de exportação estão preparados. O preset define arquiteturas ARMv7 e ARM64, modo imersivo, ícones e o nome/identificador corretos.

**APK não gerado.** A exportação foi tentada, mas o ambiente não tem templates Android do Godot nem Android SDK configurado: faltam `platform-tools/adb` e `build-tools/apksigner`. O ambiente tem Java 27, não JDK 17; `sdkmanager` não está instalado, e o host oficial `dl.google.com` não resolve DNS nesta sessão. A exportação terminou com os erros de configuração esperados; nenhum APK foi criado.

Para gerar o APK de depuração em um ambiente Android configurado:

1. Instale Godot 4.7.2 e seus templates de exportação correspondentes; instale JDK 17.
2. No Android SDK Manager, instale `platform-tools`, `platforms;android-35` e `build-tools;35.0.1`.
3. Configure em **Editor Settings → Export → Android** os caminhos do JDK e Android SDK. No Linux, os templates devem estar em `~/.local/share/godot/export_templates/4.7.2.stable/`.
4. Na raiz do repositório, execute `mkdir -p build && godot --headless --path project --export-debug Android build/bravak.apk`. O preset usa assinatura de depuração; não use esse APK para publicação de produção.

O workflow `.github/workflows/android.yml` já contém os mesmos requisitos de SDK e a versão do Godot para executar a exportação em runner GitHub Actions.

## Limitações restantes

Não houve execução em dispositivo Android; portanto, FPS, memória, temperatura, resposta tátil, consumo e qualidade de imagem em GPU móvel permanecem não medidos. A redução nas chamadas/objetos/primitivas é comprovada apenas para a cena e renderer de software usados acima. A exportação APK depende do SDK e templates ausentes neste ambiente.
