import 'dart:convert';

import 'package:flutter/services.dart';

import '../models/guide_chart_models.dart';

class GuideChartsRepository {
  List<GuideChart>? _cache;

  Future<List<GuideChart>> loadCharts() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/guide_charts.json');
    final decoded = jsonDecode(raw) as Map<String, dynamic>;
    final list = ((decoded['charts'] as List?) ?? const [])
        .cast<Map<String, dynamic>>()
        .map(GuideChart.fromJson)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
    _cache = list;
    return list;
  }
}
