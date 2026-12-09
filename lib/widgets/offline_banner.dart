import 'package:flutter/material.dart';

class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, this.savedAt});
  final DateTime? savedAt;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final date = savedAt?.toLocal();
    final saved = date == null
        ? ''
        : '\nSaved: ${MaterialLocalizations.of(context).formatMediumDate(date)} '
            '${MaterialLocalizations.of(context).formatTimeOfDay(TimeOfDay.fromDateTime(date))}';
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      color: colors.secondaryContainer,
      child: Row(
        children: [
          Icon(Icons.cloud_off_rounded, color: colors.onSecondaryContainer),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Offline - showing saved data$saved',
              style: TextStyle(color: colors.onSecondaryContainer),
              semanticsLabel: 'Offline - showing saved data$saved',
            ),
          ),
        ],
      ),
    );
  }
}
