import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/preferences.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/reports.dart';
import 'report_page.dart';
import 'reports_cubit.dart';

extension InspectionStrings on AppLocalizations {
  String forCategory(Category value) => switch (value) {
    Category.maintenance => maintenance,
    Category.safety => safety,
    Category.quality => quality,
  };
  String forSeverity(Severity value) => switch (value) {
    Severity.low => low,
    Severity.medium => medium,
    Severity.high => high,
  };
  String forStatus(ReportStatus value) => switch (value) {
    ReportStatus.draft => draft,
    ReportStatus.queued => queued,
    ReportStatus.submitted => submitted,
  };
  String forIssue(InspectionIssue value) => switch (value) {
    InspectionIssue.invalid => invalid,
    InspectionIssue.invalidPhoto => invalidPhoto,
    InspectionIssue.unavailable => unavailable,
    InspectionIssue.unauthorized => unauthorized,
    InspectionIssue.expired => expired,
    InspectionIssue.conflict => conflict,
    InspectionIssue.storage => storage,
  };
}

AppLocalizations strings(BuildContext context) => AppLocalizations.of(context)!;

void notify(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

ThemeData _theme(Brightness brightness) {
  final colors = ColorScheme.fromSeed(
    seedColor: const Color(0xff295760),
    brightness: brightness,
  );
  return ThemeData(
    colorScheme: colors,
    useMaterial3: true,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
    cardTheme: const CardThemeData(margin: EdgeInsets.zero),
    appBarTheme: AppBarTheme(
      backgroundColor: colors.surface,
      scrolledUnderElevation: 0,
    ),
    navigationBarTheme: const NavigationBarThemeData(height: 68),
  );
}

class InspectionApp extends StatefulWidget {
  const InspectionApp({
    required this.preferences,
    this.createReports,
    super.key,
  });

  final Preferences preferences;
  final ReportsCubit Function()? createReports;

  @override
  State<InspectionApp> createState() => _InspectionAppState();
}

class _InspectionAppState extends State<InspectionApp> {
  late final router = GoRouter(
    routes: [
      ShellRoute(
        builder: (context, state, child) =>
            _Shell(path: state.uri.path, child: child),
        routes: [
          GoRoute(path: '/', builder: (_, _) => const ReportsPage()),
          GoRoute(
            path: '/queue',
            builder: (_, _) => const ReportsPage(queue: true),
          ),
          GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
        ],
      ),
      GoRoute(
        path: '/report/:id',
        builder: (_, state) => ReportPage(id: state.pathParameters['id']!),
      ),
    ],
  );

  @override
  void dispose() {
    router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final factory = widget.createReports;
    return BlocProvider(
      create: (_) => PreferencesCubit(widget.preferences),
      child: BlocBuilder<PreferencesCubit, Preferences>(
        builder: (context, preferences) {
          final locale = Locale(preferences.language);
          if (factory == null) {
            return MaterialApp(
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: _theme(Brightness.light),
              darkTheme: _theme(Brightness.dark),
              themeMode: preferences.theme,
              home: Builder(
                builder: (context) => Scaffold(
                  body: Center(child: Text(strings(context).configError)),
                ),
              ),
            );
          }
          return BlocProvider(
            create: (_) => factory()..start(),
            child: MaterialApp.router(
              onGenerateTitle: (context) => strings(context).app,
              routerConfig: router,
              debugShowCheckedModeBanner: false,
              locale: locale,
              localizationsDelegates: AppLocalizations.localizationsDelegates,
              supportedLocales: AppLocalizations.supportedLocales,
              theme: _theme(Brightness.light),
              darkTheme: _theme(Brightness.dark),
              themeMode: preferences.theme,
            ),
          );
        },
      ),
    );
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.path, required this.child});
  final String path;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    const paths = ['/', '/queue', '/settings'];
    final index = paths.indexOf(path);
    final labels = [l.reports, l.queue, l.settings];
    const icons = [
      Icons.assignment_outlined,
      Icons.cloud_upload_outlined,
      Icons.settings_outlined,
    ];
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final queued = context.select(
      (ReportsCubit cubit) => cubit.state.queued.length,
    );
    Widget icon(int index) => index == 1 && queued > 0
        ? Badge(label: Text('$queued'), child: Icon(icons[index]))
        : Icon(icons[index]);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.app),
        leading: const Icon(Icons.fact_check_outlined),
      ),
      body: wide
          ? Row(
              children: [
                NavigationRail(
                  selectedIndex: index,
                  labelType: NavigationRailLabelType.all,
                  onDestinationSelected: (i) => context.go(paths[i]),
                  destinations: List.generate(
                    labels.length,
                    (i) => NavigationRailDestination(
                      icon: icon(i),
                      label: Text(labels[i]),
                    ),
                  ),
                ),
                const VerticalDivider(width: 1),
                Expanded(child: child),
              ],
            )
          : child,
      bottomNavigationBar: wide
          ? null
          : NavigationBar(
              selectedIndex: index,
              onDestinationSelected: (i) => context.go(paths[i]),
              destinations: List.generate(
                labels.length,
                (i) => NavigationDestination(
                  key: ValueKey('nav-${paths[i]}'),
                  icon: icon(i),
                  label: labels[i],
                ),
              ),
            ),
    );
  }
}

class PageContent extends StatelessWidget {
  const PageContent({required this.children, super.key});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 680),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
        children: children,
      ),
    ),
  );
}

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final (symbol, background, foreground) = switch (status) {
      ReportStatus.draft => (
        Icons.draw_outlined,
        colors.secondaryContainer,
        colors.onSecondaryContainer,
      ),
      ReportStatus.queued => (
        Icons.schedule,
        colors.tertiaryContainer,
        colors.onTertiaryContainer,
      ),
      ReportStatus.submitted => (
        Icons.check_circle_outline,
        colors.primaryContainer,
        colors.onPrimaryContainer,
      ),
    };
    return Container(
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(symbol, size: 16, color: foreground),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              strings(context).forStatus(status),
              style: TextStyle(color: foreground),
            ),
          ),
        ],
      ),
    );
  }
}

class ReportsPage extends StatelessWidget {
  const ReportsPage({this.queue = false, super.key});
  final bool queue;

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final bloc = context.read<ReportsCubit>();
    final state = context.watch<ReportsCubit>().state;
    final items = queue ? state.queued : state.reports;
    return PageContent(
      children: [
        Text(
          queue ? l.queue : l.heading,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 4),
        Text(l.reportsCount(items.length)),
        const SizedBox(height: 18),
        if (!queue)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const ValueKey('new-report'),
              onPressed:
                  state.busy ||
                      state.loading ||
                      state.issue == InspectionIssue.storage
                  ? null
                  : () async {
                      final result = await bloc.createDraft();
                      if (!context.mounted) return;
                      switch (result) {
                        case Success(:final value):
                          context.push('/report/${value.id}');
                        case Failure(:final issue):
                          notify(context, l.forIssue(issue));
                      }
                    },
              icon: const Icon(Icons.add),
              label: Text(l.newReport),
            ),
          ),
        if (queue && items.isNotEmpty)
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              key: const ValueKey('send-queue'),
              onPressed: state.busy || state.loading
                  ? null
                  : () async {
                      final result = await bloc.sync();
                      if (result case Failure(:final issue)
                          when context.mounted) {
                        notify(context, l.forIssue(issue));
                      }
                    },
              icon: const Icon(Icons.cloud_upload_outlined),
              label: Text(l.sendAll),
            ),
          ),
        if (state.loading || state.activeId != null) ...[
          const SizedBox(height: 12),
          LinearProgressIndicator(
            semanticsLabel: state.loading ? l.loading : l.sending,
          ),
        ],
        if (state.issue case final issue?)
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: Text(l.forIssue(issue)),
          ),
        const SizedBox(height: 14),
        if (items.isEmpty && !state.loading)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Row(
                children: [
                  Icon(
                    queue
                        ? Icons.cloud_done_outlined
                        : Icons.assignment_outlined,
                  ),
                  const SizedBox(width: 16),
                  Expanded(child: Text(queue ? l.emptyQueue : l.emptyReports)),
                ],
              ),
            ),
          ),
        for (final report in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/report/${report.id}'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              report.site.isEmpty ? l.draft : report.site,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                          ),
                          const Icon(Icons.chevron_right),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${l.forCategory(report.category)} · ${l.forSeverity(report.severity)}',
                      ),
                      const SizedBox(height: 10),
                      StatusBadge(report.status),
                      if (report.issue case final issue?)
                        Padding(
                          padding: const EdgeInsets.only(top: 8),
                          child: Text(l.forIssue(issue)),
                        ),
                    ],
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _access = TextEditingController();

  @override
  void dispose() {
    _access.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final preferences = context.watch<PreferencesCubit>();
    final bloc = context.watch<ReportsCubit>();
    final state = bloc.state;
    final themeNames = {
      ThemeMode.system: l.system,
      ThemeMode.light: l.light,
      ThemeMode.dark: l.dark,
    };
    return PageContent(
      children: [
        Text(l.settings, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 20),
        DropdownButtonFormField<ThemeMode>(
          initialValue: preferences.state.theme,
          decoration: InputDecoration(labelText: l.appearance),
          items: [
            for (final item in themeNames.entries)
              DropdownMenuItem(value: item.key, child: Text(item.value)),
          ],
          onChanged: (selection) async {
            if (selection != null &&
                !await preferences.setTheme(selection) &&
                context.mounted) {
              notify(context, l.storage);
            }
          },
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<String>(
          initialValue: preferences.state.language,
          decoration: InputDecoration(labelText: l.language),
          items: const [
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'tr', child: Text('Türkçe')),
          ],
          onChanged: (selection) async {
            if (selection != null &&
                !await preferences.setLanguage(selection) &&
                context.mounted) {
              notify(context, l.storage);
            }
          },
        ),
        const SizedBox(height: 24),
        if (bloc.demo) ...[
          Text(l.demo, style: Theme.of(context).textTheme.titleLarge),
          SwitchListTile(
            key: const ValueKey('demo-offline'),
            title: Text(l.simulateOffline),
            value: !state.online,
            onChanged: state.busy
                ? null
                : (offline) => bloc.setDemoOnline(!offline),
          ),
        ] else if (state.connected) ...[
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.check_circle_outline),
            title: Text(l.connected),
          ),
          OutlinedButton(
            onPressed: state.busy
                ? null
                : () async {
                    final result = await bloc.disconnect();
                    if (result case Failure(:final issue)
                        when context.mounted) {
                      notify(context, l.forIssue(issue));
                    }
                  },
            child: Text(l.disconnect),
          ),
        ] else ...[
          TextField(
            key: const ValueKey('team-key'),
            controller: _access,
            obscureText: true,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(
              labelText: l.key,
              helperText: l.keyHelp,
              helperMaxLines: 3,
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            key: const ValueKey('connect'),
            onPressed: state.busy || state.loading
                ? null
                : () async {
                    final key = _access.text.trim();
                    if (!validTeamKey(key)) {
                      notify(context, l.invalidKey);
                      return;
                    }
                    final result = await bloc.connect(key);
                    if (!context.mounted) return;
                    switch (result) {
                      case Success():
                        _access.clear();
                      case Failure(:final issue):
                        notify(context, l.forIssue(issue));
                    }
                  },
            child: Text(l.connect),
          ),
        ],
      ],
    );
  }
}
