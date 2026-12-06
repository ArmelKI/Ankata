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
import 'widgets/seat_selection_widget.dart';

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
            actionLabel: 'Choisir ce départ',
          );
        },
      ),
      GoRoute(
        path: '/passenger-info',
        redirect: (_, state) => state.extra == null ? '/home' : null,
        builder: (context, state) {
          final selection = state.extra as Map<String, dynamic>;
          final trip = selection['trip'] as Map<String, dynamic>;
          return _DemoSeatSelection(trip: trip);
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
                    'avec votre siège. Les compagnies et les tarifs sont fictifs.'),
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
                    ? '$demoDestination - $demoOrigin'
                    : '$demoOrigin - $demoDestination'),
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

class _DemoSeatSelection extends StatefulWidget {
  final Map<String, dynamic> trip;
  const _DemoSeatSelection({required this.trip});

  @override
  State<_DemoSeatSelection> createState() => _DemoSeatSelectionState();
}

class _DemoSeatSelectionState extends State<_DemoSeatSelection> {
  static const _seatCount = 28;
  List<String> _selection = [];
  bool _confirmed = false;

  List<String> get _occupiedSeats {
    final available =
        (widget.trip['availableSeats'] as int).clamp(0, _seatCount).toInt();
    return List.generate(_seatCount - available, (index) {
      final seat = (index * 9) % _seatCount;
      return '${String.fromCharCode(65 + seat ~/ 4)}${seat % 4 + 1}';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_confirmed ? 'Récapitulatif' : 'Votre place')),
      body: Align(
        alignment: Alignment.topCenter,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                    _confirmed
                        ? 'Sélection de démonstration'
                        : 'Choisir un siège',
                    style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 16),
                Text('${widget.trip['from']} - ${widget.trip['to']}'),
                Text('${widget.trip['company']} · ${widget.trip['departure']}'),
                Text('${widget.trip['price']} FCFA fictifs'),
                const SizedBox(height: 16),
                if (_confirmed) ...[
                  Semantics(
                    liveRegion: true,
                    child: Text('Siège ${_selection.single} · essai terminé'),
                  ),
                  const Text('Aucun billet ni paiement n’a été créé.'),
                  const SizedBox(height: 15),
                  FilledButton(
                    onPressed: () => context.go('/home'),
                    child: const Text('Essayer un autre trajet'),
                  ),
                ] else ...[
                  SeatSelectionWidget(
                    selectedSeats: _selection,
                    maxSeats: 1,
                    totalSeats: _seatCount,
                    showAisle: true,
                    occupiedSeats: _occupiedSeats,
                    onSeatsSelected: (seats) {
                      setState(() => _selection = List.of(seats));
                    },
                  ),
                  FilledButton(
                    onPressed: _selection.isEmpty
                        ? null
                        : () => setState(() => _confirmed = true),
                    child: const Text('Voir le récapitulatif'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
