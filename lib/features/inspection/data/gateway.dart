import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:http/http.dart' as http;

import '../domain/reports.dart';

class SubmissionException implements Exception {
  const SubmissionException(this.issue);
  final InspectionIssue issue;
}

bool allowedEndpoint(Uri endpoint, {required bool allowLocal}) =>
    endpoint.userInfo.isEmpty &&
    endpoint.host.isNotEmpty &&
    !endpoint.hasFragment &&
    (endpoint.scheme == 'https' ||
        (allowLocal &&
            endpoint.scheme == 'http' &&
            const {
              '127.0.0.1',
              'localhost',
              '10.0.2.2',
            }.contains(endpoint.host)));

class RestInspectionGateway implements InspectionGateway {
  RestInspectionGateway(this.client, this.endpoint, {required this.allowLocal});
  final http.Client client;
  final Uri endpoint;
  final bool allowLocal;
  static const _timeout = Duration(seconds: 18);

  @override
  bool get demo => false;

  Future<http.Response> _send(http.Request request) {
    request.followRedirects = false;
    return (() async => http.Response.fromStream(
      await client.send(request),
    ))().timeout(_timeout);
  }

  Future<Map<String, Object?>> _api(
    String path,
    String key, {
    Map<String, Object?>? body,
  }) async {
    final request = http.Request(
      body == null ? 'GET' : 'POST',
      endpoint.resolve(path),
    );
    request.headers['authorization'] = 'Bearer $key';
    if (body != null) {
      request.headers['content-type'] = 'application/json';
      request.body = jsonEncode(body);
    }
    final response = await _send(request);
    if (response.statusCode >= 500) {
      throw const SubmissionException(InspectionIssue.unavailable);
    }
    if (response.statusCode == 401 || response.statusCode == 403) {
      throw const SubmissionException(InspectionIssue.unauthorized);
    }
    if (response.statusCode == 409 || response.statusCode == 422) {
      throw const SubmissionException(InspectionIssue.conflict);
    }
    if (response.statusCode != 200) {
      throw const SubmissionException(InspectionIssue.invalid);
    }
    return object(jsonDecode(utf8.decode(response.bodyBytes)));
  }

  Future<Result<T>> _guard<T>(Future<T> Function() action) async {
    try {
      return Success(await action());
    } on SubmissionException catch (error) {
      return Failure(error.issue);
    } on Exception {
      return const Failure(InspectionIssue.unavailable);
    }
  }

  @override
  Future<Result<void>> connect(String key) => _guard(() async {
    final session = await _api('v1/session', key);
    if (session['ok'] != true) throw const FormatException('Invalid session');
  });

  @override
  Future<Result<Receipt>> submit(Report report, Uint8List photo, String? key) =>
      _guard(() async {
        if (key == null) {
          throw const SubmissionException(InspectionIssue.unauthorized);
        }
        final prepared = await _api('v1/prepare', key, body: report.request());
        final stage = field<String>(prepared, 'stage');
        final Map<String, Object?> result;
        switch (stage) {
          case 'submitted':
            result = prepared;
          case 'upload':
            await _upload(prepared, photo, report.evidence!);
            result = await _api('v1/complete', key, body: {'id': report.id});
          case 'ready':
            result = await _api('v1/complete', key, body: {'id': report.id});
          default:
            throw const FormatException('Unknown upload stage');
        }
        final receipt = Receipt.fromJson(object(result['receipt']));
        if (receipt.id != report.id) {
          throw const SubmissionException(InspectionIssue.conflict);
        }
        return receipt;
      });

  Future<void> _upload(
    Map<String, Object?> ticket,
    Uint8List photo,
    Evidence evidence,
  ) async {
    final url = Uri.parse(field(ticket, 'url'));
    if (!allowedEndpoint(url, allowLocal: allowLocal)) {
      throw const FormatException('Invalid upload URL');
    }
    final signed = object(ticket['headers']);
    final expected = {
      'content-type': 'image/jpeg',
      'content-length': '${evidence.bytes}',
      'if-none-match': '*',
      'x-amz-checksum-sha256': evidence.sha256,
    };
    if (signed.length != expected.length ||
        expected.entries.any((entry) => signed[entry.key] != entry.value)) {
      throw const FormatException('Unexpected signed headers');
    }
    final request = http.Request('PUT', url)..bodyBytes = photo;
    request.headers.addAll(expected);
    final response = await _send(request);
    switch (response.statusCode) {
      case 200 || 204 || 412:
        return;
      case 401 || 403:
        throw const SubmissionException(InspectionIssue.expired);
      default:
        throw const SubmissionException(InspectionIssue.unavailable);
    }
  }
}

class DemoInspectionGateway implements InspectionGateway {
  bool online = true;
  final _receipts = <String, Receipt>{};

  @override
  bool get demo => true;

  @override
  Future<Result<void>> connect(String key) async => const Success(null);

  @override
  Future<Result<Receipt>> submit(
    Report report,
    Uint8List photo,
    String? key,
  ) async {
    if (!online) return const Failure(InspectionIssue.unavailable);
    return Success(
      _receipts.putIfAbsent(
        report.id,
        () => Receipt(report.id, DateTime.now().toUtc()),
      ),
    );
  }
}
