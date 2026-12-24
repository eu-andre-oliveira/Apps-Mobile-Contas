/// Configuração do app. A URL da API pode ser trocada no build:
///   flutter run --dart-define=API_URL=https://api.seudominio.com
class AppConfig {
  static const clientId = 'b3e432c0-a4b5-47ea-bda7-8dccb40c04b3'; // Contas Mobile
  static const apiScope = 'api://bedc5a33-fe09-4aae-85a4-5a3b180f8b8c/acesso'; // Contas API
  static const apiUrl = String.fromEnvironment('API_URL', defaultValue: 'http://10.0.2.2:5000');

  // Redirect URIs registrados no Azure (Authentication > Android). Hash = SHA1 da chave de assinatura.
  static const debugRedirectUri = 'msauth://app.contas.mobile/dGFCQRsrX20vyg4GMz044WbPXHI%3D';
  static const releaseRedirectUri = String.fromEnvironment('RELEASE_REDIRECT_URI', defaultValue: '');
}
