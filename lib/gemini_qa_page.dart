import 'package:flutter/material.dart';
import 'ai_service.dart';
import 'firebase_ai_service.dart';

enum AiStatus { empty, loading, success, error }

class GeminiQaPage extends StatefulWidget {
  const GeminiQaPage({super.key, AiService? service})
      : _service = service;

  final AiService? _service;

  @override
  State<GeminiQaPage> createState() => _GeminiQaPageState();
}

class _GeminiQaPageState extends State<GeminiQaPage> {
  late final AiService _service = widget._service ?? FirebaseAiService();
  final _promptController = TextEditingController();

  AiStatus _status = AiStatus.empty;
  String _answer = '';
  String _error = '';

  @override
  void dispose() {
    _promptController.dispose();
    super.dispose();
  }

  void _setError(String message) {
    if (!mounted) return;
    setState(() {
      _error = message;
      _status = AiStatus.error;
    });
  }

  Future<void> _askGemini() async {
    final prompt = _promptController.text.trim();
    if (prompt.isEmpty) {
      _setError('Please type a question before tapping Ask.');
      return;
    }

    setState(() {
      _status = AiStatus.loading;
      _error = '';
    });

    try {
      final reply = await _service.ask(prompt);
      if (!mounted) return;
      setState(() {
        _answer = reply;
        _status = AiStatus.success;
      });
    } on AiException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Something went wrong. Please try again.');
    }
  }

  Widget _buildResultBody() {
    switch (_status) {
      case AiStatus.empty:
        return const Text(
          'Ask a question about rooms, check-in, breakfast, or hotel policies to begin.',
        );
      case AiStatus.loading:
        return const Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2.5),
            ),
            SizedBox(width: 12),
            Text('Asking Gemini...'),
          ],
        );
      case AiStatus.success:
        return SelectableText(_answer);
      case AiStatus.error:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _error,
              style: const TextStyle(color: Color(0xFFB91C1C)),
            ),
            const SizedBox(height: 10),
            OutlinedButton(
              onPressed: _askGemini,
              child: const Text('Try again'),
            ),
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = _status == AiStatus.loading;

    return Scaffold(
      appBar: AppBar(title: const Text('Hotel Gemini Q&A')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextField(
                      controller: _promptController,
                      maxLines: 3,
                      enabled: !isLoading,
                      decoration: const InputDecoration(
                        labelText: 'Your question',
                        hintText: 'e.g., What should I pack for a 2-night stay in Kuala Lumpur?',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: isLoading ? null : _askGemini,
                      icon: const Icon(Icons.auto_awesome),
                      label: Text(isLoading ? 'Asking...' : 'Ask'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: _buildResultBody(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}