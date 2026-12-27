import 'dart:math' as math;

import 'package:flutter/foundation.dart' show listEquals;
import 'package:material_ui/material_ui.dart';

import 'l10n/app_localizations.dart';
import 'local_database.dart';
import 'mascot.dart';

class NuppuWelcome {
  const NuppuWelcome({
    required this.isIntroduction,
    this.helpfulAction,
    this.completedActions = 0,
    this.recentRecovery = false,
    this.hasCheckIns = false,
  });

  final bool isIntroduction;
  final String? helpfulAction;
  final int completedActions;
  final bool recentRecovery;
  final bool hasCheckIns;
}

Future<NuppuWelcome> readNuppuWelcome(LocalDatabase database) async {
  final capacities = await database.readRecentCapacityBalances();
  if (capacities.isEmpty && !await database.hasIntroducedNuppu()) {
    return const NuppuWelcome(isIntroduction: true);
  }

  final history = await database.readActionStatistics();
  final visits = <int, List<ActionStepVisit>>{};
  for (final visit in history.visits) {
    (visits[visit.runId] ??= []).add(visit);
  }
  final observations =
      <String, ({String title, int count, int improved, int change})>{};
  var completed = 0;
  for (final run in history.runs) {
    if (!run.completed) continue;
    completed++;
    final change = recordedActionChange(
      run,
      visits[run.id] ?? const <ActionStepVisit>[],
    );
    if (change == null) continue;
    final previous = observations[run.actionKey];
    observations[run.actionKey] = (
      title: run.description,
      count: (previous?.count ?? 0) + 1,
      improved: (previous?.improved ?? 0) + (change > 0 ? 1 : 0),
      change: (previous?.change ?? 0) + change,
    );
  }
  final helpful =
      observations.values
          .where(
            (action) =>
                action.improved >= 2 &&
                action.improved * 2 > action.count &&
                action.change > 0,
          )
          .toList()
        ..sort((a, b) {
          final average = (b.change / b.count).compareTo(a.change / a.count);
          return average == 0 ? b.count.compareTo(a.count) : average;
        });

  final sampleSize = math.min(3, capacities.length ~/ 2);
  var change = 0;
  for (var index = 0; index < sampleSize; index++) {
    change += capacities[index] - capacities[index + sampleSize];
  }
  return NuppuWelcome(
    isIntroduction: false,
    helpfulAction: helpful.firstOrNull?.title,
    completedActions: completed,
    recentRecovery: sampleSize >= 2 && change >= 5 * sampleSize,
    hasCheckIns: capacities.isNotEmpty,
  );
}

class NuppuWelcomeView extends StatelessWidget {
  const NuppuWelcomeView({
    super.key,
    required this.welcome,
    required this.busy,
    required this.onContinue,
  });

  final Future<NuppuWelcome> welcome;
  final bool busy;
  final ValueChanged<NuppuWelcome?> onContinue;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(strings.nuppuWelcomeTitle)),
      body: SafeArea(
        child: FutureBuilder(
          future: welcome,
          builder: (context, snapshot) {
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            final messages = _messages(strings, snapshot.data);
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(
                  shrinkWrap: true,
                  padding: const EdgeInsets.all(24),
                  children: [
                    _WelcomeSpeech(messages: messages),
                    const SizedBox(height: 24),
                    Center(
                      child: FilledButton.icon(
                        onPressed: busy
                            ? null
                            : () => onContinue(snapshot.data),
                        icon: const Icon(Icons.arrow_forward),
                        label: Text(strings.nuppuContinue),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  List<String> _messages(AppLocalizations strings, NuppuWelcome? welcome) {
    if (welcome == null) return [strings.nuppuWelcomeQuiet];
    if (welcome.isIntroduction) {
      return [strings.nuppuIntroduction, strings.nuppuHowItWorks];
    }
    final highlights = [
      if (welcome.helpfulAction case final action?)
        strings.nuppuHelpfulAction(action),
      if (welcome.recentRecovery) strings.nuppuRecentRecovery,
      if (welcome.completedActions > 0)
        strings.nuppuCompletedActions(welcome.completedActions),
      if (welcome.hasCheckIns) strings.nuppuCheckInHighlight,
    ];
    return [
      '${strings.nuppuWelcomeBack} ${highlights.firstOrNull ?? strings.nuppuWelcomeQuiet}',
      if (highlights.length > 1) highlights[1],
    ];
  }
}

class _WelcomeSpeech extends StatefulWidget {
  const _WelcomeSpeech({required this.messages});

  final List<String> messages;

  @override
  State<_WelcomeSpeech> createState() => _WelcomeSpeechState();
}

class _WelcomeSpeechState extends State<_WelcomeSpeech>
    with SingleTickerProviderStateMixin {
  late final _typing = AnimationController(vsync: this);
  late List<List<String>> _letters;
  late int _total;
  bool _showImmediately = false;

  @override
  void initState() {
    super.initState();
    _setMessages();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _showImmediately =
        MediaQuery.disableAnimationsOf(context) ||
        MediaQuery.accessibleNavigationOf(context);
    if (_showImmediately) {
      _typing.value = 1;
    } else if (_typing.isDismissed && !_typing.isAnimating) {
      _typing.forward();
    }
  }

  @override
  void didUpdateWidget(_WelcomeSpeech oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (listEquals(widget.messages, oldWidget.messages)) return;
    _setMessages();
    if (_showImmediately) {
      _typing.value = 1;
    } else {
      _typing.forward(from: 0);
    }
  }

  void _setMessages() {
    _letters = [
      for (final message in widget.messages) message.characters.toList(),
    ];
    _total = _letters.fold(0, (total, message) => total + message.length);
    _typing.duration = Duration(milliseconds: _total * 24);
  }

  @override
  void dispose() {
    _typing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: 8,
    children: [
      Center(child: AnimatedNuppuMascot(size: 168, speech: _typing)),
      AnimatedBuilder(
        animation: _typing,
        builder: (context, _) {
          var remaining = (_typing.value * _total).floor();
          final bubbles = <Widget>[];
          for (final (index, letters) in _letters.indexed) {
            final visible = remaining.clamp(0, letters.length);
            bubbles.add(_bubble(index, letters, visible));
            remaining -= letters.length;
          }
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: bubbles,
          );
        },
      ),
    ],
  );

  Widget _bubble(int index, List<String> letters, int visible) {
    final full = widget.messages[index];
    return Opacity(
      opacity: visible == 0 ? 0 : 1,
      child: MascotSpeechBubble(
        tail: index == 0 ? MascotBubbleTail.top : MascotBubbleTail.none,
        child: visible == letters.length
            ? Text(full)
            : Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: letters.take(visible).join()),
                    TextSpan(
                      text: letters.skip(visible).join(),
                      style: const TextStyle(color: Colors.transparent),
                    ),
                  ],
                ),
                semanticsLabel: full,
              ),
      ),
    );
  }
}
