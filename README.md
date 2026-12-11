# Field Inspection

Field Inspection is project 15 in the Flutter portfolio. Field crews can document a site condition, attach a photo, and leave the report in an encrypted queue until a connection is available.

[![Field Inspection CI](https://github.com/yunusemrekayadev/field-inspection/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/yunusemrekayadev/field-inspection/actions/workflows/ci.yml)

## Screenshots

### Light theme

| Site reports | Edit draft | Upload queue |
| --- | --- | --- |
| <img src="docs/screenshots/reports.png" width="200" alt="Site reports with the petrol hero, a safety-orange new report button, and report cards with status and severity pills"> | <img src="docs/screenshots/editor.png" width="200" alt="Draft editor with the evidence photo first, observation and classification cards, and a pinned save and queue bar"> | <img src="docs/screenshots/queue.png" width="200" alt="Upload queue with a queued report and the send button"> |

| Report details | Settings | Empty state |
| --- | --- | --- |
| <img src="docs/screenshots/report.png" width="200" alt="Submitted report with category and severity pills, observation, evidence photo, and receipt"> | <img src="docs/screenshots/settings.png" width="200" alt="Settings with preference and demo workspace cards"> | <img src="docs/screenshots/empty.png" width="200" alt="Empty site reports list"> |

### Dark theme

| Site reports | Edit draft | Upload queue |
| --- | --- | --- |
| <img src="docs/screenshots/reports-dark.png" width="200" alt="Site reports with the petrol hero, a safety-orange new report button, and report cards with status and severity pills in the dark theme"> | <img src="docs/screenshots/editor-dark.png" width="200" alt="Draft editor with the evidence photo first, observation and classification cards, and a pinned save and queue bar in the dark theme"> | <img src="docs/screenshots/queue-dark.png" width="200" alt="Upload queue with a queued report and the send button in the dark theme"> |

| Report details | Settings | Empty state |
| --- | --- | --- |
| <img src="docs/screenshots/report-dark.png" width="200" alt="Submitted report with category and severity pills, observation, evidence photo, and receipt in the dark theme"> | <img src="docs/screenshots/settings-dark.png" width="200" alt="Settings with preference and demo workspace cards in the dark theme"> | <img src="docs/screenshots/empty-dark.png" width="200" alt="Empty site reports list in the dark theme"> |

### Turkish

| Saha raporları | Taslağı düzenle | Rapor ayrıntıları (koyu) | Ayarlar (koyu) |
| --- | --- | --- | --- |
| <img src="docs/screenshots/reports-tr.png" width="200" alt="Turkish site reports"> | <img src="docs/screenshots/editor-tr.png" width="200" alt="Turkish draft editor"> | <img src="docs/screenshots/report-tr-dark.png" width="200" alt="Turkish report details in the dark theme"> | <img src="docs/screenshots/settings-tr-dark.png" width="200" alt="Turkish settings in the dark theme"> |

Every screen is also captured as `*-tr.png` and `*-tr-dark.png` in [`docs/screenshots`](docs/screenshots).

## Features

- Record a site, observation, category, and severity. Take a photo or choose one from the device.
- Save drafts, queue complete reports, and retry after an app restart.
- Review a receipt after the backend verifies the uploaded photo.
- Try the sample report and simulated offline mode without an account or backend.
- Use English or Turkish and light, dark, or system appearance. Navigation adapts from a bottom bar on phones to a rail on wider screens.

## Design and theming

The interface uses Material 3 with a deep petrol-teal palette and a high-visibility safety orange accent for the main actions. All tokens live in [`lib/core/theme.dart`](lib/core/theme.dart).

- `buildFieldTheme(Brightness)` derives the color scheme from a petrol seed (`#245C6B`) with tuned cool surfaces and styles cards, chips, filled inputs, buttons, switches, the navigation bar and rail, dialogs, and snack bars in one place.
- The `FieldPalette` theme extension holds the hero gradient, the orange accent, a color for each report status (draft, queued, submitted), each category (maintenance, safety, quality), and each severity (low, medium, high). Each token has a light and a dark value, and widgets read them through `context.field`.
- Report cards show a category icon tile with status and severity pills. The draft editor puts the evidence photo first and keeps Save draft and Add to queue pinned at the bottom of the screen, so the main actions are always one tap away in the field.
- The app follows the system light or dark mode by default, and Settings can force either one. Every screen is designed for both English and Turkish.

## Technology and decisions

| Technology | Role |
| --- | --- |
| Flutter 3.47.7, Dart 3.13.5, Material 3, ARB | Typed Android and iOS UI with localized labels and accessibility semantics. |
| Feature-first layers, Cubit (Bloc), GetIt, go_router | Domain contracts separate IO from the UI. Cubit owns state transitions and serializes operations, GetIt injects adapters, and go_router handles navigation. |
| Isar Community, AES-256-GCM, Flutter Secure Storage | Store encrypted metadata and photos in one local transaction. The OS protects the encryption key and team credential. |
| DynamoDB | Conditional creation binds an ID to its original submission. Conditional completion gives concurrent requests one receipt. |
| Private S3 | Time-limited presigned PUTs upload directly from the device, with a signed checksum and overwrite prevention. The gateway verifies the evidence before completing the report. |
| Node.js 24, AWS SDK, Docker Compose | Run the authenticated gateway against AWS resources or local DynamoDB and RustFS fixtures. |
| flutter_lints, GitHub Actions | Run lints and tests, enforce a 60% Flutter line-coverage gate, and build an Android debug APK. |

The Isar generator constrains the `build_runner` version. Keep the tested Flutter version and lockfiles together when upgrading dependencies.

## Architecture

```mermaid
flowchart LR
    UI["Flutter pages"] --> B["ReportsCubit"]
    B --> I["Domain contracts"]
    I --> L["Isar adapter"]
    I --> G["HTTP adapter"]
    I --> P["Camera/gallery adapter"]
    L --> K["OS secure storage"]
    G --> A["Node API"]
    A --> D["DynamoDB"]
    A --> S["Private S3"]
    G -->|"Presigned PUT"| S
```

1. Resize the photo, strip metadata, and save the report and JPEG locally. The queue entry exists before any request is made.
2. Call `/v1/prepare` for a 120-second upload URL or resume from an earlier attempt.
3. Upload with the signed content headers and call `/v1/complete`. The API verifies byte length, JPEG markers, and SHA-256, then saves the completion timestamp once.
4. Store the receipt locally. After a timeout or expired link, a retry can reuse the uploaded photo or retrieve the existing receipt.

## Data model

```mermaid
erDiagram
    ISAR_REPORT ||--o| ISAR_PHOTO : "shared reportId"
    DYNAMODB_REPORT ||--o| S3_EVIDENCE : "team and report ID"
    ISAR_REPORT {
        int id PK
        string reportId UK
        string encrypted
    }
    ISAR_PHOTO {
        int id PK
        string reportId UK
        string encrypted
    }
    DYNAMODB_REPORT {
        string pk PK "team#reportId"
        string body "normalized report and evidence descriptor"
        string fingerprint "submission SHA-256"
        string state "prepared or submitted"
        string submittedAt "UTC after verification"
    }
    S3_EVIDENCE {
        string objectKey PK "evidence/team/reportId.jpg"
        string mimeType "image/jpeg"
        string checksum "SHA-256"
        int bytes
    }
```

The encrypted report stores its metadata, status, evidence descriptor and any receipt or last failure. The photo and report ciphertexts are bound to their report ID and purpose. The endpoint identifies a device workspace. Each gateway deployment serves one team and namespaces DynamoDB items and S3 objects accordingly.

## Project structure

```text
field-inspection/
├── .github/workflows/ci.yml
├── android/
├── ios/
├── assets/
├── backend/
│   ├── aws.mjs
│   ├── aws.yml
│   ├── compose.yml
│   ├── configure.mjs
│   ├── fixtures/
│   ├── inspection.test.mjs
│   ├── protocol.mjs
│   └── server.mjs
├── integration_test/
├── lib/
│   ├── core/
│   ├── features/inspection/
│   │   ├── data/
│   │   ├── domain/
│   │   └── presentation/
│   ├── l10n/
│   └── main.dart
├── test/
├── tool/
└── pubspec.yaml
```

## Run the demo

Install Flutter 3.47.7 and an Android emulator or device. iOS builds require macOS and Xcode.

```sh
flutter pub get --enforce-lockfile
flutter run
```

Create a report and select **Use sample photo**. Add it to the queue. To test a retry, toggle **Simulate an offline connection** in Settings, try sending, then restore the connection and send it again.

## Run with local storage services

Install Node.js 24 and Docker Compose. Run these commands from the project root.

```sh
npm --prefix backend ci
node backend/configure.mjs --prepare
docker compose --env-file backend/.env -p field-inspection -f backend/compose.yml up -d
node --env-file=backend/.env backend/configure.mjs
```

For Android Emulator, put `INSPECTION_S3_SIGN_ENDPOINT=http://10.0.2.2:19097` in the ignored `backend/.env.emulator` file. This sets the host used in presigned URLs. The gateway keeps its loopback connection for verification.

```sh
node --env-file=backend/.env --env-file-if-exists=backend/.env.emulator backend/server.mjs
```

In another shell, copy the root `.env.example` to an ignored `.env` file, then run:

```sh
flutter run --dart-define-from-file=.env
```

Enter the `INSPECTION_ACCESS_KEY` from `backend/.env` in **Settings → Team access key**, then attach a photo to a report. The app stores the key through the platform's secure storage. Build definitions contain the endpoint and mode.

## Configure AWS

1. Provision `backend/aws.yml` with CloudFormation. Set `INSPECTION_TABLE` and `INSPECTION_BUCKET` from its outputs.
2. Set `AWS_REGION`, `INSPECTION_TEAM`, `INSPECTION_ACCESS_KEY` (32 random bytes encoded as lowercase hex), and the service bind address. Supply these through deployment configuration or a secret manager. Leave local endpoint overrides unset.
3. Grant the service role `dynamodb:GetItem`, `dynamodb:PutItem`, and `dynamodb:UpdateItem` on the table. Grant `s3:ListBucket` on the bucket so missing-object checks can return 404, and `s3:GetObject` and `s3:PutObject` on the team's evidence prefix.
4. Host the gateway behind HTTPS ingress with request-rate limits and access logs that omit credentials and presigned query strings. Point the app's `INSPECTION_API_URL` to that origin.

The CloudFormation stack retains storage resources on deletion. Hosting and team key distribution depend on the deployment. [DynamoDB conditional writes](https://docs.aws.amazon.com/amazondynamodb/latest/developerguide/Expressions.ConditionExpressions.html) · [S3 presigned URLs](https://docs.aws.amazon.com/AmazonS3/latest/userguide/using-presigned-url.html)

## Tests and delivery

```sh
dart run build_runner build
flutter analyze --no-pub
flutter test --no-pub --coverage
dart run tool/check_coverage.dart
npm --prefix backend test
flutter test --no-pub integration_test -d emulator-5554
```

For the full backend test, bring up the fixtures, set `INSPECTION_LIVE_TEST=1`, and run `node --env-file=backend/.env --test backend/inspection.test.mjs`. For the live emulator run, start the gateway and pass `--dart-define-from-file` with an ignored JSON file containing `INSPECTION_BACKEND`, `INSPECTION_API_URL`, and a local fixture `INSPECTION_TEST_KEY`.

Unit and widget tests cover encryption, recovery, retries, HTTP requests, forms, language, and appearance. Android integration reopens a real Isar database. The live path also uploads evidence with a signed URL and retrieves a DynamoDB-backed receipt.

The `dev`, `test`, and `main` branches have matching GitHub environments. A workflow records the verified preview after the quality and integration jobs pass. Download the demo APK from Actions artifacts. Use Conventional Commits, such as `fix: retain verified receipts on retry`.

## Next improvements

Add individual operator identity, access revocation, retention controls, and background synchronization with network and battery constraints.

## Demo evidence

The fictional valve photo in `assets/demo-inspection.png` was created with the built-in ImageGen tool using this prompt:

> Create a realistic field inspection evidence photo for a fictional facilities app. A close documentary view of a yellow-handled shutoff valve on a large painted blue pipe in a clean industrial pump room, with a short streak of orange surface corrosion at a bolted flange. Daylight from a workshop window, ordinary handheld composition, landscape 4:3, enough context to identify the pipe and flange. No people, no company marks, no legible text, no watermark.

## License

[MIT](LICENSE).
