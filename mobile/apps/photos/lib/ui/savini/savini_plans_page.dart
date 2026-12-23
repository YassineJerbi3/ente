import 'package:photos/ui/savini/savini_l10n.dart';
import 'package:material_ui/material_ui.dart';
import 'package:photos/core/event_bus.dart';
import 'package:photos/events/subscription_purchased_event.dart';
import 'package:photos/ui/savini/savini_ui.dart';

class SaviniPlansPage extends StatefulWidget {
  const SaviniPlansPage({super.key, this.isOnboarding = false});

  final bool isOnboarding;

  @override
  State<SaviniPlansPage> createState() => _SaviniPlansPageState();
}

class _SaviniPlansPageState extends State<SaviniPlansPage> {
  static const _coral = Color(0xFFFF6B58);
  static const _plans = [
    ("50 Go", "5 DT", "environ 10 000 photos"),
    ("150 Go", "12 DT", "environ 30 000 photos"),
    ("250 Go", "20 DT", "environ 50 000 photos"),
    ("500 Go", "32 DT", "environ 100 000 photos"),
  ];

  int _selected = 1;

  void _continueFree() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    Bus.instance.fire(SubscriptionPurchasedEvent());
  }

  Widget _plan(BuildContext context, int index) {
    final (size, price, photos) = _plans[index];
    final selected = index == _selected;
    final ink = selected ? Colors.white : saviniInk(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: selected ? saviniPrimary : saviniCardColor(context),
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => setState(() => _selected = index),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              children: [
                Icon(
                  selected ? Icons.check_circle : Icons.circle_outlined,
                  color: selected ? Colors.white : saviniPrimary,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        size,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: ink,
                        ),
                      ),
                      Text(
                        context.tr(
                          photos,
                          photos.replaceFirst("environ", "about"),
                          photos
                              .replaceFirst("environ", "حوالي")
                              .replaceFirst("photos", "صورة"),
                        ),
                        style: TextStyle(
                          fontSize: 12,
                          color: ink.withValues(alpha: 0.75),
                        ),
                      ),
                      if (index == 1)
                        Container(
                          margin: const EdgeInsets.only(top: 6),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: _coral,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            context.tr("Le plus choisi", "Most popular", "الأكثر اختياراً"),
                            style: TextStyle(color: Colors.white, fontSize: 11),
                          ),
                        ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      price,
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: selected ? Colors.white : saviniPrimary,
                      ),
                    ),
                    Text(
                      context.tr("par mois", "per month", "في الشهر"),
                      style: TextStyle(fontSize: 12, color: ink),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final (size, price, _) = _plans[_selected];
    return Scaffold(
      backgroundColor: saviniBackground(context),
      appBar: saviniAppBar(context),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                children: [
                  SaviniTitle(context.tr("Choisissez votre espace", "Choose your space", "اختر مساحتك")),
                  const SizedBox(height: 8),
                  Text(
                    context.tr("Payez en dinars, sans carte internationale.", "Pay in dinars, no international card.", "ادفع بالدينار، بدون بطاقة دولية."),
                    style: TextStyle(color: saviniInk(context)),
                  ),
                  const SizedBox(height: 24),
                  for (var i = 0; i < _plans.length; i++) _plan(context, i),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: FilledButton(
                      onPressed: () =>
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(context.tr("Paiement bientôt disponible", "Payment coming soon", "الدفع قريباً")),
                            ),
                          ),
                      style: FilledButton.styleFrom(
                        backgroundColor: saviniPrimary,
                        foregroundColor: Colors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: Text(context.tr("Choisir $size · $price / mois", "Choose $size · $price / month", "اختر $size · $price / شهر")),
                    ),
                  ),
                  if (widget.isOnboarding)
                    TextButton(
                      onPressed: _continueFree,
                      child: Text(
                        context.tr("Continuer gratuitement", "Continue for free", "المتابعة مجاناً"),
                        style: TextStyle(color: saviniPrimary),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
