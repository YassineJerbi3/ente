import 'package:material_ui/material_ui.dart';
import 'package:photos/core/event_bus.dart';
import 'package:photos/events/sync_status_update_event.dart';
import 'package:photos/services/sync/sync_service.dart';

class SaviniBackupRing extends StatelessWidget {
  const SaviniBackupRing({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<SyncStatusUpdate>(
      stream: Bus.instance.on<SyncStatusUpdate>(),
      initialData: SyncService.instance.getLastSyncStatusEvent(),
      builder: (context, snapshot) {
        final event = snapshot.data;
        double? value = 0;
        var text = "En attente";
        if (event != null) {
          switch (event.status) {
            case SyncStatus.inProgress:
              final total = event.total ?? 0;
              final done = event.completed ?? 0;
              value = total > 0 ? done / total : null;
              text = "Sauvegarde en cours : $done sur $total";
            case SyncStatus.completedBackup:
              value = event.wasStopped ? 0 : 1;
              text = event.wasStopped
                  ? "Sauvegarde arrêtée"
                  : "Sauvegarde terminée";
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
        final ink = dark ? Colors.white : const Color(0xFF14112B);
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 24),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.center,
                children: [
                  SizedBox(
                    width: 170,
                    height: 170,
                    child: CircularProgressIndicator(
                      value: value,
                      strokeWidth: 12,
                      strokeCap: StrokeCap.round,
                      color: const Color(0xFF5B3DF5),
                      backgroundColor: const Color(0xFFDCD6FB),
                    ),
                  ),
                  Column(
                    children: [
                      const Icon(
                        Icons.cloud_upload_rounded,
                        size: 48,
                        color: Color(0xFF5B3DF5),
                      ),
                      if (value != null)
                        Text(
                          "${(value * 100).round()}%",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                            color: ink,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(text, textAlign: TextAlign.center, style: TextStyle(color: ink)),
            ],
          ),
        );
      },
    );
  }
}
