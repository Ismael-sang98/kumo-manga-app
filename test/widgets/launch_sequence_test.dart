import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:manga_app/widgets/launch/kumo_cloud_painter.dart';
import 'package:manga_app/widgets/launch/kumo_launch_sequence.dart';

class _Home extends StatefulWidget {
  const _Home();

  static int mounts = 0;

  @override
  State<_Home> createState() => _HomeState();
}

class _HomeState extends State<_Home> {
  @override
  void initState() {
    super.initState();
    _Home.mounts++;
  }

  @override
  Widget build(BuildContext context) => const Text('Accueil');
}

Widget _app(Widget child, {bool reduceMotion = false}) => MaterialApp(
  home: MediaQuery(
    data: MediaQueryData(
      size: const Size(411, 900),
      disableAnimations: reduceMotion,
    ),
    child: child,
  ),
);

Finder get _cloud => find.byWidgetPredicate(
  (w) => w is CustomPaint && w.painter is KumoCloudPainter,
);

void main() {
  setUp(() => _Home.mounts = 0);

  test('vague de respiration : gauche, puis haut, puis droite', () {
    expect(KumoCloudPainter.inflation(0.30, 0.30), 1);
    expect(KumoCloudPainter.inflation(0.30, 0.70), 0);
    expect(
      KumoCloudPainter.inflation(0.45, 0.30),
      lessThan(KumoCloudPainter.inflation(0.45, 0.50)),
    );
    expect(KumoCloudPainter.inflation(1.0, 0.30), 0);
  });

  testWidgets('l’intro attend l’initialisation puis se dissout sans remonter '
      'l’Accueil', (tester) async {
    final ready = Completer<void>();
    await tester.pumpWidget(
      _app(KumoLaunchSequence(ready: () => ready.future, child: const _Home())),
    );

    expect(_cloud, findsOneWidget);
    expect(find.text('K'), findsOneWidget);
    expect(find.text('Accueil'), findsOneWidget);

    // Intro terminée, mais l'app n'est pas prête : le nuage reste.
    await tester.pump(const Duration(milliseconds: 1500));
    expect(_cloud, findsOneWidget);

    ready.complete();
    await tester.pumpAndSettle();

    expect(_cloud, findsNothing);
    expect(find.text('Accueil'), findsOneWidget);
    expect(_Home.mounts, 1);
  });

  testWidgets('initialisation trop longue : sortie au délai maximal', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        KumoLaunchSequence(
          ready: () => Completer<void>().future,
          readyTimeout: const Duration(seconds: 2),
          child: const _Home(),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 1900));
    expect(_cloud, findsOneWidget);
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();
    expect(_cloud, findsNothing);
  });

  testWidgets('animations réduites : aucun mouvement, simple fondu court', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(const KumoLaunchSequence(child: _Home()), reduceMotion: true),
    );
    await tester.pump();
    // Mot-symbole déjà en place : pas de révélation lettre à lettre.
    final opacity = tester.widget<FadeTransition>(
      find
          .ancestor(of: find.text('K'), matching: find.byType(FadeTransition))
          .first,
    );
    expect(opacity.opacity.value, 1);

    await tester.pumpAndSettle();
    expect(_cloud, findsNothing);
  });

  testWidgets('régression : ready issu de Future.wait (comme main.dart) ne '
      'plante pas au démarrage', (tester) async {
    final first = Completer<void>();
    await tester.pumpWidget(
      _app(
        KumoLaunchSequence(
          ready: () => Future.wait<void>([first.future, Future<void>.value()]),
          readyTimeout: const Duration(seconds: 2),
          child: const _Home(),
        ),
      ),
    );
    // Délai dépassé sur un Future<List<void>> : sortie propre, sans erreur.
    await tester.pump(const Duration(milliseconds: 2100));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(_cloud, findsNothing);
    expect(find.text('Accueil'), findsOneWidget);
  });
}
