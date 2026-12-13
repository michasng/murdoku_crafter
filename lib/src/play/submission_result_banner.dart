import 'package:material_ui/material_ui.dart';

import '../domain/index.dart';
import 'submission_result.dart';

class SubmissionResultBanner extends StatelessWidget {
  const SubmissionResultBanner({
    super.key,
    required this.result,
    required this.onLeave,
    required this.onStartOver,
    required this.onKeepTrying,
  });

  final SubmissionResult result;

  final VoidCallback onLeave;

  final VoidCallback onStartOver;

  final VoidCallback onKeepTrying;

  String _describeResult() {
    if (!result.isCorrect) return 'Leider nicht ganz richtig.';
    final murderer = result.murderer;
    if (murderer == null) return 'Gelöst!';
    return 'Der Mörder ist ${formatCharacterName(murderer)}';
  }

  @override
  Widget build(BuildContext context) => MaterialBanner(
    content: Text(
      _describeResult(),
      style: Theme.of(context).textTheme.titleLarge,
    ),
    actions: [
      TextButton(onPressed: onLeave, child: const Text('Zum Menü')),
      if (!result.isCorrect) ...[
        TextButton(onPressed: onStartOver, child: const Text('Neu starten')),
        FilledButton(
          onPressed: onKeepTrying,
          child: const Text('Weiter versuchen'),
        ),
      ],
    ],
  );
}
