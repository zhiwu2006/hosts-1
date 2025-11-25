import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  String _selectedLanguage = 'zh';

  @override
  void initState() {
    super.initState();
    // Initialize fields with current state
    ref.read(settingsProvider.future).then((settings) {
      _apiKeyController.text = settings['apiKey'] ?? '';
      if (mounted) {
        setState(() {
          _selectedLanguage = settings['language'] ?? 'zh';
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("设置")),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          const Text("OpenAI Whisper Configuration", style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          TextField(
            controller: _apiKeyController,
            decoration: const InputDecoration(
              labelText: "API Key",
              border: OutlineInputBorder(),
            ),
            onChanged: (value) {
              ref.read(settingsProvider.notifier).setApiKey(value);
            },
          ),
          const SizedBox(height: 20),
          DropdownButtonFormField<String>(
            value: _selectedLanguage,
            decoration: const InputDecoration(
              labelText: "转写语言",
              border: OutlineInputBorder(),
            ),
            items: const [
              DropdownMenuItem(value: "zh", child: Text("中文 (Chinese)")),
              DropdownMenuItem(value: "en", child: Text("英文 (English)")),
              DropdownMenuItem(value: "ja", child: Text("日文 (Japanese)")),
            ],
            onChanged: (value) {
              if (value != null) {
                setState(() => _selectedLanguage = value);
                ref.read(settingsProvider.notifier).setLanguage(value);
              }
            },
          ),
          const SizedBox(height: 20),
          const Text("注意：Internal Audio Recording 仅支持 Android 10+"),
        ],
      ),
    );
  }
}
