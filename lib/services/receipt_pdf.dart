import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/utils/formatters.dart';
import '../models/transaction_model.dart';

/// Data yang dicetak di struk. Dipisah dari FinanceStore supaya mudah dites.
class ReceiptData {
  final TransactionModel transaction;
  final String walletName;
  final String ownerName;
  final DateTime printedAt;

  const ReceiptData({
    required this.transaction,
    required this.walletName,
    required this.ownerName,
    required this.printedAt,
  });

  String get fileName => 'Struk_${transaction.number}.pdf';
}

/// Membuat struk PDF satu transaksi.
class ReceiptPdf {
  ReceiptPdf._();

  // Warna sama dengan AppColors (tanpa import Flutter).
  static const _emerald = PdfColor.fromInt(0xFF10B981);
  static const _emeraldDark = PdfColor.fromInt(0xFF059669);
  static const _darkGreen = PdfColor.fromInt(0xFF064E3B);
  static const _mintSoft = PdfColor.fromInt(0xFFECFDF5);
  static const _border = PdfColor.fromInt(0xFFE3EFEA);
  static const _textPrimary = PdfColor.fromInt(0xFF0F2A22);
  static const _textSecondary = PdfColor.fromInt(0xFF6B7F77);
  static const _income = PdfColor.fromInt(0xFF10B981);
  static const _expense = PdfColor.fromInt(0xFFEF4444);

  /// Lebar struk 105 mm (setengah A4), tinggi menyesuaikan isi.
  static const PdfPageFormat pageFormat = PdfPageFormat(
    105 * PdfPageFormat.mm,
    double.infinity,
    marginAll: 8 * PdfPageFormat.mm,
  );

  static Future<Uint8List> build(ReceiptData data) {
    final t = data.transaction;
    final color = t.isIncome ? _income : _expense;
    final sign = t.isIncome ? '+' : '-';

    final doc = pw.Document(
      title: 'Struk ${t.number}',
      author: 'RAFIN',
      creator: 'RAFIN (Rafly Finance)',
    );

    doc.addPage(
      pw.Page(
        pageFormat: pageFormat,
        build: (context) => pw.Container(
          decoration: pw.BoxDecoration(
            color: PdfColors.white,
            border: pw.Border.all(color: _border),
            borderRadius: pw.BorderRadius.circular(10),
          ),
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            crossAxisAlignment: pw.CrossAxisAlignment.stretch,
            children: [
              _header(),
              pw.Padding(
                padding: const pw.EdgeInsets.fromLTRB(14, 16, 14, 4),
                child: pw.Column(
                  children: [
                    pw.Text(
                      t.isIncome ? 'PEMASUKAN' : 'PENGELUARAN',
                      style: const pw.TextStyle(
                        fontSize: 8,
                        letterSpacing: 1.2,
                        color: _textSecondary,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      _safe('$sign${Formatters.rupiah(t.amount)}'),
                      style: pw.TextStyle(
                        fontSize: 20,
                        color: color,
                        fontWeight: pw.FontWeight.bold,
                      ),
                    ),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      _safe(t.title),
                      textAlign: pw.TextAlign.center,
                      style: const pw.TextStyle(
                          fontSize: 10, color: _textPrimary),
                    ),
                  ],
                ),
              ),
              _dashed(),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 14),
                child: pw.Column(
                  children: [
                    _row('No. Transaksi', t.number),
                    _row('Tanggal', Formatters.fullDateWithDay(t.date)),
                    _row('Kategori', t.category),
                    _row('Nominal', Formatters.rupiah(t.amount)),
                    _row('Dompet', data.walletName),
                    _row('Sumber',
                        t.recurringId == null ? 'Manual' : 'Jadwal berulang'),
                  ],
                ),
              ),
              _dashed(),
              pw.Padding(
                padding: const pw.EdgeInsets.symmetric(horizontal: 14),
                child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text('Catatan',
                        style: const pw.TextStyle(
                            fontSize: 8.5, color: _textSecondary)),
                    pw.SizedBox(height: 3),
                    pw.Text(
                      t.hasNote ? _safe(t.note!.trim()) : '-',
                      style: const pw.TextStyle(
                          fontSize: 9.5, color: _textPrimary, lineSpacing: 2),
                    ),
                  ],
                ),
              ),
              pw.SizedBox(height: 12),
              _footer(data),
            ],
          ),
        ),
      ),
    );
    return doc.save();
  }

  static pw.Widget _header() {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: const pw.BoxDecoration(
        gradient: pw.LinearGradient(
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
          colors: [_darkGreen, _emeraldDark],
        ),
        borderRadius: pw.BorderRadius.only(
          topLeft: pw.Radius.circular(10),
          topRight: pw.Radius.circular(10),
        ),
      ),
      child: pw.Row(
        children: [
          logo(30),
          pw.SizedBox(width: 8),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('RAFIN',
                    style: const pw.TextStyle(
                        fontSize: 13,
                        color: PdfColors.white,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 1.5)),
                pw.Text('Rafly Finance',
                    style: const pw.TextStyle(
                        fontSize: 7.5, color: PdfColor.fromInt(0xFFD1FAE5))),
              ],
            ),
          ),
          pw.Text('STRUK TRANSAKSI',
              style: const pw.TextStyle(
                  fontSize: 7.5,
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 0.8)),
        ],
      ),
    );
  }

  /// Logo RAFIN versi PDF: kotak emerald, huruf R, dan panah naik.
  static pw.Widget logo(double size) {
    return pw.Container(
      width: size,
      height: size,
      decoration: pw.BoxDecoration(
        gradient: const pw.LinearGradient(
          begin: pw.Alignment.topLeft,
          end: pw.Alignment.bottomRight,
          colors: [_emerald, _emeraldDark],
        ),
        borderRadius: pw.BorderRadius.circular(size * 0.3),
        border: pw.Border.all(color: PdfColors.white, width: 0.8),
      ),
      child: pw.Stack(
        alignment: pw.Alignment.center,
        children: [
          pw.Text('R',
              style: pw.TextStyle(
                  fontSize: size * 0.55,
                  color: PdfColors.white,
                  fontWeight: pw.FontWeight.bold)),
          pw.Positioned(
            right: size * 0.1,
            bottom: size * 0.12,
            child: pw.CustomPaint(
              size: PdfPoint(size * 0.24, size * 0.18),
              painter: (canvas, s) {
                // Koordinat PDF: titik (0,0) di kiri bawah.
                canvas
                  ..setStrokeColor(PdfColors.white)
                  ..setLineWidth(size * 0.035)
                  ..setLineCap(PdfLineCap.round)
                  ..setLineJoin(PdfLineJoin.round)
                  ..moveTo(0, 0)
                  ..lineTo(s.x * 0.4, s.y * 0.55)
                  ..lineTo(s.x * 0.6, s.y * 0.35)
                  ..lineTo(s.x, s.y)
                  ..moveTo(s.x * 0.6, s.y)
                  ..lineTo(s.x, s.y)
                  ..lineTo(s.x, s.y * 0.55)
                  ..strokePath();
              },
            ),
          ),
        ],
      ),
    );
  }

  static pw.Widget _row(String label, String value) {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(vertical: 3.5),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.SizedBox(
            width: 62,
            child: pw.Text(label,
                style:
                    const pw.TextStyle(fontSize: 8.5, color: _textSecondary)),
          ),
          pw.Expanded(
            child: pw.Text(
              _safe(value),
              textAlign: pw.TextAlign.right,
              style: const pw.TextStyle(
                  fontSize: 9,
                  color: _textPrimary,
                  fontWeight: pw.FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  /// Garis putus-putus ala struk kasir.
  static pw.Widget _dashed() {
    return pw.Padding(
      padding: const pw.EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: List.generate(
          40,
          (_) => pw.Container(width: 2.5, height: 0.8, color: _border),
        ),
      ),
    );
  }

  static pw.Widget _footer(ReceiptData data) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(10),
      decoration: const pw.BoxDecoration(
        color: _mintSoft,
        borderRadius: pw.BorderRadius.only(
          bottomLeft: pw.Radius.circular(10),
          bottomRight: pw.Radius.circular(10),
        ),
      ),
      child: pw.Column(
        children: [
          pw.Text(_safe('Pemilik: ${data.ownerName}'),
              style: const pw.TextStyle(fontSize: 8, color: _textPrimary)),
          pw.SizedBox(height: 2),
          pw.Text('Dibuat ${printedLabel(data.printedAt)}',
              style: const pw.TextStyle(fontSize: 7.5, color: _textSecondary)),
          pw.SizedBox(height: 4),
          pw.Text('Struk ini dibuat otomatis oleh aplikasi RAFIN.',
              style: const pw.TextStyle(
                  fontSize: 7,
                  color: _textSecondary,
                  fontStyle: pw.FontStyle.italic)),
        ],
      ),
    );
  }

  /// "11 Des 2026, 10.52"
  static String printedLabel(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${Formatters.fullDate(d)}, $h.$m';
  }

  /// Font bawaan PDF (Helvetica) hanya mendukung huruf Latin dasar.
  /// Karakter lain (emoji, aksara non-Latin) diganti supaya PDF tetap terbentuk.
  static String safeText(String text) => _safe(text);

  static String _safe(String text) {
    const replacements = {
      '‘': "'", '’': "'", '“': '"', '”': '"',
      '–': '-', '—': '-', '•': '-', '…': '...',
      ' ': ' ', ' ': ' ',
    };
    final buffer = StringBuffer();
    for (final rune in text.runes) {
      final char = String.fromCharCode(rune);
      final mapped = replacements[char];
      if (mapped != null) {
        buffer.write(mapped);
      } else if (rune == 0x0A || (rune >= 0x20 && rune <= 0x7E) ||
          (rune >= 0xA1 && rune <= 0xFF)) {
        buffer.write(char);
      } else if (rune < 0x20) {
        buffer.write(' ');
      } else {
        // Emoji dan karakter lain yang tidak didukung dilewati.
      }
    }
    return buffer.toString().replaceAll(RegExp(r' {2,}'), ' ').trim();
  }
}
