// Raporlar — oturum çıktılarının özeti (Projeler ekranına yönlendirir)
import 'package:flutter/material.dart';
import '../theme.dart';

class ReportsScreen extends StatelessWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SQLVeyatTheme.background,
      appBar: AppBar(title: const Text('Raporlar')),
      body: const Center(
        child: Text(
          'Oturum kayıtları Projeler sekmesinde.',
          style: TextStyle(color: SQLVeyatTheme.textSecondary),
        ),
      ),
    );
  }
}
