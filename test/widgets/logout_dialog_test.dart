import 'package:attendance_app/screens/home/widgets/logout_dialog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('LogoutConfirmationDialog Widget Tests', () {
    testWidgets(
        'Dialog konfirmasi keluar tampil dengan benar dan tombol Batal menutupnya',
        (tester) async {
      bool confirmCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showLogoutConfirmationDialog(
                    context,
                    onConfirm: () {
                      confirmCalled = true;
                    },
                  );
                },
                child: const Text('Buka Dialog'),
              ),
            ),
          ),
        ),
      );

      // Dialog belum tampil
      expect(find.text('Keluar dari akun?'), findsNothing);

      // Buka dialog
      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();

      // Dialog sekarang tampil
      expect(find.text('Keluar dari akun?'), findsOneWidget);
      expect(
        find.text('Apakah Anda yakin ingin keluar dari akun ini?'),
        findsOneWidget,
      );
      expect(find.text('Batal'), findsOneWidget);
      expect(find.text('Keluar'), findsOneWidget);

      // Tekan tombol Batal
      await tester.tap(find.text('Batal'));
      await tester.pumpAndSettle();

      // Dialog tertutup dan onConfirm tidak terpanggil
      expect(find.text('Keluar dari akun?'), findsNothing);
      expect(confirmCalled, isFalse);
    });

    testWidgets('Menekan tombol Keluar memicu callback onConfirm',
        (tester) async {
      bool confirmCalled = false;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () {
                  showLogoutConfirmationDialog(
                    context,
                    onConfirm: () {
                      confirmCalled = true;
                    },
                  );
                },
                child: const Text('Buka Dialog'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka Dialog'));
      await tester.pumpAndSettle();

      // Tekan tombol Keluar
      await tester.tap(find.text('Keluar'));
      await tester.pumpAndSettle();

      // Dialog tertutup dan onConfirm terpanggil
      expect(find.text('Keluar dari akun?'), findsNothing);
      expect(confirmCalled, isTrue);
    });
  });
}
