import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:photos/core/event_bus.dart';
import 'package:photos/events/sync_status_update_event.dart';
import 'package:photos/services/sync/sync_service.dart';
import 'package:photos/ui/settings/backup/backup_settings_screen.dart';

class SaviniHomeBackupCard extends StatefulWidget {
  const SaviniHomeBackupCard({super.key});

  @override
  State<SaviniHomeBackupCard> createState() => _SaviniHomeBackupCardState();
}

class _SaviniHomeBackupCardState extends State<SaviniHomeBackupCard> {
  SyncStatusUpdate? _event = SyncService.instance.getLastSyncStatusEvent();
  late final StreamSubscription<SyncStatusUpdate> _subscription;

  @override
  void initState() {
    super.initState();
    _subscription = Bus.instance.on<SyncStatusUpdate>().listen((event) {
      if (mounted) setState(() => _event = event);
    });
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    var text = "Sauvegarde en attente";
    double? value = 0;
    final event = _event;
    if (event != null) {
      switch (event.status) {
        case SyncStatus.inProgress:
          final total = event.total ?? 0;
          final done = event.completed ?? 0;
          value = total > 0 ? done / total : null;
          text = "Sauvegarde en cours,\n$done sur $total";
        case SyncStatus.completedBackup:
          value = event.wasStopped ? 0 : 1;
          text = event.wasStopped
              ? "Sauvegarde arrêtée"
              : "Aucune sauvegarde en cours";
        case SyncStatus.paused:
          text = "Sauvegarde en pause";
        case SyncStatus.error:
          text = "Erreur de sauvegarde";
        default:
          value = null;
          text = "Préparation...";
      }
    }
    final dark = Theme.of(context).brightness == Brightness.dark;
    const primary = Color(0xFF5B3DF5);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
      child: Material(
        color: dark ? const Color(0xFF211D3D) : Colors.white,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const BackupSettingsScreen()),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                SizedBox(
                  width: 40,
                  height: 40,
                  child: CircularProgressIndicator(
                    value: value,
                    strokeWidth: 5,
                    color: primary,
                    backgroundColor: const Color(0xFFDCD6FB),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    text,
                    style: TextStyle(
                      fontWeight: FontWeight.w700,
                      color: dark ? Colors.white : const Color(0xFF14112B),
                    ),
                  ),
                ),
                const Icon(Icons.chevron_right, color: primary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
