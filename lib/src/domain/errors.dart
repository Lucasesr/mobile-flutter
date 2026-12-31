/// Falha de rede: o aparelho não alcançou o servidor. Sempre reenviável.
class NetworkException implements Exception {
  const NetworkException([this.message = 'sem conexão']);

  final String message;

  @override
  String toString() => 'NetworkException: $message';
}

/// Resposta de erro do servidor (RFC 9457). [code] vem de Problem.code.
class ApiException implements Exception {
  const ApiException({
    required this.status,
    required this.code,
    required this.title,
    this.detail,
  });

  final int status;
  final String code;
  final String title;
  final String? detail;

  bool get isUnauthorized => status == 401;
  bool get isServerError => status >= 500;
  bool get isRateLimited => status == 429;
  bool get isConflict => status == 409;

  @override
  String toString() => 'ApiException($status $code): $title';
}
