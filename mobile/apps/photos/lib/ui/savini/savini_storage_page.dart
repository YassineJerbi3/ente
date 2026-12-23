import 'package:photos/ui/savini/savini_l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photos/services/account/user_service.dart';
import 'package:photos/ui/payment/subscription.dart';
import 'package:photos/ui/savini/savini_ui.dart';

class SaviniStoragePage extends StatefulWidget {
  const SaviniStoragePage({super.key});

  @override
  State<SaviniStoragePage> createState() => _SaviniStoragePageState();
}

class _SaviniStoragePageState extends State<SaviniStoragePage> {
  late final _details = UserService.instance.getUserDetails();

  String _size(int bytes) {
    const go = 1024 * 1024 * 1024;
    if (bytes >= go) return "${(bytes / go).toStringAsFixed(1)} Go";
    return "${(bytes / (1024 * 1024)).toStringAsFixed(0)} Mo";
  }

  Widget _line(BuildContext context, Color dot, String label, String value) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            CircleAvatar(radius: 6, backgroundColor: dot),
            const SizedBox(width: 12),
            Expanded(
              child: Text(label, style: TextStyle(color: saviniInk(context))),
            ),
            Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: saviniInk(context),
              ),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: saviniBackground(context),
      appBar: saviniAppBar(context),
      body: FutureBuilder(
        future: _details,
        builder: (context, snapshot) {
          final user = snapshot.data;
          if (user == null) {
            return Center(
              child: snapshot.hasError
                  ? Text(context.tr("Impossible de charger le stockage.", "Could not load storage.", "تعذر تحميل التخزين."))
                  : const CircularProgressIndicator(color: saviniPrimary),
            );
          }
          final used = user.getFamilyOrPersonalUsage();
          final total = user.getTotalStorage();
          final free = total > used ? total - used : 0;
          final ratio = total > 0 ? (used / total).clamp(0.0, 1.0) : 0.0;
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
            children: [
              SaviniTitle(context.tr("Stockage", "Storage", "التخزين")),
              const SizedBox(height: 32),
              Center(
                child: SizedBox(
                  width: 200,
                  height: 200,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CircularProgressIndicator(
                        value: ratio,
                        strokeWidth: 16,
                        strokeCap: StrokeCap.round,
                        color: saviniPrimary,
                        backgroundColor: saviniPrimary.withValues(alpha: 0.15),
                      ),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _size(used),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w800,
                              color: saviniInk(context),
                            ),
                          ),
                          Text(
                            context.tr("sur ${_size(total)}", "of ${_size(total)}", "من ${_size(total)}"),
                            style: TextStyle(color: saviniInk(context)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: saviniCardColor(context),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Column(
                  children: [
                    _line(context, saviniPrimary, context.tr("Utilisé", "Used", "المستعمل"), _size(used)),
                    _line(
                      context,
                      saviniPrimary.withValues(alpha: 0.2),
                      context.tr("Disponible", "Available", "المتبقي"),
                      _size(free),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 52,
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => getSubscriptionPage()),
                  ),
                  style: FilledButton.styleFrom(
                    backgroundColor: saviniPrimary,
                    foregroundColor: Colors.white,
                    shape: const StadiumBorder(),
                  ),
                  child: Text(context.tr("Augmenter mon espace", "Get more space", "زيادة المساحة")),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
