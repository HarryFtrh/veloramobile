import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:velora_mobile/core/config/app_config.dart';
import 'package:velora_mobile/core/config/app_theme.dart';
import 'package:velora_mobile/core/design/tokens.dart';

Widget _wrap(Widget child, {Brightness brightness = Brightness.light}) {
  return MaterialApp(
    theme: AppTheme.build(AppFlavor.fnb, brightness),
    home: Scaffold(body: SafeArea(child: child)),
  );
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  group('Velora UI Template Library', () {
    testWidgets('VeloraPageHeader renders title, subtitle, pill, and action button', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          VeloraPageHeader(
            title: 'Denah Meja',
            subtitle: 'Outlet Utama',
            badge: const VeloraStatusPill(label: 'LIVE'),
            actions: [
              VeloraCircleButton(
                icon: Icons.refresh_rounded,
                tooltip: 'Muat ulang',
                onTap: () => tapped = true,
              ),
            ],
          ),
        ),
      );

      expect(find.text('Denah Meja'), findsOneWidget);
      expect(find.text('Outlet Utama'), findsOneWidget);
      expect(find.text('LIVE'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.refresh_rounded));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('VeloraSurfaceCard renders in Dark Mode and triggers onTap', (tester) async {
      var tapped = false;
      await tester.pumpWidget(
        _wrap(
          VeloraSurfaceCard(
            onTap: () => tapped = true,
            child: const Text('Kartu Ringkasan'),
          ),
          brightness: Brightness.dark,
        ),
      );

      expect(find.text('Kartu Ringkasan'), findsOneWidget);
      await tester.tap(find.text('Kartu Ringkasan'));
      await tester.pump();
      expect(tapped, isTrue);
    });

    testWidgets('VeloraPressScale supports both direct onTap and passive Listener mode', (tester) async {
      var directTapped = false;
      var childTapped = false;

      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              VeloraPressScale(
                onTap: () => directTapped = true,
                child: const Text('Direct Tap'),
              ),
              VeloraPressScale(
                child: InkWell(
                  onTap: () => childTapped = true,
                  child: const Text('Passive Child Tap'),
                ),
              ),
            ],
          ),
        ),
      );

      await tester.tap(find.text('Direct Tap'));
      await tester.pumpAndSettle();
      expect(directTapped, isTrue);

      await tester.tap(find.text('Passive Child Tap'));
      await tester.pumpAndSettle();
      expect(childTapped, isTrue);
    });

    testWidgets('VeloraAlertBanner renders error, warning, info and action callback', (tester) async {
      var retried = false;

      await tester.pumpWidget(
        _wrap(
          Column(
            children: [
              VeloraAlertBanner.error(
                message: 'Koneksi gagal',
                actionLabel: 'Coba Lagi',
                onAction: () => retried = true,
              ),
              const VeloraAlertBanner.warning(
                title: 'Maintenance',
                message: 'Sistem sedang dipelihara',
              ),
              const VeloraAlertBanner.info(
                message: 'Mode offline aktif',
              ),
            ],
          ),
          brightness: Brightness.dark,
        ),
      );

      expect(find.text('Koneksi gagal'), findsOneWidget);
      expect(find.text('Maintenance'), findsOneWidget);
      expect(find.text('Mode offline aktif'), findsOneWidget);

      await tester.tap(find.text('Coba Lagi'));
      await tester.pump();
      expect(retried, isTrue);
    });

    testWidgets('VeloraSearchField debounces input and clears immediately on close button', (tester) async {
      final emitted = <String>[];

      await tester.pumpWidget(
        _wrap(
          VeloraSearchField(
            hintText: 'Cari menu...',
            debounceDuration: const Duration(milliseconds: 120),
            onChanged: emitted.add,
          ),
        ),
      );

      await tester.enterText(find.byType(TextField), 'kopi');
      await tester.pump(const Duration(milliseconds: 60));
      expect(emitted, isEmpty);

      await tester.pump(const Duration(milliseconds: 80));
      expect(emitted, ['kopi']);

      await tester.tap(find.byIcon(Icons.close_rounded));
      await tester.pump();
      expect(emitted, ['kopi', '']);
    });

    testWidgets('VeloraBottomSheet.show opens modal content cleanly', (tester) async {
      await tester.pumpWidget(
        _wrap(
          Builder(
            builder: (ctx) => ElevatedButton(
              onPressed: () {
                VeloraBottomSheet.show<void>(
                  ctx,
                  builder: (_) => const Text('Isi Sheet Velora'),
                );
              },
              child: const Text('Buka Sheet'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Sheet'));
      await tester.pumpAndSettle();
      expect(find.text('Isi Sheet Velora'), findsOneWidget);
    });
  });
}
