import 'package:material_ui/material_ui.dart';

import 'local_database.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(NewLifeApp(database: LocalDatabase.open()));
}

class NewLifeApp extends StatefulWidget {
  const NewLifeApp({super.key, required this.database});

  final LocalDatabase database;

  @override
  State<NewLifeApp> createState() => _NewLifeAppState();
}

class _NewLifeAppState extends State<NewLifeApp> {
  final _step = TextEditingController();
  late final Future<void> _loaded = _load();
  bool _busy = false;

  Future<void> _load() async {
    final saved = await widget.database.readNextStep();
    if (mounted) _step.text = saved ?? '';
  }

  Future<void> _update(Future<void> Function() action, String success) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await action();
      if (mounted) {
        _messenger.currentState?.showSnackBar(SnackBar(content: Text(success)));
      }
    } catch (_) {
      if (mounted) {
        _messenger.currentState?.showSnackBar(
          const SnackBar(
            content: Text('Could not update local data. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  final _messenger = GlobalKey<ScaffoldMessengerState>();

  Future<void> _erase(BuildContext context) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Erase local data?'),
        content: const Text(
          'Your saved next step will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Erase'),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    await _update(() async {
      await widget.database.eraseLocalData();
      if (mounted) _step.clear();
    }, 'Local data erased.');
  }

  @override
  void dispose() {
    _step.dispose();
    widget.database.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NewLife',
      scaffoldMessengerKey: _messenger,
      theme: ThemeData(colorSchemeSeed: const Color(0xff486b56)),
      home: Scaffold(
        appBar: AppBar(title: const Text('NewLife')),
        body: FutureBuilder<void>(
          future: _loaded,
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const Center(
                child: Text(
                  'Could not open local storage. Restart NewLife to try again.',
                ),
              );
            }
            if (snapshot.connectionState != ConnectionState.done) {
              return const Center(child: CircularProgressIndicator());
            }
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Text(
                      'Your next step',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    const Text('Choose one small thing you can do today.'),
                    const SizedBox(height: 24),
                    TextField(
                      controller: _step,
                      enabled: !_busy,
                      enableIMEPersonalizedLearning: false,
                      autocorrect: false,
                      maxLength: 300,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Next step',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    ValueListenableBuilder<TextEditingValue>(
                      valueListenable: _step,
                      builder: (context, value, _) {
                        final description = value.text.trim();
                        return FilledButton(
                          onPressed: _busy || description.isEmpty
                              ? null
                              : () => _update(
                                  () =>
                                      widget.database.saveNextStep(description),
                                  'Next step saved.',
                                ),
                          child: const Text('Save next step'),
                        );
                      },
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => _erase(context),
                      child: const Text('Erase local data'),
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
}
