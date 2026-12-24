import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'data/providers.dart';
import 'ui/home_page.dart';
import 'ui/login_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  runApp(const ProviderScope(child: ContasApp()));
}

class ContasApp extends StatelessWidget {
  const ContasApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Contas',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.teal, useMaterial3: true),
        locale: const Locale('pt', 'BR'),
        supportedLocales: const [Locale('pt', 'BR')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        home: const _Raiz(),
      );
}

class _Raiz extends ConsumerWidget {
  const _Raiz();

  @override
  Widget build(BuildContext context, WidgetRef ref) => switch (ref.watch(sessaoProvider)) {
        Sessao.carregando => const Scaffold(body: Center(child: CircularProgressIndicator())),
        Sessao.deslogado => const LoginPage(),
        Sessao.logado => const HomePage(),
      };
}
