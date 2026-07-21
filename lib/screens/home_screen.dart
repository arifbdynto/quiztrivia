import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/quiz_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _selectedCategory = 'Sains';

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWide = size.width >= 700;

    return Scaffold(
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
              final maxWidth = constraints.maxWidth;
              final cardWidth = maxWidth > 900 ? 760.0 : (maxWidth > 600 ? 580.0 : maxWidth - 32);

              return Center(
                child: ConstrainedBox(
                  constraints: BoxConstraints(maxWidth: cardWidth),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: isWide ? 24 : 16, vertical: 24),
                    child: Card(
                      elevation: 10,
                      shadowColor: Colors.black26,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(28),
                          gradient: const LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [Colors.white, Color(0xFFF4F7FF)],
                          ),
                        ),
                        padding: EdgeInsets.all(isWide ? 32 : 24),
                        child: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              TweenAnimationBuilder<double>(
                                duration: const Duration(milliseconds: 800),
                                curve: Curves.easeOutBack,
                                tween: Tween(begin: 0.85, end: 1.0),
                                builder: (context, value, child) {
                                  return Transform.scale(scale: value, child: child);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF6D5DF6).withOpacity(0.12),
                                  ),
                                  child: const Icon(Icons.quiz_outlined, size: 90, color: Color(0xFF6D5DF6)),
                                ),
                              ),
                              const SizedBox(height: 20),
                              const Text(
                                'Trivia Quiz',
                                style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Color(0xFF1F2937)),
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'Jawab 10 pertanyaan pilihan ganda dalam 15 detik tiap soal.',
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 15, color: Color(0xFF6B7280), height: 1.5),
                              ),
                              const SizedBox(height: 18),
                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: const [
                                  Chip(label: Text('10 pertanyaan')),
                                  Chip(label: Text('15 detik / soal')),
                                  Chip(label: Text('Responsive')),
                                ],
                              ),
                              const SizedBox(height: 16),
                              const Text(
                                'Pilih kategori',
                                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF374151)),
                              ),
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: RadioListTile<String>(
                                      value: 'Sains',
                                      groupValue: _selectedCategory,
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _selectedCategory = value);
                                        }
                                      },
                                      title: const Text('Sains'),
                                      contentPadding: EdgeInsets.zero,
                                      dense: true,
                                    ),
                                  ),
                                  Expanded(
                                    child: RadioListTile<String>(
                                      value: 'Sejarah Indonesia',
                                      groupValue: _selectedCategory,
                                      onChanged: (value) {
                                        if (value != null) {
                                          setState(() => _selectedCategory = value);
                                        }
                                      },
                                      title: const Text('Sejarah Indonesia'),
                                      contentPadding: EdgeInsets.zero,
                                      dense: true,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 24),
                              SizedBox(
                                width: double.infinity,
                                child: FilledButton.icon(
                                  style: FilledButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(vertical: 16),
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                                  ),
                                  onPressed: () {
                                    final provider = context.read<QuizProvider>();
                                    provider.setCategory(_selectedCategory);
                                    provider.resetQuiz();
                                    Navigator.of(context).pushNamed('/quiz');
                                  },
                                  icon: const Icon(Icons.play_arrow, size: 24),
                                  label: const Text('Mulai Kuis', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                                ),
                              ),
                            ],
                          ),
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
