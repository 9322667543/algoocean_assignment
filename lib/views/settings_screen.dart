import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  Future<void> _pickAccent(BuildContext context, ThemeProvider prov) async {
    Color pickerColor = prov.accentColor;
    await showDialog(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: const Text('Pick Accent Color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: pickerColor,
              onColorChanged: (c) => pickerColor = c,
              enableAlpha: false,
              showLabel: false,
              pickerAreaHeightPercent: 0.6,
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
               
                MaterialColor found = Colors.primaries.first;
                int best = 1 << 60;
                for (final c in Colors.primaries) {
                  final diff = (c.value - pickerColor.value).abs();
                  if (diff < best) {
                    best = diff;
                    found = c;
                  }
                }
                prov.setAccentColor(found);
                Navigator.pop(ctx);
              },
              child: const Text('Set'),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final prov = context.watch<ThemeProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('Theme Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          RadioListTile<ThemeMode>(
            value: ThemeMode.light,
            groupValue: prov.themeMode,
            title: const Text('Light'),
            onChanged: (v) => prov.setThemeMode(v!),
          ),
          RadioListTile<ThemeMode>(
            value: ThemeMode.dark,
            groupValue: prov.themeMode,
            title: const Text('Dark'),
            onChanged: (v) => prov.setThemeMode(v!),
          ),
          RadioListTile<ThemeMode>(
            value: ThemeMode.system,
            groupValue: prov.themeMode,
            title: const Text('System'),
            onChanged: (v) => prov.setThemeMode(v!),
          ),
          const SizedBox(height: 18),
          const Text('Accent Color', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Row(
            children: [
              CircleAvatar(backgroundColor: prov.accentColor),
              const SizedBox(width: 12),
              ElevatedButton(onPressed: () => _pickAccent(context, prov), child: const Text('Pick Accent Color')),
            ],
          ),
          const SizedBox(height: 24),

    
        ],
      ),
    );
  }
}
