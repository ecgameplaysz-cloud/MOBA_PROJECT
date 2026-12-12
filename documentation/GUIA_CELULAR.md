# Acompanhar pelo celular
No Chrome do Android (se faltar botão, ative "Site para computador").

- **Gerar APK:** Actions → android → Run workflow. Também roda sozinho quando algo muda em `project/`.
- **Resultado:** verde = testes passaram e o APK foi gerado. Vermelho = abra a execução e mande um print do erro.
- **Instalar:** na execução, em Artifacts, baixe `moba-apk`, extraia no app de arquivos e toque em `moba.apk`. O Android pedirá para permitir instalar desta fonte; a decisão é sua e você pode desativar depois.
- **Histórico:** aba Code → Commits. Mudanças resumidas em CHANGELOG.md.
- **Custo:** cota gratuita de repositório privado (dividida com seus outros repositórios). O APK fica 7 dias.
