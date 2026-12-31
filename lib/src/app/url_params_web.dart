import 'package:web/web.dart' as web;

/// Valor resolvido pelo bootstrap.js: data-palette no html; idioma no atributo lang.
String? bootAttribute(String name) {
  final root = web.document.documentElement;
  if (root == null) return null;
  if (name == 'lang') {
    final lang = (root as web.HTMLElement).lang;
    return lang.isEmpty ? null : lang.split('-').first;
  }
  return root.getAttribute('data-$name');
}

/// Mantém o idioma do html igual ao do app: a faixa de links da web acompanha a troca feita dentro do app.
void setBootLang(String code) {
  final root = web.document.documentElement;
  if (root != null) (root as web.HTMLElement).lang = code;
}

/// Altura reservada no topo pela faixa de links (web). Dentro de iframe a faixa some e não há recuo.
double webLinkStripInset() {
  final root = web.document.documentElement;
  if (root == null || (root as web.HTMLElement).classList.contains('framed')) return 0;
  return 44;
}
