# DevSee v0.1

*See what devs build.*

Frontend Flutter de uma comunidade de desenvolvedores e makers. Entre com o perfil fictício de Lia Torres para explorar projetos, ler DevLogs e publicar no feed. Os exemplos e as alterações ficam em memória enquanto o aplicativo está aberto.

## Executar

Na pasta `devsee_app`, com o Flutter instalado, execute os comandos abaixo. O ambiente de referência usa Flutter 3.47.9 e Dart 3.13.7.

```sh
flutter pub get
flutter run -d web-server --no-web-resources-cdn --web-hostname=127.0.0.1 --web-port=8655
```

Abra [a demonstração local](http://127.0.0.1:8655). Conclua ou pule o onboarding e selecione **Continue in Demo Mode**. Os campos de e-mail e senha podem ficar vazios.

## Experimentar o frontend

1. Em **Explore**, abra **MyGarden** e selecione **View DevLogs** para ler a timeline.
2. Em **Create**, escreva um **Moment** e selecione **Publish**. A publicação aparece no feed e no perfil.
3. Em **Profile → Settings → Language**, escolha **Português (Brasil)**. Volte ao feed para ver a publicação na mesma sessão. Para retornar ao inglês, escolha **English** em **Configurações → Idioma**.

Cada nova sessão começa em inglês e restaura os dados de exemplo. A navegação usa barra inferior abaixo de 600 px, trilho lateral entre 600 e 1023 px e barra lateral expandida a partir de 1024 px.

## Verificar

```sh
dart format --output=none --set-exit-if-changed lib test
flutter analyze
flutter test
flutter build web --no-web-resources-cdn
```

O build estático é gerado em `build/web`. Os catálogos ficam em `lib/l10n`. Após alterar um ARB, execute `flutter gen-l10n`.

O [relatório de lançamento](../docs/FRONTEND_RELEASE.md) reúne funcionalidades, plataformas verificadas e limitações.
