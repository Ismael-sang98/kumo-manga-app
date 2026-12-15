import 'dart:async';

import 'package:flutter/material.dart';
import 'package:manga_app/widgets/launch/kumo_launch_mark.dart';

/// Ouverture de Kumo : prend le relais du splash natif (même nuage, même
/// fond, même centre), fait respirer le nuage bouffée par bouffée, révèle le
/// mot-symbole puis se dissout sur l'Accueil — qui se charge dessous en
/// parallèle : l'animation ne rallonge jamais le démarrage au-delà de [ready].
class KumoLaunchSequence extends StatefulWidget {
  const KumoLaunchSequence({
    super.key,
    required this.child,
    this.ready,
    this.readyTimeout = const Duration(milliseconds: 2500),
    this.onFinished,
  });

  final Widget child;

  /// Initialisation à attendre avant de sortir (bornée par [readyTimeout]).
  final Future<void> Function()? ready;
  final Duration readyTimeout;

  /// Appelé une fois l'Accueil révélé (ex. proposition du verrouillage).
  final VoidCallback? onFinished;

  static const Color background = Color(0xFF051424);

  @override
  State<KumoLaunchSequence> createState() => _KumoLaunchSequenceState();
}

class _KumoLaunchSequenceState extends State<KumoLaunchSequence>
    with TickerProviderStateMixin {
  static const _arrive = Cubic(0.16, 1, 0.3, 1);

  late final AnimationController _intro = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1150),
  );
  late final AnimationController _exit = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 460),
  );
  late final Animation<double> _breath = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0, 0.8, curve: Curves.easeInOut),
  );
  late final Animation<double> _glow = TweenSequence<double>([
    TweenSequenceItem(
      tween: Tween(begin: 0.0, end: 1.0).chain(CurveTween(curve: _arrive)),
      weight: 35,
    ),
    TweenSequenceItem(
      tween: Tween(
        begin: 1.0,
        end: 0.45,
      ).chain(CurveTween(curve: Curves.easeInOut)),
      weight: 65,
    ),
  ]).animate(_intro);
  late final Animation<double> _lift = CurvedAnimation(
    parent: _intro,
    curve: const Interval(0.35, 0.9, curve: _arrive),
  );
  late final Animation<double> _exitCurve = CurvedAnimation(
    parent: _exit,
    curve: Curves.easeOutCubic,
  );
  late final Animation<double> _overlayOpacity = Tween(begin: 1.0, end: 0.0)
      .animate(
        CurvedAnimation(
          parent: _exit,
          curve: const Interval(0.15, 1, curve: Curves.easeOutCubic),
        ),
      );
  late final Animation<double> _homeScale = Tween(
    begin: 1.035,
    end: 1.0,
  ).animate(CurvedAnimation(parent: _exit, curve: _arrive));

  late final List<Animation<double>> _letters = [
    for (var i = 0; i < KumoLaunchMark.word.length; i++)
      CurvedAnimation(
        parent: _intro,
        curve: Interval(0.45 + 0.07 * i, 0.77 + 0.07 * i, curve: _arrive),
      ),
  ];

  bool _started = false;
  bool _done = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    unawaited(_run(reduceMotion: MediaQuery.disableAnimationsOf(context)));
  }

  Future<void> _run({required bool reduceMotion}) async {
    final bounded = _waitUntilReady();
    if (reduceMotion) {
      // Animations réduites : aucun mouvement, simple fondu de sortie.
      _intro.value = 1;
      _exit.duration = const Duration(milliseconds: 200);
      await bounded;
    } else {
      await Future.wait<void>([
        _intro.forward().orCancel.catchError((Object _) {}),
        bounded,
      ]);
    }
    if (!mounted) return;
    await _exit.forward().orCancel.catchError((Object _) {});
    if (!mounted) return;
    setState(() => _done = true);
    widget.onFinished?.call();
  }

  /// Attend [KumoLaunchSequence.ready] sans jamais échouer ni dépasser le
  /// plafond. Pas de `onTimeout` : le futur fourni peut être un
  /// `Future<List<void>>` (issu de `Future.wait`) et un rappel `() {}` y est
  /// refusé à l'exécution.
  Future<void> _waitUntilReady() async {
    final ready = widget.ready;
    if (ready == null) return;
    try {
      await ready().timeout(widget.readyTimeout);
    } on Object catch (_) {
      // Délai dépassé ou initialisation en échec : l'Accueil gère ses états.
    }
  }

  @override
  void dispose() {
    _intro.dispose();
    _exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Structure stable : l'Accueil n'est jamais remonté à la fin de l'intro.
    return Stack(
      fit: StackFit.expand,
      children: [
        ScaleTransition(scale: _homeScale, child: widget.child),
        if (!_done)
          Positioned.fill(
            child: AnimatedBuilder(
              animation: _exit,
              builder: (context, child) => IgnorePointer(
                ignoring: _exit.value > 0,
                child: Opacity(opacity: _overlayOpacity.value, child: child),
              ),
              child: _buildOverlay(context),
            ),
          ),
      ],
    );
  }

  Widget _buildOverlay(BuildContext context) {
    // Le groupe nuage + mot se recentre : le nuage monte de la demi-hauteur
    // ajoutée par le mot-symbole.
    const liftDistance =
        (KumoLaunchMark.wordGap + KumoLaunchMark.wordHeight) / 2;

    return Semantics(
      label: 'Kumo',
      excludeSemantics: true,
      child: ColoredBox(
        color: KumoLaunchSequence.background,
        child: AnimatedBuilder(
          animation: Listenable.merge([_lift, _exitCurve]),
          builder: (context, child) => Transform.translate(
            offset: Offset(0, -liftDistance * _lift.value),
            child: Transform.scale(
              scale: 1 + 0.12 * _exitCurve.value,
              child: child,
            ),
          ),
          child: KumoLaunchMark(
            breath: _breath,
            glow: _glow,
            letters: _letters,
          ),
        ),
      ),
    );
  }
}
