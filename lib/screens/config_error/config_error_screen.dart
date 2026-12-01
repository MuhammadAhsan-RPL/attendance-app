import 'package:attendance_app/main.dart';
import 'package:flutter/material.dart';

class ConfigErrorScreen extends StatelessWidget {
  final String errorMessage;

  const ConfigErrorScreen({
    super.key,
    required this.errorMessage,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: kSeedColor,
          brightness: Brightness.light,
        ),
      ),
      home: Scaffold(
        backgroundColor: const Color(0xFFF8F9FA),
        appBar: AppBar(
          title: const Text('Konfigurasi Diperlukan'),
          centerTitle: true,
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3E0),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    color: Color(0xFFFF6D00),
                    size: 48,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Firebase belum dikonfigurasi',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFF1E293B),
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Ikuti langkah-langkah berikut untuk mengonfigurasi Firebase pada aplikasi:',
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF64748B),
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  padding: const EdgeInsets.all(18.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: const [
                      _StepItem(
                        stepNumber: '1',
                        text: 'Pasang Firebase CLI di komputer Anda.',
                      ),
                      Divider(height: 22, color: Color(0xFFF1F5F9)),
                      _StepItem(
                        stepNumber: '2',
                        text: 'Masuk dengan akun Firebase:\nfirebase login',
                      ),
                      Divider(height: 22, color: Color(0xFFF1F5F9)),
                      _StepItem(
                        stepNumber: '3',
                        text:
                            'Aktifkan FlutterFire CLI:\ndart pub global activate flutterfire_cli',
                      ),
                      Divider(height: 22, color: Color(0xFFF1F5F9)),
                      _StepItem(
                        stepNumber: '4',
                        text:
                            'Konfigurasi project Firebase:\nflutterfire configure --project=ID_PROJECT_ANDA',
                      ),
                      Divider(height: 22, color: Color(0xFFF1F5F9)),
                      _StepItem(
                        stepNumber: '5',
                        text: 'Jalankan ulang aplikasi.',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                const Text(
                  'Pesan Error Asli:',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF64748B),
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.red.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.red.shade200),
                  ),
                  child: Text(
                    errorMessage,
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12,
                      color: Colors.red.shade900,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepItem extends StatelessWidget {
  final String stepNumber;
  final String text;

  const _StepItem({
    required this.stepNumber,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 12,
          backgroundColor: const Color(0xFFFF6D00),
          child: Text(
            stepNumber,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
      ],
    );
  }
}
