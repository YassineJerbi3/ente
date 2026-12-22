import 'package:material_ui/material_ui.dart';
import 'package:photos/core/event_bus.dart';
import 'package:photos/events/subscription_purchased_event.dart';

class SaviniPlansPage extends StatefulWidget {
  const SaviniPlansPage({super.key, this.isOnboarding = false});

  final bool isOnboarding;

  @override
  State<SaviniPlansPage> createState() => _SaviniPlansPageState();
}

class _SaviniPlansPageState extends State<SaviniPlansPage> {
  static const _primary = Color(0xFF5B3DF5);
  static const _coral = Color(0xFFFF6B58);
  static const _plans = [
    ("50 Go", "5 DT", "environ 10 000 photos"),
    ("150 Go", "12 DT", "environ 30 000 photos"),
    ("250 Go", "20 DT", "environ 50 000 photos"),
    ("500 Go", "32 DT", "environ 100 000 photos"),
  ];

  void _continueFree() {
    Navigator.of(context).popUntil((route) => route.isFirst);
    Bus.instance.fire(SubscriptionPurchasedEvent());
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF14112B) : const Color(0xFFF7F5FF);
    final card = dark ? const Color(0xFF211D3D) : Colors.white;
    final ink = dark ? Colors.white : const Color(0xFF14112B);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        iconTheme: IconThemeData(color: ink),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
          children: [
            Image.asset("assets/savini_logo.png", height: 56),
            const SizedBox(height: 16),
            Text(
              "Vos souvenirs,\nbien gardés.",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: ink,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "Payez en dinars, sans carte internationale.",
              textAlign: TextAlign.center,
              style: TextStyle(color: ink),
            ),
            const SizedBox(height: 24),
            for (final (size, price, photos) in _plans)
              Container(
                margin: const EdgeInsets.only(bottom: 14),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: card,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    width: 2,
                    color: size == "150 Go" ? _primary : Colors.transparent,
                  ),
                ),
                child: Column(
                  children: [
                    if (size == "150 Go")
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _coral,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          "Le plus choisi",
                          style: TextStyle(color: Colors.white, fontSize: 12),
                        ),
                      ),
                    Text(
                      size,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                        color: ink,
                      ),
                    ),
                    Text(
                      "$price / mois",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: _primary,
                      ),
                    ),
                    Text(photos, style: TextStyle(color: ink)),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () => ScaffoldMessenger.of(context)
                            .showSnackBar(
                              const SnackBar(
                                content: Text("Paiement bientôt disponible"),
                              ),
                            ),
                        style: FilledButton.styleFrom(
                          backgroundColor: _primary,
                          foregroundColor: Colors.white,
                          shape: const StadiumBorder(),
                        ),
                        child: const Text("Choisir"),
                      ),
                    ),
                  ],
                ),
              ),
            if (widget.isOnboarding)
              TextButton(
                onPressed: _continueFree,
                child: const Text(
                  "Continuer gratuitement",
                  style: TextStyle(color: _primary),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
