import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme.dart';
import '../domain/reports.dart';
import 'inspection_app.dart';
import 'reports_cubit.dart';

class ReportPage extends StatefulWidget {
  const ReportPage({required this.id, super.key});
  final String id;

  @override
  State<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends State<ReportPage> {
  var _editor = GlobalKey<_DraftEditorState>();

  @override
  void didUpdateWidget(ReportPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.id != widget.id) _editor = GlobalKey<_DraftEditorState>();
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.id;
    final state = context.watch<ReportsCubit>().state;
    final report = state.report(id);
    final l = strings(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(
          report?.status == ReportStatus.draft ? l.editReport : l.details,
        ),
      ),
      body: report == null
          ? Center(
              child: state.loading
                  ? CircularProgressIndicator(semanticsLabel: l.loading)
                  : Text(l.emptyReports),
            )
          : report.status == ReportStatus.draft
          ? _DraftEditor(key: _editor, report: report)
          : _Review(report: report),
      bottomNavigationBar: report?.status == ReportStatus.draft
          ? _DraftActions(_editor)
          : null,
    );
  }
}

class _DraftEditor extends StatefulWidget {
  const _DraftEditor({required this.report, super.key});
  final Report report;

  @override
  State<_DraftEditor> createState() => _DraftEditorState();
}

class _DraftEditorState extends State<_DraftEditor> {
  final _form = GlobalKey<FormState>();
  late final _site = TextEditingController(text: widget.report.site);
  late final _notes = TextEditingController(text: widget.report.notes);
  late var _category = widget.report.category;
  late var _severity = widget.report.severity;
  Report get _edited => widget.report.revise(
    site: _site.text,
    notes: _notes.text,
    category: _category,
    severity: _severity,
  );

  @override
  void dispose() {
    _site.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _attach(PhotoKind kind) async {
    final l = strings(context);
    FocusScope.of(context).unfocus();
    final report = kind == PhotoKind.sample
        ? _edited.revise(
            site: _site.text.trim().isEmpty ? l.sampleSite : _site.text,
            notes: _notes.text.trim().isEmpty ? l.sampleNotes : _notes.text,
          )
        : _edited;
    final result = await context.read<ReportsCubit>().attach(report, kind);
    if (!mounted) return;
    switch (result) {
      case Success(:final value):
        if (kind == PhotoKind.sample) {
          _site.text = value.site;
          _notes.text = value.notes;
        }
      case Failure(:final issue):
        notify(context, l.forIssue(issue));
    }
  }

  Future<void> _submit({required bool queue}) async {
    final l = strings(context);
    final cubit = context.read<ReportsCubit>();
    FocusScope.of(context).unfocus();
    if (queue && (!_form.currentState!.validate() || !_edited.ready)) {
      notify(context, l.invalid);
      return;
    }
    final result = queue
        ? await cubit.enqueue(_edited)
        : await cubit.saveDraft(_edited);
    if (!mounted) return;
    switch (result) {
      case Success():
        if (queue) {
          context.go('/queue');
          notify(context, l.reportQueued);
        } else {
          notify(context, l.draftSaved);
        }
      case Failure(:final issue):
        notify(context, l.forIssue(issue));
    }
  }

  Future<void> _discard() async {
    final l = strings(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.discard),
        content: Text(l.discardPrompt),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.discard),
          ),
        ],
      ),
    );
    if (!mounted || confirmed != true) return;
    final result = await context.read<ReportsCubit>().discard(widget.report.id);
    if (!mounted) return;
    switch (result) {
      case Success():
        context.go('/');
      case Failure(:final issue):
        notify(context, l.forIssue(issue));
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final cubit = context.watch<ReportsCubit>();
    final busy = cubit.state.busy;
    String? required(String? value) =>
        value == null || value.trim().isEmpty ? l.required : null;
    return Form(
      key: _form,
      child: PageContent(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: StatusBadge(widget.report.status),
          ),
          const SizedBox(height: 14),
          SectionCard(
            icon: Icons.photo_camera_outlined,
            title: l.photo,
            children: [
              if (widget.report.evidence == null)
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.surfaceContainer,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: Text(l.photoHint)),
                    ],
                  ),
                ),
              if (widget.report.evidence != null)
                EvidenceView(report: widget.report),
              const SizedBox(height: 12),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  OutlinedButton.icon(
                    onPressed: busy ? null : () => _attach(PhotoKind.camera),
                    icon: const Icon(Icons.photo_camera_outlined),
                    label: Text(l.camera),
                  ),
                  OutlinedButton.icon(
                    key: const ValueKey('gallery'),
                    onPressed: busy ? null : () => _attach(PhotoKind.gallery),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: Text(l.gallery),
                  ),
                  if (cubit.demo)
                    TextButton.icon(
                      key: const ValueKey('sample'),
                      onPressed: busy ? null : () => _attach(PhotoKind.sample),
                      icon: const Icon(Icons.auto_awesome_outlined),
                      label: Text(l.sample),
                    ),
                ],
              ),
            ],
          ),
          SectionCard(
            icon: Icons.place_outlined,
            title: l.observation,
            children: [
              TextFormField(
                key: const ValueKey('site'),
                controller: _site,
                readOnly: busy,
                decoration: InputDecoration(
                  labelText: l.site,
                  prefixIcon: const Icon(Icons.location_on_outlined),
                ),
                validator: required,
                maxLength: 80,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
              ),
              TextFormField(
                key: const ValueKey('notes'),
                controller: _notes,
                readOnly: busy,
                decoration: InputDecoration(
                  labelText: l.notes,
                  alignLabelWithHint: true,
                ),
                validator: required,
                maxLength: 1500,
                minLines: 3,
                maxLines: 6,
                textCapitalization: TextCapitalization.sentences,
              ),
            ],
          ),
          SectionCard(
            icon: Icons.label_outline_rounded,
            title: l.classification,
            children: [
              DropdownButtonFormField<Category>(
                initialValue: _category,
                borderRadius: BorderRadius.circular(16),
                decoration: InputDecoration(
                  labelText: l.category,
                  prefixIcon: Icon(categoryIcon(_category)),
                ),
                items: [
                  for (final value in Category.values)
                    DropdownMenuItem(
                      value: value,
                      child: Text(l.forCategory(value)),
                    ),
                ],
                onChanged: busy
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _category = value);
                        }
                      },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<Severity>(
                initialValue: _severity,
                borderRadius: BorderRadius.circular(16),
                decoration: InputDecoration(
                  labelText: l.severity,
                  prefixIcon: Icon(
                    severityIcon(_severity),
                    color: context.field.severity(_severity),
                  ),
                ),
                items: [
                  for (final value in Severity.values)
                    DropdownMenuItem(
                      value: value,
                      child: Text(l.forSeverity(value)),
                    ),
                ],
                onChanged: busy
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() => _severity = value);
                        }
                      },
              ),
            ],
          ),
          Center(
            child: TextButton.icon(
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.error,
              ),
              onPressed: busy ? null : _discard,
              icon: const Icon(Icons.delete_outline_rounded),
              label: Text(l.discard),
            ),
          ),
        ],
      ),
    );
  }
}

class _DraftActions extends StatelessWidget {
  const _DraftActions(this.editor);
  final GlobalKey<_DraftEditorState> editor;

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final busy = context.select((ReportsCubit cubit) => cubit.state.busy);
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerLow,
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (busy) const LinearProgressIndicator(minHeight: 3),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      key: const ValueKey('save'),
                      onPressed: busy
                          ? null
                          : () => editor.currentState?._submit(queue: false),
                      icon: const Icon(Icons.save_outlined),
                      label: Text(l.save),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: FilledButton.icon(
                      key: const ValueKey('enqueue'),
                      onPressed: busy
                          ? null
                          : () => editor.currentState?._submit(queue: true),
                      icon: const Icon(Icons.cloud_upload_outlined),
                      label: Text(l.enqueue),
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

class EvidenceView extends StatefulWidget {
  const EvidenceView({required this.report, super.key});
  final Report report;

  @override
  State<EvidenceView> createState() => _EvidenceViewState();
}

class _EvidenceViewState extends State<EvidenceView> {
  late Future<Uint8List?> _bytes;
  @override
  void initState() {
    super.initState();
    _bytes = context.read<ReportsCubit>().photo(widget.report.id);
  }

  @override
  void didUpdateWidget(EvidenceView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.report.id != widget.report.id ||
        oldWidget.report.evidence?.sha256 != widget.report.evidence?.sha256) {
      _bytes = context.read<ReportsCubit>().photo(widget.report.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    return FutureBuilder(
      future: _bytes,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return LinearProgressIndicator(semanticsLabel: l.loading);
        }
        final bytes = snapshot.data;
        if (bytes == null) return Text(l.noPhoto);
        return ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Image.memory(
            bytes,
            key: const ValueKey('evidence-image'),
            width: double.infinity,
            height: 210,
            fit: BoxFit.cover,
            semanticLabel: l.photo,
          ),
        );
      },
    );
  }
}

class _Review extends StatelessWidget {
  const _Review({required this.report});
  final Report report;

  @override
  Widget build(BuildContext context) {
    final l = strings(context);
    final bloc = context.watch<ReportsCubit>();
    final locales = MaterialLocalizations.of(context);
    String date(DateTime value) =>
        '${locales.formatMediumDate(value.toLocal())} · '
        '${locales.formatTimeOfDay(TimeOfDay.fromDateTime(value.toLocal()))}';
    final theme = Theme.of(context);
    final palette = context.field;
    return PageContent(
      children: [
        Card(
          margin: const EdgeInsets.only(bottom: 14),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                StatusBadge(report.status),
                const SizedBox(height: 12),
                Text(report.site, style: theme.textTheme.headlineSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: [
                    TagPill(
                      icon: categoryIcon(report.category),
                      label: l.forCategory(report.category),
                      color: palette.category(report.category),
                    ),
                    TagPill(
                      icon: severityIcon(report.severity),
                      label: l.forSeverity(report.severity),
                      color: palette.severity(report.severity),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Icon(
                      Icons.schedule_rounded,
                      size: 16,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '${l.observed}  ${date(report.observedAt)}',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        SectionCard(
          icon: Icons.notes_rounded,
          title: l.notes,
          children: [
            SelectableText(
              report.notes,
              style: theme.textTheme.bodyLarge?.copyWith(height: 1.45),
            ),
          ],
        ),
        SectionCard(
          icon: Icons.photo_camera_outlined,
          title: l.photo,
          children: [EvidenceView(report: report)],
        ),
        if (report.receipt case final receipt?)
          Card(
            key: const ValueKey('receipt'),
            margin: const EdgeInsets.only(bottom: 14),
            color: palette.submitted.withValues(alpha: 0.12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.verified_rounded, color: palette.submitted),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l.receipt, style: theme.textTheme.titleMedium),
                        const SizedBox(height: 4),
                        SelectableText(
                          receipt.id,
                          style: theme.textTheme.bodyMedium,
                        ),
                        Text(
                          date(receipt.submittedAt),
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        if (report.status == ReportStatus.queued) ...[
          if (report.issue case final issue?) InlineNotice(l.forIssue(issue)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton.icon(
              icon: const Icon(Icons.sync_rounded),
              onPressed: bloc.state.busy
                  ? null
                  : () async {
                      final result = await bloc.sync(onlyId: report.id);
                      if (result case Failure(:final issue)
                          when context.mounted) {
                        notify(context, l.forIssue(issue));
                      }
                    },
              label: Text(report.issue == null ? l.sync : l.retry),
            ),
          ),
        ],
      ],
    );
  }
}
