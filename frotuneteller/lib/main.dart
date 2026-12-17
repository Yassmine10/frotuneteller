import 'package:flutter/material.dart';

import 'Screens/animation.dart';
import 'services/groq_service.dart';

void main() => runApp(const FortuneTellerApp());

class FortuneTellerApp extends StatelessWidget {
  const FortuneTellerApp({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'AI Fortune Teller',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: const Color(0xFF100D1B),
      colorScheme: const ColorScheme.dark(primary: Color(0xFFB88AEF)),
    ),
    home: const FortuneScreen(),
  );
}

enum FortuneLanguage { english, french, spanish, arabic }

extension FortuneLanguageDetails on FortuneLanguage {
  String get label => switch (this) {
    FortuneLanguage.english => 'English',
    FortuneLanguage.french => 'Français',
    FortuneLanguage.spanish => 'Español',
    FortuneLanguage.arabic => 'العربية',
  };

  String get apiName => switch (this) {
    FortuneLanguage.english => 'English',
    FortuneLanguage.french => 'French',
    FortuneLanguage.spanish => 'Spanish',
    FortuneLanguage.arabic => 'Arabic',
  };
}

class FortuneScreen extends StatefulWidget {
  const FortuneScreen({super.key});

  @override
  State<FortuneScreen> createState() => _FortuneScreenState();
}

class _FortuneScreenState extends State<FortuneScreen> {
  final GroqService _groqService = GroqService();
  FortuneLanguage _selectedLanguage = FortuneLanguage.english;
  String _fortune = '';
  String? _error;
  bool _isLoading = false;

  Future<void> _predict() async {
    if (_isLoading) return;
    setState(() {
      _fortune = '';
      _error = null;
      _isLoading = true;
    });
    try {
      final result = await _groqService.getFortune(_selectedLanguage.apiName);
      if (mounted) setState(() => _fortune = result);
    } catch (error) {
      if (mounted) {
        setState(
          () => _error = error is AIServiceException
              ? error.message
              : 'Please try again.',
        );
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _selectedLanguage == FortuneLanguage.arabic;
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF25163C), Color(0xFF100D1B)],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'AI Fortune Teller',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 36),
                  MagicBall(
                    isLoading: _isLoading,
                    fortune: _fortune,
                    textDirection: isArabic
                        ? TextDirection.rtl
                        : TextDirection.ltr,
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 16),
                    Text(
                      _error!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(color: Colors.redAccent),
                    ),
                  ],
                  const SizedBox(height: 34),
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: FortuneLanguage.values.map((language) {
                      final selected = language == _selectedLanguage;
                      return ChoiceChip(
                        label: Text(language.label),
                        selected: selected,
                        onSelected: _isLoading
                            ? null
                            : (_) =>
                                  setState(() => _selectedLanguage = language),
                        selectedColor: const Color(0xFF8159B2),
                        backgroundColor: const Color(0xFF282233),
                        labelStyle: TextStyle(
                          color: selected ? Colors.white : Colors.white70,
                        ),
                        side: BorderSide.none,
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: _isLoading ? null : _predict,
                      icon: _isLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.auto_awesome),
                      label: Text(
                        _isLoading ? 'Predicting…' : 'Predict My Future',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF8159B2),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
