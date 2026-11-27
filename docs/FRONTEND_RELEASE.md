# DevSee v0.1 — lançamento do frontend

**22 de novembro de 2026 · Versão Flutter do aplicativo 0.1.0+1**

*See what devs build.*

A demonstração permite entrar sem credenciais, descobrir o projeto MyGarden, acompanhar as atualizações sobre Flutter e ESP32 e publicar um momento no feed. O conjunto inicial tem oito desenvolvedores, doze publicações e seis projetos. Para executar localmente, consulte o [README do aplicativo](../devsee_app/README.md).

## Telas e funcionalidades

| Área | O que experimentar |
| --- | --- |
| Splash e onboarding | Abertura com a marca oficial e três páginas que permitem avançar, voltar ou pular. |
| Login, cadastro e recuperação | Validações locais, visibilidade de senha e entrada direta no modo demonstrativo. |
| Home e detalhes da publicação | Feed Para você e Seguindo, fotos, código com destaque e cópia, curtidas, salvos, comentários e acesso ao autor ou projeto. |
| Explore e pesquisa | Projetos em alta, desenvolvedores, tecnologias, recomendações e categorias. A busca local combina texto e filtros e abre resultados. |
| Create Post | Prévia e publicação dos tipos Moment, Code, Project Update e Discussion. O novo post aparece no feed, na pesquisa e no perfil. |
| Projects e DevLogs | Listas de projetos próprios, seguidos e para descobrir. Detalhes, links demonstrativos, acompanhamento e timeline. Formulários de criação e edição de projeto e inclusão de DevLog. |
| Perfis e edição | Perfil próprio e de outros desenvolvedores, abas de publicações, projetos e apresentação, seguir e deixar de seguir e edição do perfil demonstrativo. |
| Notificações | Cinco tipos de atividade com leitura individual ou em lote. Cada notificação abre o perfil, a publicação, os comentários ou o projeto correspondente. |
| Configurações | Conta, aparência, notificações, privacidade, idioma e informações da DevSee. Inclui indicador de não lidas e prévias de bloqueio, denúncia e visibilidade. |

## Idiomas e identidade

Cada sessão começa em **English (en)**, inclusive em um sistema configurado em português. Em **Profile → Settings → Language**, a escolha de **Português (Brasil)** aplica `pt-BR` à tela atual e à navegação. O retorno ao inglês usa o mesmo seletor. A rota, o perfil, os posts e as demais alterações da sessão são mantidos.

O Flutter gera as localizações pelos catálogos ARB. Os catálogos têm as mesmas 283 mensagens e os mesmos tipos de parâmetros. Os controles, as validações, as mensagens vazias, a semântica, as datas e as contagens usam o idioma ativo. Nomes, marcas, código, slogan e conteúdo de autoria dos perfis mantêm a forma original. [Catálogos](../devsee_app/lib/l10n/)

Os três PNGs oficiais e suas cópias no aplicativo conferem com as assinaturas SHA-256 da especificação. Os ícones de inicialização foram dimensionados a partir do ícone quadrado original. A versão Web usa o nome DevSee e a cor navy também no manifesto e durante o carregamento. O tema aplica Sora aos títulos, Inter aos controles e ao corpo e JetBrains Mono ao código. [Tema e dimensões](../devsee_app/lib/app/theme/devsee_tokens.dart)

## Qualidade e cobertura

| Verificação | Resultado |
| --- | --- |
| Dependências e formatação | `flutter pub get` concluiu. `dart format lib test` formatou os fontes. |
| Análise | `flutter analyze --no-pub` passou sem apontamentos. |
| Testes Flutter | 80 testes aprovados. A suíte cobre modelos, operações de sessão, telas, validações, teclado, texto ampliado e retornos contextuais. |
| Responsividade | A jornada bilíngue passou em 360 × 800, 390 × 844, 768 × 1024, 1024 × 768 e 1440 × 900. Nas cinco larguras foi possível entrar, ler o DevLog de MyGarden, publicar nos dois idiomas e recuperar o conteúdo ao voltar ao feed. |
| Build Web | `flutter build web --no-pub --no-web-resources-cdn --no-wasm-dry-run` gerou a versão JavaScript em `build/web`, com o renderizador servido localmente. |
| Execução Web | A jornada instrumentada passou no Edge em modo headless. Entrou pela demonstração, abriu o DevLog, publicou nos dois idiomas e reencontrou o post após cada troca. |
| Revisão visual | Capturas dos widgets com as fontes do app mostraram Perfil a 360 px, Home a 390 px, Explore a 768 px, MyGarden a 1024 px e Configurações a 1440 px. Rótulos, controles, cards e colunas couberam na largura disponível. |
| Windows nativo | O teste de integração passou no executável de depuração. Percorreu entrada, Explore, MyGarden, DevLogs, publicação, perfil e troca de idioma nos dois sentidos. |
| Android | O APK de depuração do teste compilou. O emulador API 37 perdeu a conexão ADB durante a instalação e uma segunda inicialização encerrou antes do teste. A execução nativa em Android fica pendente. |

O [teste de regressão da jornada](../devsee_app/test/app/release_journey_test.dart) verifica a volta à mesma rota de perfil, a atualização dos rótulos e a preservação do texto publicado nos dois sentidos da troca de idioma. O [teste de Settings](../devsee_app/test/app/notifications_settings_test.dart) também cobre a tradução dos erros já visíveis em um formulário de denúncia aberto.

## Limitações e observações

- Uma nova sessão restaura os exemplos e o inglês. O usuário de demonstração, posts, comentários, preferências e relações vivem na memória do aplicativo.
- Os formulários validam exemplos localmente. A demonstração dispensa conta, senha pessoal, e-mails de recuperação, upload, servidor e notificações push. Bloqueio, denúncia e visibilidade representam escolhas locais, sem aplicação de políticas de moderação.
- A busca está disponível em Explore. A lupa da Home e o ícone de compartilhamento dos cards são elementos visuais. Os endereços demonstrativos de projetos e perfis podem ser consultados em diálogos.
- O compilador Web reportou o aviso de fonte `CupertinoIcons` durante a redução de ícones. O aplicativo usa Material Icons e o build terminou com sucesso. A verificação Web foi feita no alvo JavaScript.
- O caminho original contém acento em “Área de Trabalho”. O analisador foi executado por uma unidade temporária. Para os alvos nativos foi preciso copiar os mesmos fontes para um caminho sem acentos e usar o driver de integração do SDK nessa cópia.
- A janela local da DevSee abriu no Edge e o servidor entregou o manifesto, o JavaScript, o ícone e a fonte Sora. A ferramenta de inspeção manual encerrou o controle ao não conseguir identificar a URL da janela com confiança. A execução Web foi confirmada pelo teste de integração do Flutter no Edge. A tentativa pelo runner `flutter test --platform chrome` com Edge ficou no carregamento e foi interrompida. iOS, macOS, Linux e aparelho móvel físico ficaram fora da execução desta rodada.

## Preparação para um backend futuro

1. Manter IDs e relações de autoria, posts, projetos e DevLogs ao definir os contratos de leitura e escrita. Usar o repositório local e seus testes como referência para contagens, filtros e ordenação.
2. Introduzir uma implementação de repositório remoto mantendo o modo demonstrativo independente. Tratar carregamento, indisponibilidade, paginação e repetição de operações antes de ligar as telas ao serviço.
3. Definir no servidor identidade, autorização por recurso, política de visibilidade e tratamento de denúncias. Validar esses contratos separadamente dos controles demonstrativos.
4. Definir retenção e permissões de mídia, preferências e entrega de notificações. Testar erros e concorrência com dados de teste antes de conectar contas reais.
