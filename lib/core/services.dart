import 'dart:convert';

import 'package:cryptography/cryptography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import '../features/inspection/data/evidence_picker.dart';
import '../features/inspection/data/gateway.dart';
import '../features/inspection/data/local_store.dart';
import '../features/inspection/data/rows.dart';
import '../features/inspection/domain/reports.dart';
import '../features/inspection/presentation/reports_cubit.dart';

Future<GetIt> buildServices({EvidencePicker? picker, String? workspace}) async {
  const mode = String.fromEnvironment(
    'INSPECTION_BACKEND',
    defaultValue: 'demo',
  );
  const address = String.fromEnvironment('INSPECTION_API_URL');
  if (mode != 'demo' && mode != 'aws') {
    throw const FormatException('Invalid backend mode');
  }
  final demo = mode == 'demo';
  final uri = demo ? null : Uri.parse(address);
  if (uri != null &&
      (!allowedEndpoint(uri, allowLocal: kDebugMode) ||
          uri.hasQuery ||
          (uri.path.isNotEmpty && uri.path != '/'))) {
    throw const FormatException('Invalid API origin');
  }
  final origin = uri == null ? 'demo' : uri.origin;
  final scope =
      'inspection_${(await Sha256().hash(utf8.encode('$origin:${workspace ?? ''}'))).bytes.take(16).map((octet) => octet.toRadixString(16).padLeft(2, '0')).join()}';
  const storage = FlutterSecureStorage();
  final access = SecureAccessStore(storage, scope);
  final cipher = await access.cipher();
  final directory = await getApplicationSupportDirectory();
  final isar = await Isar.open(
    [DraftRowSchema, EvidenceRowSchema],
    directory: directory.path,
    name: scope,
    inspector: false,
  );
  final services = GetIt.asNewInstance();
  final client = http.Client();
  final demoGateway = demo ? DemoInspectionGateway() : null;
  services
    ..registerSingleton(client, dispose: (client) => client.close())
    ..registerSingleton<ReportStore>(
      IsarReportStore(isar, cipher),
      dispose: (store) => (store as IsarReportStore).close(),
    )
    ..registerSingleton<AccessStore>(access)
    ..registerSingleton<InspectionGateway>(
      demoGateway ??
          RestInspectionGateway(client, uri!, allowLocal: kDebugMode),
    )
    ..registerSingleton<EvidencePicker>(
      picker ?? DeviceEvidencePicker(storage, scope, demo: demo),
    )
    ..registerFactory(
      () => ReportsCubit(
        services(),
        services(),
        services(),
        services(),
        onDemoConnection: demoGateway == null
            ? null
            : (online) => demoGateway.online = online,
      ),
    );
  return services;
}
