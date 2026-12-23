import 'package:flutter/foundation.dart';

enum GuideChartKind {
  flowColumns,
  flowLinear,
  kiahkColumns,
  matrixTable,
  churchPlan,
  compassSigns,
  consecrationDiagram,
  fractionGrid,
  dualTables;

  static GuideChartKind parse(String raw) {
    switch (raw) {
      case 'flow_columns':
        return GuideChartKind.flowColumns;
      case 'flow_linear':
        return GuideChartKind.flowLinear;
      case 'kiahk_columns':
        return GuideChartKind.kiahkColumns;
      case 'matrix_table':
        return GuideChartKind.matrixTable;
      case 'church_plan':
        return GuideChartKind.churchPlan;
      case 'compass_signs':
        return GuideChartKind.compassSigns;
      case 'consecration_diagram':
        return GuideChartKind.consecrationDiagram;
      case 'fraction_grid':
        return GuideChartKind.fractionGrid;
      case 'dual_tables':
        return GuideChartKind.dualTables;
      default:
        return GuideChartKind.flowLinear;
    }
  }
}

@immutable
class GuideNode {
  const GuideNode({
    required this.id,
    required this.label,
    required this.body,
    this.column = 0,
    this.badge = '',
    this.emphasis = false,
    this.meta = '',
  });

  final String id;
  final String label;
  final String body;
  final int column;
  final String badge;
  final bool emphasis;
  final String meta;

  factory GuideNode.fromJson(Map<String, dynamic> json) {
    return GuideNode(
      id: (json['id'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
      body: (json['body'] as String?) ?? '',
      column: (json['column'] as num?)?.toInt() ?? 0,
      badge: (json['badge'] as String?) ?? '',
      emphasis: (json['emphasis'] as bool?) ?? false,
      meta: (json['meta'] as String?) ?? '',
    );
  }
}

@immutable
class GuideEdge {
  const GuideEdge({
    required this.from,
    required this.to,
    this.label = '',
  });

  final String from;
  final String to;
  final String label;

  factory GuideEdge.fromJson(Map<String, dynamic> json) {
    return GuideEdge(
      from: (json['from'] as String?) ?? '',
      to: (json['to'] as String?) ?? '',
      label: (json['label'] as String?) ?? '',
    );
  }
}

@immutable
class GuideChart {
  const GuideChart({
    required this.id,
    required this.order,
    required this.title,
    required this.subtitle,
    required this.kind,
    required this.dense,
    required this.nodes,
    required this.edges,
    required this.notes,
    required this.extra,
  });

  final String id;
  final int order;
  final String title;
  final String subtitle;
  final GuideChartKind kind;
  final bool dense;
  final List<GuideNode> nodes;
  final List<GuideEdge> edges;
  final List<String> notes;
  final Map<String, dynamic> extra;

  /// Concatenated searchable text across title, subtitle, nodes, tables, and notes.
  String get searchableText {
    final buf = StringBuffer()
      ..writeln(title)
      ..writeln(subtitle);
    for (final n in nodes) {
      buf
        ..writeln(n.label)
        ..writeln(n.body)
        ..writeln(n.meta);
    }
    for (final note in notes) {
      buf.writeln(note);
    }
    _appendExtraText(extra, buf);
    return buf.toString();
  }

  static void _appendExtraText(dynamic value, StringBuffer buf) {
    if (value is String) {
      buf.writeln(value);
    } else if (value is List) {
      for (final item in value) {
        _appendExtraText(item, buf);
      }
    } else if (value is Map) {
      for (final v in value.values) {
        _appendExtraText(v, buf);
      }
    }
  }

  factory GuideChart.fromJson(Map<String, dynamic> json) {
    return GuideChart(
      id: (json['id'] as String?) ?? '',
      order: (json['order'] as num?)?.toInt() ?? 0,
      title: (json['title'] as String?) ?? '',
      subtitle: (json['subtitle'] as String?) ?? '',
      kind: GuideChartKind.parse((json['kind'] as String?) ?? ''),
      dense: (json['dense'] as bool?) ?? false,
      nodes: ((json['nodes'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map(GuideNode.fromJson)
          .toList(),
      edges: ((json['edges'] as List?) ?? const [])
          .cast<Map<String, dynamic>>()
          .map(GuideEdge.fromJson)
          .toList(),
      notes: ((json['notes'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      extra: (json['extra'] as Map<String, dynamic>?) ?? const {},
    );
  }
}
