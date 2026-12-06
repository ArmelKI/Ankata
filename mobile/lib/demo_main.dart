import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import 'config/app_theme.dart';
import 'demo/demo_api.dart';
import 'l10n/app_localizations.dart';
import 'providers/app_providers.dart';
import 'screens/trips/trip_search_results_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SemanticsBinding.instance.ensureSemantics();
  GoogleFonts.config.allowRuntimeFetching = false;
  final gateway = createDemoApi();
  runApp(ProviderScope(
    overrides: [apiServiceProvider.overrideWithValue(gateway)],
    child: const DemoAnkata(),
  ));
}

class DemoAnkata extends StatefulWidget {
  const DemoAnkata({super.key});

  @override
  State<DemoAnkata> createState() => _DemoAnkataState();
}

class _DemoAnkataState extends State<DemoAnkata> {
  late final _router = GoRouter(
    routes: [
      GoRoute(path: '/', redirect: (_, __) => '/home'),
      GoRoute(path: '/home', builder: (_, __) => const _DemoHome()),
      GoRoute(
        path: '/trips',
        builder: (context, state) {
          final reversed = state.uri.queryParameters['sens'] == 'retour';
          return TripSearchResultsScreen(
            originCity: reversed ? demoDestination : demoOrigin,
            destinationCity: reversed ? demoOrigin : demoDestination,
            departureDate: DateFormat('yyyy-MM-dd')
                .format(DateTime.now().add(const Duration(days: 1))),
          );
        },
      ),
      GoRoute(
        path: '/passenger-info',
        redirect: (_, state) => state.extra == null ? '/home' : null,
        builder: (context, state) {
          final selection = state.extra as Map<String, dynamic>;
          final trip = selection['trip'] as Map<String, dynamic>;
          return _DemoReceipt(trip: trip);
        },
      ),
    ],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Ankata · Démonstration',
      routerConfig: _router,
      theme: AppTheme.lightTheme(),
      locale: const Locale('fr'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      debugShowCheckedModeBanner: false,
      builder: (context, child) => Column(
        children: [
          Material(
            color: Theme.of(context).colorScheme.primaryContainer,
            child: const SafeArea(
              bottom: false,
              child: Padding(
                padding: EdgeInsets.all(9),
                child: Text('Démonstration · Trajets et tarifs fictifs',
                    textAlign: TextAlign.center),
              ),
            ),
          ),
          Expanded(child: child ?? const SizedBox.shrink()),
        ],
      ),
    );
  }
}

class _DemoHome extends StatefulWidget {
  const _DemoHome();

  @override
  State<_DemoHome> createState() => _DemoHomeState();
}

class _DemoHomeState extends State<_DemoHome> {
  bool _return = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ankata')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Choisir un trajet',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text('Comparez deux départs et générez un récapitulatif '
                    'd’essai. Le service fonctionne avec des compagnies fictives.'),
                const SizedBox(height: 20),
                SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(value: false, label: Text('Vers Bobo')),
                    ButtonSegment(value: true, label: Text('Vers Ouaga')),
                  ],
                  selected: {_return},
                  onSelectionChanged: (value) => setState(() {
                    _return = value.single;
                  }),
                ),
                const SizedBox(height: 15),
                Text(_return
                    ? '$demoDestination → $demoOrigin'
                    : '$demoOrigin → $demoDestination'),
                const SizedBox(height: 10),
                FilledButton(
                  onPressed: () =>
                      context.push(_return ? '/trips?sens=retour' : '/trips'),
                  child: const Text('Voir les départs'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _DemoReceipt extends StatelessWidget {
  final Map<String, dynamic> trip;
  const _DemoReceipt({required this.trip});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Récapitulatif')),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text('Sélection de démonstration',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                Text('${trip['from']} → ${trip['to']}'),
                Text('${trip['company']} · ${trip['departure']}'),
                Text('${trip['price']} FCFA fictifs'),
                const SizedBox(height: 16),
                const Text('Aucun billet ni paiement n’a été créé.'),
                const SizedBox(height: 15),
                FilledButton(
                  onPressed: () => context.go('/home'),
                  child: const Text('Essayer un autre trajet'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
