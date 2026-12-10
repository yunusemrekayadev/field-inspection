import 'dart:convert';
import 'dart:typed_data';

import 'package:cryptography/cryptography.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../domain/reports.dart';

class ReportsState {
  const ReportsState({
    this.reports = const [],
    this.busy = false,
    this.loading = true,
    this.connected = false,
    this.online = true,
    this.issue,
    this.activeId,
  });
  final List<Report> reports;
  final bool busy;
  final bool loading;
  final bool connected;
  final bool online;
  final InspectionIssue? issue;
  final String? activeId;

  ReportsState update({
    List<Report>? reports,
    bool? busy,
    bool? loading,
    bool? connected,
    bool? online,
    InspectionIssue? issue,
    String? activeId,
  }) => ReportsState(
    reports: reports ?? this.reports,
    busy: busy ?? this.busy,
    loading: loading ?? this.loading,
    connected: connected ?? this.connected,
    online: online ?? this.online,
    issue: issue,
    activeId: activeId,
  );

  Report? report(String id) =>
      reports.where((report) => report.id == id).firstOrNull;
  List<Report> get queued =>
      reports.where((report) => report.status == ReportStatus.queued).toList();
}

class ReportsCubit extends Cubit<ReportsState> {
  ReportsCubit(
    this.store,
    this.access,
    this.gateway,
    this.picker, {
    this.onDemoConnection,
  }) : super(const ReportsState());
  final ReportStore store;
  final AccessStore access;
  final InspectionGateway gateway;
  final EvidencePicker picker;
  final void Function(bool)? onDemoConnection;
  String? _key;

  bool get demo => gateway.demo;

  void _notify(ReportsState next) {
    if (!isClosed) emit(next);
  }

  Future<void> start() async {
    try {
      _key = await access.read();
      final reports = await store.all();
      _notify(state.update(reports: reports, connected: _key != null || demo));
      final recovered = await picker.recover();
      final report = recovered == null ? null : state.report(recovered.id);
      if (recovered != null && report?.status == ReportStatus.draft) {
        await _storePhoto(report!, recovered.bytes);
      }
      await picker.clearRecovery();
      _notify(state.update(loading: false));
    } on Exception {
      _notify(state.update(loading: false, issue: InspectionIssue.storage));
    }
  }

  Future<Result<T>> _run<T>(Future<Result<T>> Function() action) async {
    if (state.busy || state.loading) {
      return const Failure(InspectionIssue.unavailable);
    }
    _notify(state.update(busy: true));
    try {
      return await action();
    } on Exception {
      return const Failure(InspectionIssue.storage);
    } finally {
      _notify(state.update(busy: false));
    }
  }

  Future<void> _save(Report report, {Uint8List? photo}) async {
    await store.save(report, photo: photo);
    final reports = [
      report,
      ...state.reports.where((item) => item.id != report.id),
    ]..sort((a, b) => b.observedAt.compareTo(a.observedAt));
    _notify(state.update(reports: reports, activeId: state.activeId));
  }

  Future<Result<Report>> createDraft() => _run(() async {
    final report = Report(
      id: newReportId(),
      observedAt: DateTime.now().toUtc(),
    );
    await _save(report);
    return Success(report);
  });

  Future<Result<Report>> saveDraft(Report report) => _run(() async {
    if (state.report(report.id)?.status != ReportStatus.draft ||
        report.status != ReportStatus.draft) {
      return const Failure(InspectionIssue.invalid);
    }
    await _save(report);
    return Success(report);
  });

  Future<Report> _storePhoto(Report report, Uint8List bytes) async {
    final digest = await Sha256().hash(bytes);
    final revised = report.revise(
      evidence: Evidence(bytes.length, base64Encode(digest.bytes)),
    );
    await _save(revised, photo: bytes);
    return revised;
  }

  Future<Result<Report>> attach(Report report, PhotoKind kind) =>
      _run(() async {
        if (state.report(report.id)?.status != ReportStatus.draft ||
            report.status != ReportStatus.draft ||
            (kind == PhotoKind.sample && !demo)) {
          return const Failure(InspectionIssue.invalid);
        }
        await _save(report);
        final result = await picker.pick(report.id, kind);
        switch (result) {
          case Failure(:final issue):
            await picker.clearRecovery();
            return Failure(issue);
          case Success(:final value):
            if (value != null &&
                (value.length < 4 || value.length > maxEvidenceBytes)) {
              await picker.clearRecovery();
              return const Failure(InspectionIssue.invalidPhoto);
            }
            final saved = value == null
                ? report
                : await _storePhoto(report, value);
            await picker.clearRecovery();
            return Success(saved);
        }
      });

  Future<Result<void>> discard(String id) => _run(() async {
    if (state.report(id)?.status != ReportStatus.draft) {
      return const Failure(InspectionIssue.invalid);
    }
    await store.discard(id);
    _notify(
      state.update(
        reports: state.reports.where((item) => item.id != id).toList(),
      ),
    );
    return const Success(null);
  });

  Future<Result<Report>> enqueue(Report report) => _run(() async {
    if (state.report(report.id)?.status != ReportStatus.draft ||
        !report.ready) {
      return const Failure(InspectionIssue.invalid);
    }
    final queued = report.revise(status: ReportStatus.queued);
    await _save(queued);
    return Success(queued);
  });

  Future<Uint8List?> photo(String id) async {
    try {
      return await store.photo(id);
    } on Exception {
      return null;
    }
  }

  Future<Result<void>> connect(String key) => _run(() async {
    if (!validTeamKey(key)) return const Failure(InspectionIssue.invalid);
    final checked = await gateway.connect(key);
    if (checked is Success<void>) {
      await access.write(key);
      _key = key;
      _notify(state.update(connected: true));
    }
    return checked;
  });

  Future<Result<void>> disconnect() => _run(() async {
    await access.write(null);
    _key = null;
    _notify(state.update(connected: demo));
    return const Success(null);
  });

  void setDemoOnline(bool online) {
    onDemoConnection?.call(online);
    _notify(state.update(online: online, activeId: state.activeId));
  }

  Future<Result<void>> sync({String? onlyId}) => _run(() async {
    if (!state.connected) return const Failure(InspectionIssue.unauthorized);
    InspectionIssue? failure;
    final pending = state.queued.reversed.where(
      (report) => onlyId == null || report.id == onlyId,
    );
    for (final report in pending) {
      _notify(state.update(activeId: report.id));
      final bytes = await photo(report.id);
      final result = bytes == null
          ? const Failure<Receipt>(InspectionIssue.storage)
          : await gateway.submit(report, bytes, _key);
      switch (result) {
        case Success(:final value):
          await _save(
            report.revise(status: ReportStatus.submitted, receipt: value),
          );
        case Failure(:final issue):
          failure ??= issue;
          await _save(report.revise(issue: issue));
      }
    }
    return failure == null ? const Success(null) : Failure(failure);
  });
}
