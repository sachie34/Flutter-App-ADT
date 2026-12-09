import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.savedAt});
  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final date = savedAt?.toLocal();
    final saved = date == null
        ? ''
        : '\nSaved: ${MaterialLocalizations.of(context).formatMediumDate(date)} '
            '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: Theme.of(context).colorScheme.secondaryContainer,
      child: Text('Offline / cached data — showing saved exercises.$saved',
          semanticsLabel: 'Offline, showing cached exercises.$saved'),
    );
  }
}
