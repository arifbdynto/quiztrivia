import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/quiz_provider.dart';

class ResultScreen extends StatelessWidget {
  const ResultScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<QuizProvider>();
    final scorePercent = ((provider.score / 10) * 100).round();
    String message;
    Color color;

    if (scorePercent > 80) {
      message = 'Luar Biasa!';
      color = Colors.green;
    } else if (scorePercent < 50) {
      message = 'Coba Lagi!';
      color = Colors.orange;
    } else {
      message = 'Bagus!';
      color = Colors.blue;
    }

    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 700;

    return Scaffold(
      appBar: AppBar(title: const Text('Hasil Kuis')),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF6D5DF6), Color(0xFF3B82F6), Color(0xFF14B8A6)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final cardWidth = constraints.maxWidth > 900 ? 760.0 : (constraints.maxWidth > 600 ? 560.0 : constraints.maxWidth - 32);
              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: cardWidth),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 16, vertical: 24),
                    child: Card(
                      elevation: 10,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      child: Padding(
                        padding: EdgeInsets.all(isWide ? 32 : 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(24),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.12),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(Icons.emoji_events, size: 80, color: color),
                            ),
                            const SizedBox(height: 20),
                            Text(
                              message,
                              style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: color, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Skor akhir Anda: ${provider.score}/10',
                              style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            const SizedBox(height: 8),
                            Text('Persentase: $scorePercent%', style: const TextStyle(color: Color(0xFF6B7280))),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton.icon(
                                style: FilledButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(vertical: 16),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                ),
                                onPressed: () {
                                  provider.resetQuiz();
                                  Navigator.of(context).pushReplacementNamed('/quiz');
                                },
                                icon: const Icon(Icons.restart_alt),
                                label: const Text('Ulangi Kuis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
