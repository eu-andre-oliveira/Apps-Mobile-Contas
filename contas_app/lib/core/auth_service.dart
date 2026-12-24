import 'package:flutter/foundation.dart';
import 'package:msal_auth/msal_auth.dart';
import 'config.dart';

/// Login Microsoft (Entra ID) via MSAL. O MSAL guarda o refresh token no aparelho,
/// então o usuário só digita a senha na primeira vez.
class AuthService {
  SingleAccountPca? _pca;

  Future<SingleAccountPca> _client() async => _pca ??= await SingleAccountPca.create(
        clientId: AppConfig.clientId,
        androidConfig: AndroidConfig(
          configFilePath: 'assets/msal_config.json',
          redirectUri: kDebugMode ? AppConfig.debugRedirectUri : AppConfig.releaseRedirectUri,
        ),
        appleConfig: AppleConfig(authorityType: AuthorityType.aad, broker: Broker.safariBrowser),
      );

  /// Token sem abrir tela. Retorna null se não há sessão (precisa fazer login).
  Future<String?> silentToken() async {
    try {
      final pca = await _client();
      return (await pca.acquireTokenSilent(scopes: [AppConfig.apiScope])).accessToken;
    } on MsalException {
      return null;
    }
  }

  /// Abre a página de login da Microsoft.
  Future<String> interactiveToken() async {
    final pca = await _client();
    return (await pca.acquireToken(scopes: [AppConfig.apiScope])).accessToken;
  }

  Future<void> signOut() async {
    try {
      await (await _client()).signOut();
    } on MsalException {/* já estava deslogado */}
  }
}
