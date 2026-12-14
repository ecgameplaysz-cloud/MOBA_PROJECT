# BRAVAK — Missão 05.1

**Branch:** `feature/bravak-mobile-optimization`
**Commit usado na exportação:** `4c68bd689cc7b096dbf203502105365961e04606`
**Base Missão 04 preservada:** `01bd5256c2399341471034752c0ea506260aff59`

## GitHub e workflow

A branch existe no remoto. Antes das alterações deste relatório, o worktree estava limpo e a Missão 05, suas capturas e o preset Android estavam commitados. A branch `feature/bravak-map-rework` e `main` não foram modificadas.

Alterações em `.github/workflows/android.yml`:

- Mantido Godot 4.7.2 e download verificado por SHA-512 do binário e dos templates de exportação correspondentes.
- Configurados JDK 17 e Android SDK com `platform-tools`, `platforms;android-35` e `build-tools;35.0.1`.
- Adicionado disparo por push na branch de otimização e mantido `workflow_dispatch`.
- Reduzida a permissão do workflow para `contents: read`; removido o passo legado que extraía ZIPs e fazia `git push` durante a execução.
- Alterado o destino para `build/bravak-debug.apk`.
- Adicionadas verificações do arquivo não vazio, package/versão via `aapt`, bibliotecas ARMv7 e ARM64 via conteúdo do APK e assinatura `Android Debug` via `apksigner`.
- Publicado o arquivo como artefato `bravak-debug-apk`, com retenção de 7 dias e falha explícita se não houver arquivo.
- Atualizadas as actions para `actions/checkout@v7`, `actions/setup-java@v6` e `actions/upload-artifact@v7`.

O evento automático de push `49186972171` terminou como `action_required`, sem jobs nem logs disponíveis. O workflow foi iniciado explicitamente com `workflow_dispatch` na mesma branch e concluiu com sucesso:

- **Run:** [49186994005](https://github.com/ecgameplaysz-cloud/MOBA_PROJECT/actions/runs/49186994005)
- **Conclusão:** `success`; todos os passos, incluindo import/teste, exportação e upload, passaram.
- A suíte Godot terminou com `RESULTADO: 0 falha(s)`.
- O log não apresenta avisos de depreciação Node.js das actions atualizadas.

## APK e verificações

- **Caminho baixado:** `build/bravak-debug.apk`
- **Tamanho:** 66.969.416 bytes (cerca de 63,9 MiB)
- **SHA-256 do APK:** `a95c09b7de540bfd8a17e1e01f0772aec13910838dcd167014c9b79448117a35`
- `file` identificou um pacote APK e `unzip -t` terminou sem erros; o APK contém bibliotecas `armeabi-v7a` e `arm64-v8a`.
- No runner do Actions, `aapt` confirmou `com.bravak.game`, `versionCode=9`, `versionName=0.9.0`; `apksigner` verificou as assinaturas v2/v3 e o certificado `CN=Android Debug, O=Android, C=US`.
- O artefato final foi baixado do run e conferido localmente quanto a tipo, integridade ZIP, ABIs e hash. As ferramentas locais `aapt` e `apksigner` não estão instaladas; as verificações de package e certificado foram executadas no runner antes do upload. **Artefato:** [bravak-debug-apk](https://github.com/ecgameplaysz-cloud/MOBA_PROJECT/actions/runs/49186994005/artifacts/16706617568) — 66.318.977 bytes compactados; disponível até 21/12/2026.

## Problemas restantes

- O disparo automático de push requer ação e não expõe log; o disparo manual funcionou. Pode ser necessário revisar a política de aprovação de workflows do repositório se os próximos pushes também não iniciarem jobs.
- O APK foi validado por metadados, conteúdo e assinatura no runner, não instalado nem executado em um dispositivo Android. Não há alegação de teste em celular.
