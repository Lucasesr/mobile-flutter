/// Fora da web não há URL nem elemento html: retorna nulo e o app usa os padrões.
String? bootAttribute(String name) => null;

/// Fora da web não há elemento html para atualizar.
void setBootLang(String code) {}

/// Fora da web não há faixa de links.
double webLinkStripInset() => 0;
