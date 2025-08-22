import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shopping_list_app/theme_provider.dart';

/// صفحه تنظیمات؛ تغییر تم و فونت
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('حالت تاریک'),
                Switch(
                  value: theme.isDarkMode,
                  onChanged: (_) => theme.toggleTheme(),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text('اندازه فونت'),
            DropdownButton<double>(
              value: theme.fontSize,
              items: const [
                DropdownMenuItem(value: 14.0, child: Text('کوچک')),
                DropdownMenuItem(value: 16.0, child: Text('متوسط')),
                DropdownMenuItem(value: 18.0, child: Text('بزرگ')),
              ],
              onChanged: (v) {
                if (v != null) theme.setFontSize(v);
              },
            ),
            const Spacer(),
            Center(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.arrow_back),
                label: const Text('بازگشت'),
                onPressed: () => Navigator.pop(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}