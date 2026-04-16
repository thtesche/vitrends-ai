# Shell Configuration

Falls du `dart`, `flutter` oder andere installierte CLI-Tools über `run_command` ausführst, nutze immer eine interaktive Shell mit `zsh -ic "..."`, damit der `PATH` aus der `.zshrc` (z.B. Homebrew) korrekt geladen wird.

Beispiel:
`zsh -ic "dart analyze test/core/services/ai_service_test.dart"`
