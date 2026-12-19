import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:id8devhub_assessment/core/l10n/app_translations.dart';
import 'package:id8devhub_assessment/domain/entities/visit.dart';
import 'package:id8devhub_assessment/domain/entities/visit_enums.dart';
import 'package:id8devhub_assessment/presentation/widgets/visit_card.dart';

Visit _visit({
  required SyncStatus status,
  List<String> photos = const [],
  String? error,
}) {
  final now = DateTime.now();
  return Visit(
    id: 'abc12345-6789',
    agentId: 'agent_1',
    shopName: 'Patel Superstore',
    outcome: VisitOutcome.orderPlaced,
    note: 'Delivered starter pack',
    visitDate: now,
    createdAt: now,
    updatedAt: now,
    localPhotoPaths: photos,
    photoSyncStatus: photos.isNotEmpty
        ? PhotoSyncStatus.pending
        : PhotoSyncStatus.none,
    syncStatus: status,
    lastError: error,
    nextRetryAt: status == SyncStatus.failed
        ? now.add(const Duration(seconds: 8))
        : null,
  );
}

Widget _wrap(Widget child) => GetMaterialApp(
  translations: AppTranslations(),
  locale: const Locale('en', 'US'),
  home: Scaffold(body: SingleChildScrollView(child: child)),
);

void main() {
  testWidgets('shows Retry upload and error when failed', (tester) async {
    await tester.pumpWidget(
      _wrap(
        VisitCard(
          visit: _visit(
            status: SyncStatus.failed,
            photos: const ['/tmp/a.jpg', '/tmp/b.jpg'],
            error: 'No signal',
          ),
          onEdit: () {},
          onDelete: () {},
          onRetry: () {},
          onOpenImage: () {},
        ),
      ),
    );

    expect(find.text('Patel Superstore'), findsOneWidget);
    expect(find.text('Retry upload'), findsOneWidget);
    expect(find.text('Up to date'), findsNothing);
    expect(find.text('2 photos'), findsOneWidget);
    expect(find.text('No signal'), findsOneWidget);
    // Ensure duplicate full-screen tooltip button is gone.
    expect(find.byTooltip('Full screen image'), findsNothing);
  });

  testWidgets('shows Up to date instead of Re-sync when already synced', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        VisitCard(
          visit: _visit(status: SyncStatus.synced),
          onEdit: () {},
          onDelete: () {},
          onRetry: () {},
          onOpenImage: () {},
        ),
      ),
    );

    expect(find.text('Up to date'), findsOneWidget);
    expect(find.text('Retry upload'), findsNothing);
    expect(find.text('Re-sync'), findsNothing);
  });
}
