// lib/pages/stats_page.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:shopping_list_app/db/database_helper.dart';

class StatsPage extends StatefulWidget {
  const StatsPage({super.key});
  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  Future<Map<String, int>>? _future;

  @override
  void initState() {
    super.initState();
    _future = DatabaseHelper.instance.getPurchasedCountByCategory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('آمار خریدها'),
      ),
      body: FutureBuilder<Map<String, int>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError) {
            return Center(child: Text('خطا: ${snap.error}'));
          }
          final data = snap.data ?? {};
          if (data.isEmpty) {
            return const Center(child: Text('اطلاعات خریدی برای نمایش وجود ندارد.'));
          }

          final total = data.values.fold<int>(0, (p, e) => p + e);
          int idx = 0;
          final colors = <Color>[
            Colors.teal,
            Colors.orange,
            Colors.blue,
            Colors.purple,
            Colors.green,
            Colors.red,
            Colors.brown,
            Colors.indigo,
          ];

          final sections = data.entries.map((e) {
            final value = e.value;
            final color = colors[idx % colors.length];
            final s = PieChartSectionData(
              color: color,
              value: value.toDouble(),
              title: '${((value / total) * 100).toStringAsFixed(0)}%',
              radius: 60,
              titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            );
            idx++;
            return s;
          }).toList();

          // برای legend دوباره idx را ریست می‌کنیم
          idx = 0;

          return Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                SizedBox(
                  height: 220,
                  child: PieChart(
                    PieChartData(
                      sections: sections,
                      centerSpaceRadius: 36,
                      sectionsSpace: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: ListView(
                    children: data.entries.map((e) {
                      final color = colors[idx % colors.length];
                      final count = e.value;
                      final percent = total > 0 ? (count / total) * 100 : 0.0;
                      final widget = ListTile(
                        leading: CircleAvatar(backgroundColor: color, radius: 12),
                        title: Text(e.key),
                        subtitle: Text('$count مورد (${percent.toStringAsFixed(1)}%)'),
                      );
                      idx++;
                      return widget;
                    }).toList(),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
