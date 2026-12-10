import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../domain/reports.dart';
import 'inspection_app.dart';
import 'reports_cubit.dart';

class ReportPage extends StatelessWidget {
  const ReportPage({required this.id, super.key});
  final String id;

  @override
  Widget build(BuildContext context) {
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
          ? _DraftEditor(key: ValueKey(id), report: report)
          : _Review(report: report),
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
          StatusBadge(widget.report.status),
          const SizedBox(height: 16),
          TextFormField(
            key: const ValueKey('site'),
            controller: _site,
            readOnly: busy,
            decoration: InputDecoration(labelText: l.site),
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
          const SizedBox(height: 4),
          DropdownButtonFormField<Category>(
            initialValue: _category,
            decoration: InputDecoration(labelText: l.category),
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
                    if (value != null) setState(() => _category = value);
                  },
          ),
          const SizedBox(height: 12),
          DropdownButtonFormField<Severity>(
            initialValue: _severity,
            decoration: InputDecoration(labelText: l.severity),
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
                    if (value != null) setState(() => _severity = value);
                  },
          ),
          const SizedBox(height: 22),
          Text(l.photo, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          if (widget.report.evidence == null) Text(l.photoHint),
          if (widget.report.evidence != null)
            EvidenceView(report: widget.report),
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
                TextButton(
                  key: const ValueKey('sample'),
                  onPressed: busy ? null : () => _attach(PhotoKind.sample),
                  child: Text(l.sample),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (busy) const LinearProgressIndicator(),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              FilledButton.icon(
                key: const ValueKey('enqueue'),
                onPressed: busy ? null : () => _submit(queue: true),
                icon: const Icon(Icons.cloud_upload_outlined),
                label: Text(l.enqueue),
              ),
              OutlinedButton(
                key: const ValueKey('save'),
                onPressed: busy ? null : () => _submit(queue: false),
                child: Text(l.save),
              ),
            ],
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton(
              onPressed: busy ? null : _discard,
              child: Text(l.discard),
            ),
          ),
        ],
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
          borderRadius: BorderRadius.circular(14),
          child: Image.memory(
            bytes,
            key: const ValueKey('evidence-image'),
            width: double.infinity,
            height: 200,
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
    return PageContent(
      children: [
        Text(report.site, style: Theme.of(context).textTheme.headlineMedium),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: StatusBadge(report.status),
        ),
        const SizedBox(height: 12),
        Text(
          '${l.forCategory(report.category)} · ${l.forSeverity(report.severity)}',
        ),
        Text('${l.observed}  ${date(report.observedAt)}'),
        const SizedBox(height: 20),
        Text(l.notes, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 4),
        SelectableText(report.notes),
        const SizedBox(height: 20),
        Text(l.photo, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 8),
        EvidenceView(report: report),
        const SizedBox(height: 16),
        if (report.receipt case final receipt?)
          Card(
            key: const ValueKey('receipt'),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.receipt,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  SelectableText(receipt.id),
                  Text(date(receipt.submittedAt)),
                ],
              ),
            ),
          ),
        if (report.status == ReportStatus.queued) ...[
          if (report.issue case final issue?) Text(l.forIssue(issue)),
          const SizedBox(height: 10),
          Align(
            alignment: Alignment.centerLeft,
            child: FilledButton(
              onPressed: bloc.state.busy
                  ? null
                  : () async {
                      final result = await bloc.sync(onlyId: report.id);
                      if (result case Failure(:final issue)
                          when context.mounted) {
                        notify(context, l.forIssue(issue));
                      }
                    },
              child: Text(report.issue == null ? l.sync : l.retry),
            ),
          ),
        ],
      ],
    );
  }
}
