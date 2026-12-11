import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/preferences.dart';
import '../../../core/theme.dart';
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
              theme: buildFieldTheme(Brightness.light),
              darkTheme: buildFieldTheme(Brightness.dark),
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
              theme: buildFieldTheme(Brightness.light),
              darkTheme: buildFieldTheme(Brightness.dark),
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
    const selectedIcons = [
      Icons.assignment,
      Icons.cloud_upload,
      Icons.settings,
    ];
    final wide = MediaQuery.sizeOf(context).width >= 760;
    final queued = context.select(
      (ReportsCubit cubit) => cubit.state.queued.length,
    );
    Widget icon(int index, {bool selected = false}) {
      final glyph = Icon(selected ? selectedIcons[index] : icons[index]);
      return index == 1 && queued > 0
          ? Badge(label: Text('$queued'), child: glyph)
          : glyph;
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const FieldMark(),
            const SizedBox(width: 10),
            Flexible(child: Text(l.app, overflow: TextOverflow.ellipsis)),
          ],
        ),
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
                      selectedIcon: icon(i, selected: true),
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
                  selectedIcon: icon(i, selected: true),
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
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        children: children,
      ),
    ),
  );
}

/// The app mark: a checklist on the petrol gradient.
class FieldMark extends StatelessWidget {
  const FieldMark({this.size = 34, super.key});
  final double size;

  @override
  Widget build(BuildContext context) {
    final palette = context.field;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: palette.hero,
        borderRadius: BorderRadius.circular(size * 0.3),
      ),
      child: Icon(
        Icons.fact_check_rounded,
        color: palette.accent,
        size: size * 0.58,
      ),
    );
  }
}

/// Rounded card with an icon-led title for grouping related content.
class SectionCard extends StatelessWidget {
  const SectionCard({required this.children, this.icon, this.title, super.key});
  final IconData? icon;
  final String? title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title case final title?) ...[
              Row(
                children: [
                  if (icon case final icon?) ...[
                    Icon(icon, size: 20, color: theme.colorScheme.primary),
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(title, style: theme.textTheme.titleMedium),
                  ),
                ],
              ),
              const SizedBox(height: 14),
            ],
            ...children,
          ],
        ),
      ),
    );
  }
}

/// Inline notice for errors and background status.
class InlineNotice extends StatelessWidget {
  const InlineNotice(this.message, {super.key});
  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.errorContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Icon(
            Icons.error_outline_rounded,
            size: 20,
            color: colors.onErrorContainer,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(color: colors.onErrorContainer),
            ),
          ),
        ],
      ),
    );
  }
}

/// Small tinted label used for categories and severities.
class TagPill extends StatelessWidget {
  const TagPill({
    required this.label,
    required this.color,
    this.icon,
    super.key,
  });
  final String label;
  final Color color;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon case final icon?) ...[
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
            ],
            Flexible(
              child: Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

IconData categoryIcon(Category category) => switch (category) {
  Category.maintenance => Icons.build_outlined,
  Category.safety => Icons.health_and_safety_outlined,
  Category.quality => Icons.verified_outlined,
};

IconData severityIcon(Severity severity) => switch (severity) {
  Severity.low => Icons.keyboard_double_arrow_down_rounded,
  Severity.medium => Icons.drag_handle_rounded,
  Severity.high => Icons.priority_high_rounded,
};

class StatusBadge extends StatelessWidget {
  const StatusBadge(this.status, {super.key});
  final ReportStatus status;

  @override
  Widget build(BuildContext context) {
    final color = context.field.status(status);
    final symbol = switch (status) {
      ReportStatus.draft => Icons.draw_outlined,
      ReportStatus.queued => Icons.schedule_rounded,
      ReportStatus.submitted => Icons.check_circle_outline_rounded,
    };
    return Container(
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(30),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(symbol, size: 15, color: color),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              strings(context).forStatus(status),
              style: Theme.of(context).textTheme.labelMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w800),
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
    final theme = Theme.of(context);
    final palette = context.field;
    final action = queue
        ? items.isEmpty
              ? null
              : FilledButton.icon(
                  key: const ValueKey('send-queue'),
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.accent,
                    foregroundColor: palette.onAccent,
                  ),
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
                )
        : FilledButton.icon(
            key: const ValueKey('new-report'),
            style: FilledButton.styleFrom(
              backgroundColor: palette.accent,
              foregroundColor: palette.onAccent,
            ),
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
            icon: const Icon(Icons.add_rounded),
            label: Text(l.newReport),
          );
    return PageContent(
      children: [
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            gradient: palette.hero,
            borderRadius: BorderRadius.circular(28),
          ),
          child: Stack(
            children: [
              Positioned(
                right: -26,
                bottom: -34,
                child: Icon(
                  queue ? Icons.cloud_upload_outlined : Icons.engineering,
                  size: 150,
                  color: palette.onHero.withValues(alpha: 0.1),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      queue ? l.queue : l.heading,
                      style: theme.textTheme.headlineMedium?.copyWith(
                        color: palette.onHero,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.reportsCount(items.length),
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: palette.onHeroMuted,
                      ),
                    ),
                    if (action != null) ...[const SizedBox(height: 16), action],
                  ],
                ),
              ),
            ],
          ),
        ),
        if (state.loading || state.activeId != null) ...[
          const SizedBox(height: 14),
          ClipRRect(
            borderRadius: BorderRadius.circular(99),
            child: LinearProgressIndicator(
              semanticsLabel: state.loading ? l.loading : l.sending,
            ),
          ),
        ],
        if (state.issue case final issue?)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: InlineNotice(l.forIssue(issue)),
          ),
        const SizedBox(height: 16),
        if (items.isEmpty && !state.loading)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 34,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  child: Icon(
                    queue
                        ? Icons.cloud_done_outlined
                        : Icons.assignment_outlined,
                    size: 32,
                    color: theme.colorScheme.onPrimaryContainer,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  queue ? l.emptyQueue : l.emptyReports,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        for (final report in items) _ReportCard(report),
      ],
    );
  }
}

class _ReportCard extends StatelessWidget {
  const _ReportCard(this.report);
  final Report report;

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final theme = Theme.of(context);
    final palette = context.field;
    final tint = palette.category(report.category);
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/report/${report.id}'),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: tint.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(categoryIcon(report.category), color: tint),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      report.site.isEmpty ? l.draft : report.site,
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l.forCategory(report.category),
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        StatusBadge(report.status),
                        TagPill(
                          icon: severityIcon(report.severity),
                          label: l.forSeverity(report.severity),
                          color: palette.severity(report.severity),
                        ),
                      ],
                    ),
                    if (report.issue case final issue?)
                      InlineNotice(l.forIssue(issue)),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 4, 4, 16),
          child: Text(
            l.settings,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
        SectionCard(
          icon: Icons.tune_rounded,
          title: l.preferences,
          children: [
            DropdownButtonFormField<ThemeMode>(
              initialValue: preferences.state.theme,
              borderRadius: BorderRadius.circular(16),
              decoration: InputDecoration(
                labelText: l.appearance,
                prefixIcon: const Icon(Icons.palette_outlined),
              ),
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
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              initialValue: preferences.state.language,
              borderRadius: BorderRadius.circular(16),
              decoration: InputDecoration(
                labelText: l.language,
                prefixIcon: const Icon(Icons.translate_rounded),
              ),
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
          ],
        ),
        SectionCard(
          icon: bloc.demo ? Icons.science_outlined : Icons.link_rounded,
          title: bloc.demo ? l.demo : l.connection,
          children: [
            if (bloc.demo)
              SwitchListTile(
                key: const ValueKey('demo-offline'),
                contentPadding: EdgeInsets.zero,
                title: Text(l.simulateOffline),
                value: !state.online,
                onChanged: state.busy
                    ? null
                    : (offline) => bloc.setDemoOnline(!offline),
              )
            else if (state.connected) ...[
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(
                  Icons.check_circle_rounded,
                  color: context.field.submitted,
                ),
                title: Text(l.connected),
              ),
              OutlinedButton.icon(
                onPressed: state.busy
                    ? null
                    : () async {
                        final result = await bloc.disconnect();
                        if (result case Failure(:final issue)
                            when context.mounted) {
                          notify(context, l.forIssue(issue));
                        }
                      },
                icon: const Icon(Icons.link_off_rounded),
                label: Text(l.disconnect),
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
                  prefixIcon: const Icon(Icons.key_outlined),
                  helperText: l.keyHelp,
                  helperMaxLines: 3,
                ),
              ),
              const SizedBox(height: 14),
              FilledButton.icon(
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
                icon: const Icon(Icons.login_rounded),
                label: Text(l.connect),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
