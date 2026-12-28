import 'dart:math' as math;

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
    this.themeToggle,
  });

  final Future<NuppuWelcome> welcome;
  final bool busy;
  final ValueChanged<NuppuWelcome?> onContinue;
  final Widget? themeToggle;

  @override
  Widget build(BuildContext context) {
    final strings = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(strings.nuppuWelcomeTitle),
        actions: [?themeToggle],
      ),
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
                child: Column(
                  children: [
                    Expanded(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(24),
                          child: MascotConversation(
                            mascotAbove: true,
                            mascotSize: 168,
                            messages: [
                              for (final message in messages)
                                MascotMessage(message),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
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
