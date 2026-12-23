import "dart:async";

import "package:ente_account_settings/src/account_settings_host.dart";
import "package:ente_components/ente_components.dart";
import "package:ente_frb/active_sessions.dart";
import "package:ente_pure_utils/ente_pure_utils.dart";
import "package:ente_strings/ente_strings.dart";
import "package:logging/logging.dart";
import "package:material_ui/material_ui.dart";

class ActiveSessionsPage extends StatefulWidget {
  const ActiveSessionsPage({super.key});

  @override
  State<ActiveSessionsPage> createState() => _ActiveSessionsPageState();
}

class _ActiveSessionsPageState extends State<ActiveSessionsPage> {
  final _logger = Logger("ActiveSessionsPage");
  List<ActiveSession>? _sessions;

  AccountSettingsHost get _host => AccountSettings.instance.host;

  @override
  void initState() {
    super.initState();
    _fetchActiveSessions().onError((e, s) {
      _logger.severe("failed to fetch active sessions", e, s);
      if (!mounted) return;
      unawaited(
        showErrorBottomSheetComponent<void>(
          context: context,
          title: context.strings.oops,
          message: context.strings.failedToFetchActiveSessions,
          illustration: Image.asset("assets/warning-grey.png"),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final background = dark ? const Color(0xFF14112B) : const Color(0xFFF7F5FF);
    final ink = dark ? Colors.white : const Color(0xFF14112B);
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        elevation: 0,
        scrolledUnderElevation: 0,
        iconTheme: IconThemeData(color: ink),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 32),
        children: [
          Text(
            context.strings.activeSessions,
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.w700,
              color: ink,
            ),
          ),
          const SizedBox(height: 20),
          ..._getBodyChildren(context),
        ],
      ),
    );
  }

  List<Widget> _getBodyChildren(BuildContext context) {
    final sessions = _sessions;
    if (sessions == null) {
      return [
        SizedBox(
          height: MediaQuery.sizeOf(context).height / 2,
          child: const Center(child: LoadingComponent()),
        ),
      ];
    }

    return [
      const SizedBox(height: Spacing.xs),
      for (final session in sessions) _getSessionWidget(session),
    ];
  }

  Widget _getSessionWidget(ActiveSession session) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final ink = dark ? Colors.white : const Color(0xFF14112B);
    const primary = Color(0xFF5B3DF5);
    final lastUsedAt = DateTime.fromMicrosecondsSinceEpoch(session.lastUsedAt);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: dark ? const Color(0xFF211D3D) : Colors.white,
        borderRadius: BorderRadius.circular(22),
        clipBehavior: Clip.antiAlias,
        child: ListTile(
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 8,
          ),
          leading: CircleAvatar(
            backgroundColor: primary.withValues(alpha: 0.12),
            child: const Icon(Icons.devices_outlined, color: primary),
          ),
          title: Text(
            session.isCurrent
                ? context.strings.thisDevice
                : session.prettyUserAgent,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              color: session.isCurrent ? primary : ink,
            ),
          ),
          subtitle: Text(
            "${session.ip}\n${getFormattedTime(lastUsedAt, context: context)}",
            style: TextStyle(color: ink.withValues(alpha: 0.6)),
          ),
          trailing: const Icon(Icons.logout, color: Color(0xFFFF6B58)),
          onTap: () => _showSessionTerminationDialog(session),
        ),
      ),
    );
  }

  Future<void> _terminateSession(ActiveSession session) async {
    final loading = showLoadingComponent(context, context.strings.pleaseWait);
    try {
      await _host.session().revokeActiveSession(id: session.id);
      await _fetchActiveSessions();
      await loading.hide();
    } catch (e, s) {
      await loading.hide();
      _logger.severe("failed to terminate session", e, s);
      if (!mounted) return;
      unawaited(
        showErrorBottomSheetComponent<void>(
          context: context,
          title: context.strings.oops,
          message: context.strings.somethingWentWrongPleaseTryAgain,
          illustration: Image.asset("assets/warning-grey.png"),
        ),
      );
    }
  }

  Future<void> _fetchActiveSessions() async {
    final sessions = await _host.session().listActiveSessions();
    sessions.sort((a, b) => b.lastUsedAt.compareTo(a.lastUsedAt));
    if (mounted) {
      setState(() => _sessions = sessions);
    }
  }

  void _showSessionTerminationDialog(ActiveSession session) {
    final l10n = context.strings;
    final displayedUserAgent = session.userAgent.length > 256
        ? "${session.userAgent.substring(0, 253)}..."
        : session.userAgent;
    final message = session.isCurrent
        ? l10n.thisWillLogYouOutOfThisDevice
        : "${l10n.thisWillLogYouOutOfTheFollowingDevice}\n\n"
              "$displayedUserAgent";

    showBottomSheetComponent<void>(
      context: context,
      builder: (sheetContext) {
        return BottomSheetComponent(
          title: l10n.terminateSession,
          message: message,
          illustration: Image.asset("assets/warning-grey.png"),
          actions: [
            ButtonComponent(
              label: l10n.terminate,
              variant: ButtonComponentVariant.critical,
              onTap: () async {
                Navigator.of(sheetContext).pop();
                if (session.isCurrent) {
                  await _host.logoutThisDevice(context);
                } else {
                  await _terminateSession(session);
                }
              },
            ),
          ],
        );
      },
    );
  }
}
