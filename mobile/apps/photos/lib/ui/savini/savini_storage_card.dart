import 'package:material_ui/material_ui.dart';
import 'package:photos/states/user_details_state.dart';
import 'package:photos/ui/payment/subscription.dart';

class SaviniStorageCard extends StatelessWidget {
  const SaviniStorageCard({super.key});

  String _size(int bytes) {
    const go = 1024 * 1024 * 1024;
    if (bytes >= go) return "${(bytes / go).toStringAsFixed(1)} Go";
    return "${(bytes / (1024 * 1024)).toStringAsFixed(0)} Mo";
  }

  @override
  Widget build(BuildContext context) {
    final user = InheritedUserDetails.of(context)?.userDetails;
    if (user == null) {
      return const SizedBox(
        height: 120,
        child: Center(child: CircularProgressIndicator()),
      );
    }
    final used = user.getFamilyOrPersonalUsage();
    final total = user.getTotalStorage();
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : const Color(0xFF14112B);
    return GestureDetector(
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => getSubscriptionPage()),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: dark ? const Color(0xFF211D3D) : Colors.white,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "${_size(used)} utilisés\nsur ${_size(total)}",
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 16),
            LinearProgressIndicator(
              value: total > 0 ? (used / total).clamp(0.0, 1.0) : 0,
              minHeight: 12,
              borderRadius: BorderRadius.circular(8),
              color: const Color(0xFF5B3DF5),
              backgroundColor: const Color(0xFFDCD6FB),
            ),
            const SizedBox(height: 12),
            Text(
              "Il vous reste ${_size(total > used ? total - used : 0)}.",
              style: TextStyle(color: ink),
            ),
          ],
        ),
      ),
    );
  }
}
