/// Configuração de build: `--dart-define=API_MODE=mock|http` e `API_BASE=...`.
const String apiMode = String.fromEnvironment('API_MODE', defaultValue: 'mock');
const String apiBase =
    String.fromEnvironment('API_BASE', defaultValue: 'http://localhost:4720/api');
