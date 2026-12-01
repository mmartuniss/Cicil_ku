import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:cicil_ku/main.dart';
import 'package:cicil_ku/pages/installment_application_page.dart';

void main() {
  Finder fieldByLabel(String label) {
    return find.widgetWithText(TextFormField, label);
  }

  testWidgets('InstallmentApplicationPage berhasil dibuka',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    expect(find.byType(InstallmentApplicationPage), findsOneWidget);
    expect(find.text('Pengajuan Cicilan Elektronik'), findsOneWidget);
    expect(find.text('Formulir Simulasi Cicilan'), findsOneWidget);
    expect(fieldByLabel('NIK'), findsOneWidget);
    expect(fieldByLabel('Nomor WhatsApp'), findsOneWidget);
    expect(fieldByLabel('Harga Barang'), findsOneWidget);
    expect(fieldByLabel('Uang Muka (DP)'), findsOneWidget);
    expect(find.text('3 Bulan'), findsWidgets);
    expect(find.text('6 Bulan'), findsOneWidget);
    expect(find.text('12 Bulan'), findsOneWidget);
  });

  testWidgets('Input kosong tidak menyebabkan crash dan menampilkan error',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final submitButton = find.widgetWithText(
      FilledButton,
      'Hitung Simulasi & Ajukan',
    );
    await tester.ensureVisible(submitButton);
    await tester.tap(submitButton);
    await tester.pumpAndSettle();

    expect(find.text('NIK tidak boleh kosong'), findsOneWidget);
    expect(find.text('Nomor WhatsApp tidak boleh kosong'), findsOneWidget);
    expect(find.text('Harga barang tidak boleh kosong'), findsOneWidget);
    expect(find.text('Uang muka (DP) tidak boleh kosong'), findsOneWidget);
    expect(find.text('-'), findsNWidgets(3));
  });

  testWidgets('Validasi Regex NIK bekerja sesuai aturan 16 digit angka',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final nikField = fieldByLabel('NIK');
    await tester.enterText(nikField, '12345');
    await tester.pump();
    expect(find.text('NIK harus tepat 16 digit angka'), findsOneWidget);

    await tester.enterText(nikField, '320101010101000A');
    await tester.pump();
    expect(find.text('NIK harus tepat 16 digit angka'), findsOneWidget);

    await tester.enterText(nikField, '3201010101010001');
    await tester.pump();
    expect(find.text('NIK harus tepat 16 digit angka'), findsNothing);
  });

  testWidgets('Validasi Regex Nomor WhatsApp bekerja sesuai format Indonesia',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final waField = fieldByLabel('Nomor WhatsApp');
    await tester.enterText(waField, '0211234567');
    await tester.pump();
    expect(
      find.text(
        'Format WhatsApp tidak valid (contoh: 081234567890 atau +6281234567890)',
      ),
      findsOneWidget,
    );

    await tester.enterText(waField, '081234567890');
    await tester.pump();
    expect(
      find.text(
        'Format WhatsApp tidak valid (contoh: 081234567890 atau +6281234567890)',
      ),
      findsNothing,
    );

    await tester.enterText(waField, '+6281234567890');
    await tester.pump();
    expect(
      find.text(
        'Format WhatsApp tidak valid (contoh: 081234567890 atau +6281234567890)',
      ),
      findsNothing,
    );
  });

  testWidgets(
      'Validasi Harga Barang minimal Rp1.000.000 dan DP minimal 20% diperbarui real-time',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    final priceField = fieldByLabel('Harga Barang');
    final dpField = fieldByLabel('Uang Muka (DP)');

    await tester.enterText(priceField, '500000');
    await tester.pump();
    expect(find.text('Harga barang minimal Rp1.000.000'), findsOneWidget);

    await tester.enterText(priceField, '5000000');
    await tester.pump();
    expect(find.text('Harga barang minimal Rp1.000.000'), findsNothing);

    await tester.enterText(dpField, '500000');
    await tester.pump();
    expect(
      find.text('DP minimal 20% dari harga barang (Rp1.000.000)'),
      findsOneWidget,
    );

    // Ubah harga menjadi 10.000.000 -> pesan DP ikut diperbarui menjadi min Rp2.000.000
    await tester.enterText(priceField, '10000000');
    await tester.pump();
    expect(
      find.text('DP minimal 20% dari harga barang (Rp2.000.000)'),
      findsOneWidget,
    );

    // DP valid 20%
    await tester.enterText(dpField, '2000000');
    await tester.pump();
    expect(
      find.text('DP minimal 20% dari harga barang (Rp2.000.000)'),
      findsNothing,
    );

    // DP >= Harga Barang
    await tester.enterText(dpField, '10000000');
    await tester.pump();
    expect(
      find.text('DP tidak boleh lebih besar atau sama dengan harga barang'),
      findsOneWidget,
    );
  });

  testWidgets(
      'Kalkulasi bunga 1,5% per bulan dan perubahan tenor 3, 6, 12 bulan memperbarui simulasi real-time',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.enterText(fieldByLabel('Harga Barang'), '10000000');
    await tester.enterText(fieldByLabel('Uang Muka (DP)'), '2000000');
    await tester.pump();

    // Default tenor 3 bulan: Pokok 8.000.000, Bunga 360.000, Cicilan 2.786.667
    expect(find.text('Rp8.000.000'), findsOneWidget);
    expect(find.text('Rp360.000'), findsOneWidget);
    expect(find.text('Rp2.786.667'), findsOneWidget);

    // Ubah ke tenor 6 bulan: Bunga 720.000, Cicilan 1.453.333
    final chip6 = find.widgetWithText(ChoiceChip, '6 Bulan');
    await tester.ensureVisible(chip6);
    await tester.tap(chip6);
    await tester.pump();

    expect(find.text('Rp8.000.000'), findsOneWidget);
    expect(find.text('Rp720.000'), findsOneWidget);
    expect(find.text('Rp1.453.333'), findsOneWidget);

    // Ubah ke tenor 12 bulan: Bunga 1.440.000, Cicilan 786.667
    final chip12 = find.widgetWithText(ChoiceChip, '12 Bulan');
    await tester.ensureVisible(chip12);
    await tester.tap(chip12);
    await tester.pump();

    expect(find.text('Rp8.000.000'), findsOneWidget);
    expect(find.text('Rp1.440.000'), findsOneWidget);
    expect(find.text('Rp786.667'), findsOneWidget);
  });

  testWidgets('Keyboard Next memindahkan fokus sesuai urutan field',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    await tester.tap(fieldByLabel('NIK'));
    await tester.pump();
    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final waEditable = tester.widget<EditableText>(
      find.descendant(
        of: fieldByLabel('Nomor WhatsApp'),
        matching: find.byType(EditableText),
      ),
    );
    expect(waEditable.focusNode.hasFocus, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final priceEditable = tester.widget<EditableText>(
      find.descendant(
        of: fieldByLabel('Harga Barang'),
        matching: find.byType(EditableText),
      ),
    );
    expect(priceEditable.focusNode.hasFocus, isTrue);

    await tester.testTextInput.receiveAction(TextInputAction.next);
    await tester.pump();

    final dpEditable = tester.widget<EditableText>(
      find.descendant(
        of: fieldByLabel('Uang Muka (DP)'),
        matching: find.byType(EditableText),
      ),
    );
    expect(dpEditable.focusNode.hasFocus, isTrue);
  });
}
