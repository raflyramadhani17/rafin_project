import 'dart:typed_data';

import 'package:file_picker/file_picker.dart' as fp;
import 'package:flutter/material.dart';
import 'package:printing/printing.dart' as printing;

import '../../core/theme/app_colors.dart';
import '../../services/finance_scope.dart';
import '../../services/receipt_pdf.dart';
import '../../widgets/common.dart';

/// Pratinjau struk PDF satu transaksi + tombol Simpan, Bagikan, Cetak.
class ReceiptScreen extends StatefulWidget {
  final int transactionId;
  const ReceiptScreen({super.key, required this.transactionId});

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  ReceiptData? _data;
  Future<Uint8List>? _pdf;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_pdf != null) return;
    // Struk dibuat sekali saat halaman dibuka.
    final store = FinanceScope.read(context);
    final t = store.transactionById(widget.transactionId);
    if (t == null) return;
    _data = ReceiptData(
      transaction: t,
      walletName: store.walletName(t.walletId),
      ownerName: store.profile.name,
      printedAt: DateTime.now(),
    );
    _pdf = ReceiptPdf.build(_data!);
  }

  Future<void> _run(Future<void> Function(Uint8List bytes) action) async {
    if (_busy || _pdf == null) return;
    setState(() => _busy = true);
    try {
      await action(await _pdf!);
    } catch (e) {
      if (mounted) showMessage(context, 'Gagal memproses struk: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _save() => _run((bytes) async {
        final path = await fp.FilePicker.platform.saveFile(
          dialogTitle: 'Simpan struk',
          fileName: _data!.fileName,
          type: fp.FileType.custom,
          allowedExtensions: const ['pdf'],
          bytes: bytes,
        );
        if (!mounted) return;
        if (path != null) showMessage(context, 'Struk disimpan.');
      });

  Future<void> _share() => _run((bytes) async {
        await printing.Printing.sharePdf(bytes: bytes, filename: _data!.fileName);
      });

  Future<void> _print() => _run((bytes) async {
        await printing.Printing.layoutPdf(
          name: _data!.fileName,
          onLayout: (_) async => bytes,
        );
      });

  @override
  Widget build(BuildContext context) {
    if (_pdf == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Struk Transaksi')),
        body: const EmptyState(
          icon: Icons.search_off_rounded,
          message: 'Transaksi tidak ditemukan.',
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Struk Transaksi'),
        actions: [
          IconButton(
            tooltip: 'Cetak',
            onPressed: _busy ? null : _print,
            icon: const Icon(Icons.print_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: printing.PdfPreview(
              build: (_) => _pdf!,
              useActions: false,
              canChangePageFormat: false,
              canChangeOrientation: false,
              canDebug: false,
              pdfFileName: _data!.fileName,
              maxPageWidth: 520,
              scrollViewDecoration:
                  const BoxDecoration(color: AppColors.background),
              loadingWidget: const Center(child: CircularProgressIndicator()),
              onError: (context, error) => Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('Struk gagal ditampilkan: $error',
                      textAlign: TextAlign.center),
                ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
              decoration: const BoxDecoration(
                color: AppColors.white,
                border: Border(top: BorderSide(color: AppColors.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _busy ? null : _save,
                      icon: const Icon(Icons.download_rounded),
                      label: const Text('Simpan'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.emeraldDark,
                        minimumSize: const Size.fromHeight(52),
                        side: const BorderSide(color: AppColors.emeraldDark),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: _busy ? null : _share,
                      icon: const Icon(Icons.share_rounded),
                      label: const Text('Bagikan'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
