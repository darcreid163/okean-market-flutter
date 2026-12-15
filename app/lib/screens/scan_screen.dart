import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

class ScanScreen extends StatefulWidget {
  const ScanScreen({super.key});
  @override
  State<ScanScreen> createState() => _ScanState();
}

class _ScanState extends State<ScanScreen> {
  bool finished = false;
  final manual = TextEditingController();
  @override
  void dispose() {
    manual.dispose();
    super.dispose();
  }

  void accept(String? code) {
    final value = code?.trim() ?? '';
    if (finished ||
        !mounted ||
        !RegExp(r'^[0-9A-Za-zА-Яа-яёЁ._/-]{3,48}$').hasMatch(value))
      return;
    finished = true;
    Navigator.pop(context, value);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Сканер товара')),
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: MobileScanner(
              onDetect: (capture) {
                for (final code in capture.barcodes) {
                  if (code.format != BarcodeFormat.qrCode)
                    accept(code.rawValue);
                }
              },
              errorBuilder: (context, error) => const Center(
                child: Text('Камера недоступна. Введите код вручную.'),
              ),
            ),
          ),
          const Padding(
            padding: EdgeInsets.only(top: 12),
            child: Text('Наведите камеру на штрихкод товара'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: manual,
              onSubmitted: accept,
              decoration: InputDecoration(
                labelText: 'Штрихкод или артикул',
                suffixIcon: IconButton(
                  tooltip: 'Найти',
                  icon: const Icon(Icons.search),
                  onPressed: () => accept(manual.text),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
