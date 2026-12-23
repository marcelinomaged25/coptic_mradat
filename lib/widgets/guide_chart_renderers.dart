import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/guide_chart_models.dart';
import '../theme/app_theme.dart';

/// Strict liturgical chart palette — zero shadows, zero gradients.
/// Light: parchment #F6F1E6, ink #101828, secondary #5B6472, gold #B8912F, oxblood #8C2F2F.
/// Dark: #14161B / #F2EEE4 / #D9B24A.
@immutable
class ChartColors {
  const ChartColors({
    required this.bg,
    required this.surface,
    required this.ink,
    required this.secondary,
    required this.gold,
    required this.oxblood,
    required this.hairline,
    required this.isDark,
  });

  final Color bg;
  final Color surface;
  final Color ink;
  final Color secondary;
  final Color gold;
  final Color oxblood;
  final Color hairline;
  final bool isDark;

  static ChartColors of(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    if (isDark) {
      return const ChartColors(
        bg: Color(0xFF14161B),
        surface: Color(0xFF1B1E25),
        ink: Color(0xFFF2EEE4),
        secondary: Color(0xFFA6AEBC),
        gold: Color(0xFFD9B24A),
        oxblood: Color(0xFFD86060),
        hairline: Color(0xFF2D323E),
        isDark: true,
      );
    }
    return const ChartColors(
      bg: Color(0xFFF6F1E6),
      surface: Color(0xFFFCF9F2),
      ink: Color(0xFF101828),
      secondary: Color(0xFF5B6472),
      gold: Color(0xFFB8912F),
      oxblood: Color(0xFF8C2F2F),
      hairline: Color(0xFFDAD0BA),
      isDark: false,
    );
  }
}

/// Top-level native, selectable, responsive chart widget for all 12 دليل الشماس charts.
class GuideChartCanvas extends StatelessWidget {
  const GuideChartCanvas({
    super.key,
    required this.chart,
    this.forceWide = false,
  });

  final GuideChart chart;

  /// When true (e.g. inside a zoomed pannable wide canvas), forces the tablet/multi-column layout.
  final bool forceWide;

  @override
  Widget build(BuildContext context) {
    final c = ChartColors.of(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = forceWide || constraints.maxWidth >= 600;
        return SelectionArea(
          child: Container(
            color: c.bg,
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ChartTitleHeader(chart: chart, c: c),
                const SizedBox(height: 18),
                _buildBody(context, c, isWide),
                if (chart.notes.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  _NotesBlock(notes: chart.notes, c: c),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBody(BuildContext context, ChartColors c, bool isWide) {
    switch (chart.kind) {
      case GuideChartKind.flowColumns:
        return _FlowColumnsChart(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.flowLinear:
        return _FlowLinearChart(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.kiahkColumns:
        return _KiahkColumnsChart(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.matrixTable:
        return _AgpeyaMatrixTable(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.churchPlan:
        return _ChurchPlanChart(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.compassSigns:
        return _CompassSignsChart(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.consecrationDiagram:
        return _ConsecrationDiagramChart(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.fractionGrid:
        return _FractionGridChart(chart: chart, c: c, isWide: isWide);
      case GuideChartKind.dualTables:
        return _DualFeastsTables(chart: chart, c: c, isWide: isWide);
    }
  }
}

class _ChartTitleHeader extends StatelessWidget {
  const _ChartTitleHeader({required this.chart, required this.c});
  final GuideChart chart;
  final ChartColors c;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            _GoldBadge(text: _arabicNum(chart.order), c: c, size: 30),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                chart.title,
                style: TextStyle(
                  fontFamily: AppTheme.chantFont,
                  fontSize: 21,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                  height: 1.35,
                ),
              ),
            ),
          ],
        ),
        if (chart.subtitle.isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(
            chart.subtitle,
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: 13,
              color: c.secondary,
              height: 1.45,
            ),
          ),
        ],
        const SizedBox(height: 12),
        Container(height: 1.5, color: c.gold),
      ],
    );
  }
}

class _NotesBlock extends StatelessWidget {
  const _NotesBlock({required this.notes, required this.c});
  final List<String> notes;
  final ChartColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.hairline, width: 1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'ملاحظات',
                style: TextStyle(
                  fontFamily: AppTheme.uiFont,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w700,
                  color: c.gold,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(child: Container(height: 1, color: c.gold)),
            ],
          ),
          const SizedBox(height: 10),
          for (int i = 0; i < notes.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            Text(
              notes[i],
              style: TextStyle(
                fontFamily: AppTheme.chantFont,
                fontSize: 15,
                height: 1.7,
                color: c.ink,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _GoldBadge extends StatelessWidget {
  const _GoldBadge({
    required this.text,
    required this.c,
    this.size = 24,
    this.emphasis = false,
  });

  final String text;
  final ChartColors c;
  final double size;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    final bg = emphasis ? c.oxblood : c.gold;
    final fg = c.isDark && !emphasis ? const Color(0xFF14161B) : Colors.white;
    final textWidget = Text(
      text,
      textAlign: TextAlign.center,
      style: TextStyle(
        fontFamily: AppTheme.uiFont,
        fontSize: size * 0.5,
        fontWeight: FontWeight.w700,
        color: fg,
        height: 1.1,
      ),
    );
    if (text.length <= 2) {
      return SizedBox(
        width: size,
        height: size,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(size / 2),
          ),
          child: Center(child: textWidget),
        ),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size / 2),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        child: textWidget,
      ),
    );
  }
}

class _FlowNodeCard extends StatelessWidget {
  const _FlowNodeCard({required this.node, required this.c});
  final GuideNode node;
  final ChartColors c;

  @override
  Widget build(BuildContext context) {
    final borderColor = node.emphasis ? c.oxblood : c.hairline;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(
          color: borderColor,
          width: node.emphasis ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (node.badge.isNotEmpty) ...[
                _GoldBadge(
                  text: node.badge,
                  c: c,
                  size: 24,
                  emphasis: node.emphasis,
                ),
                const SizedBox(width: 8),
              ],
              Expanded(
                child: Text(
                  node.label,
                  style: TextStyle(
                    fontFamily: AppTheme.uiFont,
                    fontSize: 14.5,
                    fontWeight: FontWeight.w700,
                    color: node.emphasis ? c.oxblood : c.ink,
                    height: 1.35,
                  ),
                ),
              ),
              if (node.meta.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: c.gold, width: 1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    node.meta,
                    style: TextStyle(
                      fontFamily: AppTheme.uiFont,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: c.gold,
                    ),
                  ),
                ),
            ],
          ),
          if (node.body.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              node.body,
              style: TextStyle(
                fontFamily: AppTheme.chantFont,
                fontSize: 14.5,
                height: 1.65,
                color: c.secondary,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _VerticalArrow extends StatelessWidget {
  const _VerticalArrow({required this.c, this.up = false});
  final ChartColors c;
  final bool up;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 22,
      child: Center(
        child: CustomPaint(
          size: const Size(16, 20),
          painter: _ArrowPainter(color: c.gold, up: up),
        ),
      ),
    );
  }
}

class _ArrowPainter extends CustomPainter {
  const _ArrowPainter({required this.color, this.up = false});
  final Color color;
  final bool up;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final cx = size.width / 2;
    canvas.drawLine(Offset(cx, 1), Offset(cx, size.height - 2), paint);
    final path = Path();
    if (up) {
      path
        ..moveTo(cx - 5, 7)
        ..lineTo(cx, 1)
        ..lineTo(cx + 5, 7);
    } else {
      path
        ..moveTo(cx - 5, size.height - 7)
        ..lineTo(cx, size.height - 1)
        ..lineTo(cx + 5, size.height - 7);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ArrowPainter oldDelegate) =>
      oldDelegate.color != color || oldDelegate.up != up;
}

// ---------------------------------------------------------------------------
// Chart 1: ترتيب تسبحة العشية (3 columns on tablet, vertical flow on phone)
// ---------------------------------------------------------------------------
class _FlowColumnsChart extends StatelessWidget {
  const _FlowColumnsChart({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final colTitles = ((chart.extra['columnTitles'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final leftBottomToTop = (chart.extra['leftBottomToTop'] as bool?) ?? false;
    final bottomBand = ((chart.extra['bottomBand'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();

    final col0 = chart.nodes.where((n) => n.column == 0).toList();
    final col1 = chart.nodes.where((n) => n.column == 1).toList();
    final col2 = chart.nodes.where((n) => n.column == 2).toList();

    Widget flowWidget;
    if (!isWide) {
      // Phone: clean vertical sequence in liturgical order (1..N)
      flowWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < chart.nodes.length; i++) ...[
            _FlowNodeCard(node: chart.nodes[i], c: c),
            if (i < chart.nodes.length - 1) _VerticalArrow(c: c),
          ],
        ],
      );
    } else {
      // Tablet / Landscape: 3 columns RTL (col0 right, col1 middle, col2 left bottom-to-top)
      final displayCol2 = leftBottomToTop ? col2.reversed.toList() : col2;
      flowWidget = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: _ColumnFlowGroup(
              title: colTitles.isNotEmpty ? colTitles[0] : '',
              nodes: col0,
              c: c,
              arrowUp: false,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _ColumnFlowGroup(
              title: colTitles.length > 1 ? colTitles[1] : '',
              nodes: col1,
              c: c,
              arrowUp: false,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: _ColumnFlowGroup(
              title: colTitles.length > 2 ? colTitles[2] : '',
              nodes: displayCol2,
              c: c,
              arrowUp: leftBottomToTop,
            ),
          ),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        flowWidget,
        if (bottomBand.isNotEmpty) ...[
          const SizedBox(height: 20),
          Container(height: 1, color: c.gold),
          const SizedBox(height: 14),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < bottomBand.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(child: _BandCard(item: bottomBand[i], c: c)),
                ],
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < bottomBand.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _BandCard(item: bottomBand[i], c: c),
                ],
              ],
            ),
        ],
      ],
    );
  }
}

class _ColumnFlowGroup extends StatelessWidget {
  const _ColumnFlowGroup({
    required this.title,
    required this.nodes,
    required this.c,
    required this.arrowUp,
  });
  final String title;
  final List<GuideNode> nodes;
  final ChartColors c;
  final bool arrowUp;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.gold, width: 1.2)),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: c.gold,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        for (int i = 0; i < nodes.length; i++) ...[
          _FlowNodeCard(node: nodes[i], c: c),
          if (i < nodes.length - 1) _VerticalArrow(c: c, up: arrowUp),
        ],
      ],
    );
  }
}

class _BandCard extends StatelessWidget {
  const _BandCard({required this.item, required this.c});
  final Map<String, dynamic> item;
  final ChartColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.hairline, width: 1),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            (item['title'] as String?) ?? '',
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: c.gold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            (item['body'] as String?) ?? '',
            style: TextStyle(
              fontFamily: AppTheme.chantFont,
              fontSize: 14,
              height: 1.65,
              color: c.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Chart 2: مخطط ترتيب تسبحة نصف الليل (24 steps + 3 bottom annotations)
// ---------------------------------------------------------------------------
class _FlowLinearChart extends StatelessWidget {
  const _FlowLinearChart({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final annotations = ((chart.extra['bottomAnnotations'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();

    Widget stepsWidget;
    if (!isWide) {
      stepsWidget = Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (int i = 0; i < chart.nodes.length; i++) ...[
            _FlowNodeCard(node: chart.nodes[i], c: c),
            if (i < chart.nodes.length - 1) _VerticalArrow(c: c),
          ],
        ],
      );
    } else {
      // 3-column flow on tablet
      final perCol = (chart.nodes.length / 3).ceil();
      final cols = [
        chart.nodes.sublist(0, math.min(perCol, chart.nodes.length)),
        if (perCol < chart.nodes.length)
          chart.nodes.sublist(perCol, math.min(perCol * 2, chart.nodes.length))
        else
          <GuideNode>[],
        if (perCol * 2 < chart.nodes.length)
          chart.nodes.sublist(perCol * 2)
        else
          <GuideNode>[],
      ];
      stepsWidget = Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int ci = 0; ci < 3; ci++) ...[
            if (ci > 0) const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = 0; i < cols[ci].length; i++) ...[
                    _FlowNodeCard(node: cols[ci][i], c: c),
                    if (i < cols[ci].length - 1) _VerticalArrow(c: c),
                  ],
                ],
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        stepsWidget,
        if (annotations.isNotEmpty) ...[
          const SizedBox(height: 20),
          Container(height: 1, color: c.gold),
          const SizedBox(height: 12),
          if (isWide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (int i = 0; i < annotations.length; i++) ...[
                  if (i > 0) const SizedBox(width: 12),
                  Expanded(
                    child: _AnnotationCard(item: annotations[i], c: c),
                  ),
                ],
              ],
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (int i = 0; i < annotations.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  _AnnotationCard(item: annotations[i], c: c),
                ],
              ],
            ),
        ],
      ],
    );
  }
}

class _AnnotationCard extends StatelessWidget {
  const _AnnotationCard({required this.item, required this.c});
  final Map<String, dynamic> item;
  final ChartColors c;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          right: BorderSide(color: c.gold, width: 3),
          top: BorderSide(color: c.hairline, width: 1),
          bottom: BorderSide(color: c.hairline, width: 1),
          left: BorderSide(color: c.hairline, width: 1),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            (item['step'] as String?) ?? '',
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              color: c.gold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            (item['detail'] as String?) ?? '',
            style: TextStyle(
              fontFamily: AppTheme.chantFont,
              fontSize: 14.5,
              height: 1.6,
              color: c.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Charts 3 & 4: تسبحة كيهك (3 columns on tablet, stacked sections on phone)
// ---------------------------------------------------------------------------
class _KiahkColumnsChart extends StatelessWidget {
  const _KiahkColumnsChart({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final titles = ((chart.extra['columnTitles'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final cols = [
      chart.nodes.where((n) => n.column == 0).toList(),
      chart.nodes.where((n) => n.column == 1).toList(),
      chart.nodes.where((n) => n.column == 2).toList(),
    ];

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (int ci = 0; ci < 3; ci++) ...[
            if (ci > 0) const SizedBox(width: 14),
            Expanded(
              child: _KiahkColumnBlock(
                title: ci < titles.length ? titles[ci] : '',
                nodes: cols[ci],
                c: c,
              ),
            ),
          ],
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (int ci = 0; ci < 3; ci++) ...[
          if (ci > 0) const SizedBox(height: 18),
          _KiahkColumnBlock(
            title: ci < titles.length ? titles[ci] : '',
            nodes: cols[ci],
            c: c,
          ),
        ],
      ],
    );
  }
}

class _KiahkColumnBlock extends StatelessWidget {
  const _KiahkColumnBlock({
    required this.title,
    required this.nodes,
    required this.c,
  });
  final String title;
  final List<GuideNode> nodes;
  final ChartColors c;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title.isNotEmpty) ...[
          Container(
            padding: const EdgeInsets.only(bottom: 6),
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.gold, width: 1.5)),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: c.gold,
              ),
            ),
          ),
          const SizedBox(height: 10),
        ],
        for (int i = 0; i < nodes.length; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          _FlowNodeCard(node: nodes[i], c: c),
        ],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Chart 5: صلوات السواعي (7×5 table, frozen first column on phone)
// ---------------------------------------------------------------------------
class _AgpeyaMatrixTable extends StatelessWidget {
  const _AgpeyaMatrixTable({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final headers = ((chart.extra['headers'] as List?) ?? const [])
        .map((e) => e.toString())
        .toList();
    final rows = ((chart.extra['rows'] as List?) ?? const [])
        .map((r) => (r as List).map((e) => e.toString()).toList())
        .toList();
    final emphasisToken =
        (chart.extra['emphasisToken'] as String?) ?? 'ثم يقدم الحمل';

    if (headers.isEmpty || rows.isEmpty) return const SizedBox.shrink();

    if (isWide) {
      return Container(
        decoration: BoxDecoration(
          border: Border.all(color: c.hairline, width: 1),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Table(
          border: TableBorder.symmetric(
            inside: BorderSide(color: c.hairline, width: 1),
          ),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          children: [
            TableRow(
              decoration: BoxDecoration(color: c.surface),
              children: [
                for (final h in headers)
                  Padding(
                    padding: const EdgeInsets.all(10),
                    child: Text(
                      h,
                      style: TextStyle(
                        fontFamily: AppTheme.uiFont,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: c.gold,
                      ),
                    ),
                  ),
              ],
            ),
            for (final row in rows)
              TableRow(
                children: [
                  for (int ci = 0; ci < row.length; ci++)
                    Padding(
                      padding: const EdgeInsets.all(10),
                      child: _MatrixCellText(
                        text: row[ci],
                        isFirstCol: ci == 0,
                        emphasisToken: emphasisToken,
                        c: c,
                      ),
                    ),
                ],
              ),
          ],
        ),
      );
    }

    // Phone: Frozen first column on RTL start + horizontally scrollable 4 columns
    const double frozenWidth = 112;
    const double colWidth = 156;
    const double rowHeight = 76;
    const double headerHeight = 52;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            'اسحب الجدول أفقياً لاستعراض جميع الأيام (العمود الأول ثابت)',
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: 11.5,
              color: c.secondary,
            ),
          ),
        ),
        Container(
          decoration: BoxDecoration(
            border: Border.all(color: c.hairline, width: 1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Frozen first column
              SizedBox(
                width: frozenWidth,
                child: Column(
                  children: [
                    Container(
                      height: headerHeight,
                      padding: const EdgeInsets.all(8),
                      alignment: AlignmentDirectional.centerStart,
                      decoration: BoxDecoration(
                        color: c.surface,
                        border: Border(
                          bottom: BorderSide(color: c.gold, width: 1.5),
                          left: BorderSide(color: c.gold, width: 1.2),
                        ),
                      ),
                      child: Text(
                        headers.first,
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: c.gold,
                        ),
                      ),
                    ),
                    for (int ri = 0; ri < rows.length; ri++)
                      Container(
                        height: rowHeight,
                        padding: const EdgeInsets.all(8),
                        alignment: AlignmentDirectional.centerStart,
                        decoration: BoxDecoration(
                          color: c.surface,
                          border: Border(
                            bottom: ri < rows.length - 1
                                ? BorderSide(color: c.hairline, width: 1)
                                : BorderSide.none,
                            left: BorderSide(color: c.gold, width: 1.2),
                          ),
                        ),
                        child: Text(
                          rows[ri].first,
                          style: TextStyle(
                            fontFamily: AppTheme.uiFont,
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                            height: 1.3,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              // Horizontally scrollable remaining columns
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          for (int ci = 1; ci < headers.length; ci++)
                            Container(
                              width: colWidth,
                              height: headerHeight,
                              padding: const EdgeInsets.all(8),
                              alignment: AlignmentDirectional.centerStart,
                              decoration: BoxDecoration(
                                color: c.surface,
                                border: Border(
                                  bottom: BorderSide(color: c.gold, width: 1.5),
                                  left: ci < headers.length - 1
                                      ? BorderSide(color: c.hairline, width: 1)
                                      : BorderSide.none,
                                ),
                              ),
                              child: Text(
                                headers[ci],
                                style: TextStyle(
                                  fontFamily: AppTheme.uiFont,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: c.gold,
                                  height: 1.25,
                                ),
                              ),
                            ),
                        ],
                      ),
                      for (int ri = 0; ri < rows.length; ri++)
                        Row(
                          children: [
                            for (int ci = 1; ci < rows[ri].length; ci++)
                              Container(
                                width: colWidth,
                                height: rowHeight,
                                padding: const EdgeInsets.all(8),
                                alignment: AlignmentDirectional.centerStart,
                                decoration: BoxDecoration(
                                  color: c.bg,
                                  border: Border(
                                    bottom: ri < rows.length - 1
                                        ? BorderSide(
                                            color: c.hairline,
                                            width: 1,
                                          )
                                        : BorderSide.none,
                                    left: ci < rows[ri].length - 1
                                        ? BorderSide(
                                            color: c.hairline,
                                            width: 1,
                                          )
                                        : BorderSide.none,
                                  ),
                                ),
                                child: _MatrixCellText(
                                  text: rows[ri][ci],
                                  isFirstCol: false,
                                  emphasisToken: emphasisToken,
                                  c: c,
                                ),
                              ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _MatrixCellText extends StatelessWidget {
  const _MatrixCellText({
    required this.text,
    required this.isFirstCol,
    required this.emphasisToken,
    required this.c,
  });
  final String text;
  final bool isFirstCol;
  final String emphasisToken;
  final ChartColors c;

  @override
  Widget build(BuildContext context) {
    if (isFirstCol) {
      return Text(
        text,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 13,
          fontWeight: FontWeight.w700,
          color: c.ink,
        ),
      );
    }
    if (!text.contains(emphasisToken)) {
      return Text(
        text,
        style: TextStyle(
          fontFamily: AppTheme.chantFont,
          fontSize: 13,
          color: c.ink,
          height: 1.45,
        ),
      );
    }
    final parts = text.split('|');
    return RichText(
      text: TextSpan(
        style: TextStyle(
          fontFamily: AppTheme.chantFont,
          fontSize: 12.5,
          color: c.ink,
          height: 1.4,
        ),
        children: [
          TextSpan(text: '${parts.first.trim()}\n'),
          TextSpan(
            text: emphasisToken,
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: c.oxblood,
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Charts 6, 7, 9: Architectural Church Plans (CustomPainter + Text widgets)
// ---------------------------------------------------------------------------
class _ChurchPlanChart extends StatelessWidget {
  const _ChurchPlanChart({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final planType = (chart.extra['planType'] as String?) ?? 'directions';

    return LayoutBuilder(
      builder: (context, constraints) {
        final maxW = constraints.maxWidth.isFinite ? constraints.maxWidth : 356.0;
        final planWidth = math.min(maxW, isWide ? 520.0 : 358.0);
        final planHeight = switch (planType) {
          'directions' => isWide ? 390.0 : 370.0,
          'doxology' => isWide ? 490.0 : 450.0,
          _ => isWide ? 470.0 : 435.0,
        };

        return Center(
          child: Container(
            width: planWidth,
            height: planHeight,
            decoration: BoxDecoration(
              color: c.surface,
              border: Border.all(color: c.hairline, width: 1),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _ChurchPlanPainter(planType: planType, c: c),
                  ),
                ),
                if (planType == 'directions')
                  ..._buildDirectionsLabels(c, planWidth, planHeight),
                if (planType == 'doxology')
                  ..._buildDoxologyOverlay(c, planWidth, planHeight),
                if (planType == 'praxis')
                  ..._buildPraxisOverlay(c, planWidth, planHeight),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildDirectionsLabels(ChartColors c, double w, double h) {
    return [
      _posCenter(
        w: w,
        h: h,
        u: 0.50,
        v: 0.10,
        boxW: 90,
        boxH: 30,
        child: _PlanLabel('الشرق', c: c, bold: true, accent: true),
      ),
      _posCenter(
        w: w,
        h: h,
        u: 0.50,
        v: 0.41,
        boxW: 90,
        boxH: 30,
        child: _PlanLabel('المذبح', c: c, bold: true, oxblood: true),
      ),
      _posCenter(
        w: w,
        h: h,
        u: 0.78,
        v: 0.41,
        boxW: 92,
        boxH: 30,
        child: _PlanLabel('جهة قبلي', c: c, bold: true),
      ),
      _posCenter(
        w: w,
        h: h,
        u: 0.22,
        v: 0.41,
        boxW: 92,
        boxH: 30,
        child: _PlanLabel('جهة بحري', c: c, bold: true),
      ),
      _posCenter(
        w: w,
        h: h,
        u: 0.50,
        v: 0.68,
        boxW: 105,
        boxH: 30,
        child: _PlanLabel('جهة الغرب', c: c, bold: true),
      ),
      _posCenter(
        w: w,
        h: h,
        u: 0.50,
        v: 0.88,
        boxW: 140,
        boxH: 30,
        child: _PlanLabel('عتبة باب الهيكل', c: c, accent: true),
      ),
    ];
  }

  /// Common sanctuary + nave blocks shared by Doxology and Praxis incense charts:
  /// المذبح (top shaded box), عتبة باب الهيكل (shaded rounded bar),
  /// باب الهيكل القبلي (right), باب الهيكل البحري (left),
  /// صفوف السيدات (right rectangle), صفوف الرجال (left rectangle), اللقان (bottom center).
  List<Widget> _buildCommonIncenseBlocks(
    ChartColors c,
    double w,
    double h, {
    required double seatingTopV,
    required double seatingBottomV,
    required double lakanV,
  }) {
    final shadedFill = c.isDark
        ? const Color(0xFF282D3A)
        : const Color(0xFFE6DEC8);
    final blockBorder = c.isDark
        ? c.ink.withValues(alpha: 0.65)
        : c.ink.withValues(alpha: 0.75);

    return [
      // المذبح (top center shaded rectangle)
      Positioned(
        left: w * 0.40,
        top: h * 0.035,
        width: w * 0.20,
        height: h * 0.098,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: shadedFill,
            border: Border.all(color: blockBorder, width: 1.3),
            borderRadius: BorderRadius.circular(3),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                'المذبح',
                style: TextStyle(
                  fontFamily: AppTheme.chantFont,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
            ),
          ),
        ),
      ),
      // عتبة باب الهيكل (shaded rounded rectangle below المذبح)
      Positioned(
        left: w * 0.32,
        top: h * 0.165,
        width: w * 0.36,
        height: h * 0.072,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: shadedFill,
            border: Border.all(color: blockBorder, width: 1.3),
            borderRadius: BorderRadius.circular(7),
          ),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                'عتبة باب الهيكل',
                style: TextStyle(
                  fontFamily: AppTheme.uiFont,
                  fontSize: 12.5,
                  fontWeight: FontWeight.w700,
                  color: c.ink,
                ),
              ),
            ),
          ),
        ),
      ),
      // باب الهيكل القبلي (top right, above right sanctuary door notch)
      Positioned(
        left: w * 0.69,
        top: h * 0.172,
        width: w * 0.27,
        height: h * 0.064,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'باب الهيكل القبلي',
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
          ),
        ),
      ),
      // باب الهيكل البحري (top left, above left sanctuary door notch)
      Positioned(
        left: w * 0.04,
        top: h * 0.172,
        width: w * 0.27,
        height: h * 0.064,
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              'باب الهيكل البحري',
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: c.ink,
              ),
            ),
          ),
        ),
      ),
      // صفوف السيدات (right nave seating block)
      Positioned(
        left: w * 0.61,
        top: h * seatingTopV,
        width: w * 0.26,
        height: h * (seatingBottomV - seatingTopV),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: blockBorder, width: 1.3),
          ),
          child: Text(
            'صفوف\nالسيدات',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.chantFont,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.ink,
              height: 1.5,
            ),
          ),
        ),
      ),
      // صفوف الرجال (left nave seating block)
      Positioned(
        left: w * 0.13,
        top: h * seatingTopV,
        width: w * 0.26,
        height: h * (seatingBottomV - seatingTopV),
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: blockBorder, width: 1.3),
          ),
          child: Text(
            'صفوف\nالرجال',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontFamily: AppTheme.chantFont,
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: c.ink,
              height: 1.5,
            ),
          ),
        ),
      ),
      // اللقان (lower central aisle between seating blocks)
      _posCenter(
        w: w,
        h: h,
        u: 0.50,
        v: lakanV,
        boxW: 54,
        boxH: 22,
        child: Text(
          'اللقان',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.uiFont,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: c.ink,
          ),
        ),
      ),
    ];
  }

  /// Chart 6: دورة بخور الذكصولوجيات
  /// Starts on left side under عتبة باب الهيكل ("بداية"), goes North (left) bowing at باب الهيكل البحري,
  /// down outside صفوف الرجال, behind صفوف الرجال, UP central aisle (badge ١),
  /// crosses diagonally up-right to باب الهيكل القبلي, down outside صفوف السيدات,
  /// behind صفوف السيدات, and UP central aisle (badge ٢) straight back to عتبة باب الهيكل.
  List<Widget> _buildDoxologyOverlay(ChartColors c, double w, double h) {
    return [
      ..._buildCommonIncenseBlocks(
        c,
        w,
        h,
        seatingTopV: 0.42,
        seatingBottomV: 0.86,
        lakanV: 0.825,
      ),
      // بداية label on left-of-center under عتبة باب الهيكل
      _posCenter(
        w: w,
        h: h,
        u: 0.445,
        v: 0.262,
        boxW: 44,
        boxH: 20,
        child: Text(
          'بداية',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.uiFont,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: c.oxblood,
          ),
        ),
      ),
      // Central aisle badges ١ (lower) and ٢ (upper) between the two upward tracks
      _posBadge(
        w: w,
        h: h,
        u: 0.50,
        v: 0.640,
        size: 22,
        child: _GoldBadge(text: '١', c: c, size: 22),
      ),
      _posBadge(
        w: w,
        h: h,
        u: 0.50,
        v: 0.520,
        size: 22,
        child: _GoldBadge(text: '٢', c: c, size: 22, emphasis: true),
      ),
    ];
  }

  /// Chart 9: دورة بخور الإبركسيس
  /// Stays strictly in the inner/front chorus (الخورس الداخلي) without descending around the nave seating:
  /// Starts right-of-center under عتبة باب الهيكل ("بداية"), goes South (right) to باب الهيكل القبلي (badge ١),
  /// U-turns at right chorus edge, sweeps all the way North (left) to باب الهيكل البحري (badge ٢),
  /// U-turns at left chorus edge, returns right in front of صفوف الرجال, and goes straight up to عتبة باب الهيكل.
  List<Widget> _buildPraxisOverlay(ChartColors c, double w, double h) {
    return [
      ..._buildCommonIncenseBlocks(
        c,
        w,
        h,
        seatingTopV: 0.495,
        seatingBottomV: 0.89,
        lakanV: 0.855,
      ),
      // بداية label on right-of-center under عتبة باب الهيكل
      _posCenter(
        w: w,
        h: h,
        u: 0.550,
        v: 0.262,
        boxW: 44,
        boxH: 20,
        child: Text(
          'بداية',
          textAlign: TextAlign.center,
          style: TextStyle(
            fontFamily: AppTheme.uiFont,
            fontSize: 11.5,
            fontWeight: FontWeight.w700,
            color: c.oxblood,
          ),
        ),
      ),
      // Badge ١ inside the South Sanctuary Door notch (باب الهيكل القبلي)
      _posBadge(
        w: w,
        h: h,
        u: 0.790,
        v: 0.345,
        size: 22,
        child: _GoldBadge(text: '١', c: c, size: 22),
      ),
      // Badge ٢ inside the North Sanctuary Door notch (باب الهيكل البحري)
      _posBadge(
        w: w,
        h: h,
        u: 0.210,
        v: 0.392,
        size: 22,
        child: _GoldBadge(text: '٢', c: c, size: 22, emphasis: true),
      ),
    ];
  }

  static Widget _posBadge({
    required double w,
    required double h,
    required double u,
    required double v,
    required double size,
    required Widget child,
  }) {
    return Positioned(
      left: w * u - size / 2,
      top: h * v - size / 2,
      width: size,
      height: size,
      child: child,
    );
  }

  static Widget _posCenter({
    required double w,
    required double h,
    required double u,
    required double v,
    required double boxW,
    required double boxH,
    required Widget child,
  }) {
    return Positioned(
      left: w * u - boxW / 2,
      top: h * v - boxH / 2,
      width: boxW,
      height: boxH,
      child: Center(child: child),
    );
  }
}

class _PlanLabel extends StatelessWidget {
  const _PlanLabel(
    this.text, {
    required this.c,
    this.bold = false,
    this.accent = false,
    this.oxblood = false,
  });
  final String text;
  final ChartColors c;
  final bool bold;
  final bool accent;
  final bool oxblood;

  @override
  Widget build(BuildContext context) {
    final color = oxblood
        ? c.oxblood
        : (accent ? c.gold : c.ink);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: c.bg,
        border: Border.all(
          color: oxblood ? c.oxblood : (accent ? c.gold : c.hairline),
          width: 1,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(
          fontFamily: AppTheme.uiFont,
          fontSize: 12,
          fontWeight: bold ? FontWeight.w700 : FontWeight.w500,
          color: color,
        ),
      ),
    );
  }
}

class _ChurchPlanPainter extends CustomPainter {
  const _ChurchPlanPainter({required this.planType, required this.c});
  final String planType;
  final ChartColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final wallPaint = Paint()
      ..color = c.hairline
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final routeColor = c.gold;
    final goldDashed = Paint()
      ..color = routeColor
      ..strokeWidth = 1.7
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final w = size.width;
    final h = size.height;
    Offset pt(double u, double v) => Offset(w * u, h * v);

    if (planType == 'directions') {
      final apseRect = Rect.fromLTWH(w * 0.18, h * 0.08, w * 0.64, h * 0.34);
      canvas.drawArc(apseRect, math.pi, math.pi, false, wallPaint);
      canvas.drawRect(
        Rect.fromLTWH(w * 0.14, h * 0.25, w * 0.72, h * 0.56),
        wallPaint,
      );
      final altarPaint = Paint()
        ..color = c.oxblood
        ..strokeWidth = 1.6
        ..style = PaintingStyle.stroke;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(w * 0.5, h * 0.41),
          width: w * 0.26,
          height: h * 0.16,
        ),
        altarPaint,
      );
      _drawDashedSegment(canvas, pt(0.14, 0.81), pt(0.86, 0.81), goldDashed);
      return;
    }

    if (planType == 'doxology') {
      // Full nave circuit matching دورة بخور الذكصولوجيات reference diagram
      final pts = <Offset>[
        pt(0.445, 0.292), // Start under بداية
        pt(0.445, 0.360), // Down into front chorus
        pt(0.240, 0.360), // Left to North Sanctuary Door notch
        pt(0.240, 0.275), // Notch up to باب الهيكل البحري
        pt(0.170, 0.275), // Across North door
        pt(0.170, 0.360), // Notch down
        pt(0.070, 0.360), // Left to outer North aisle
        pt(0.070, 0.920), // Down outer North wall beside صفوف الرجال
        pt(0.445, 0.920), // Right behind صفوف الرجال
        pt(0.445, 0.455), // Up central aisle (1st pass, left of ١ & ٢)
        pt(0.630, 0.345), // Diagonal up-right crossover above ٢ toward South
        pt(0.760, 0.345), // Right to South Sanctuary Door notch
        pt(0.760, 0.270), // Notch up to باب الهيكل القبلي
        pt(0.830, 0.270), // Across South door
        pt(0.830, 0.345), // Notch down
        pt(0.930, 0.345), // Right to outer South aisle
        pt(0.930, 0.920), // Down outer South wall beside صفوف السيدات
        pt(0.555, 0.920), // Left behind صفوف السيدات
        pt(0.555, 0.242), // Straight up central aisle (2nd pass) to عتبة باب الهيكل
      ];
      for (int i = 0; i < pts.length - 1; i++) {
        _drawDashedSegment(canvas, pts[i], pts[i + 1], goldDashed);
      }

      // Directional arrowheads along the Doxology circuit
      _drawFilledArrow(canvas, pt(0.445, 0.342), const Offset(0, 1), routeColor);
      _drawFilledArrow(canvas, pt(0.340, 0.360), const Offset(-1, 0), routeColor);
      _drawFilledArrow(canvas, pt(0.110, 0.360), const Offset(-1, 0), routeColor);
      _drawFilledArrow(canvas, pt(0.070, 0.635), const Offset(0, 1), routeColor);
      _drawFilledArrow(canvas, pt(0.260, 0.920), const Offset(1, 0), routeColor);
      _drawFilledArrow(canvas, pt(0.445, 0.580), const Offset(0, -1), routeColor);

      // Two arrowheads along the diagonal crossover segment
      final diagDir = Offset((0.630 - 0.445) * w, (0.345 - 0.455) * h);
      _drawFilledArrow(
        canvas,
        Offset.lerp(pt(0.445, 0.455), pt(0.630, 0.345), 0.38)!,
        diagDir,
        routeColor,
      );
      _drawFilledArrow(
        canvas,
        Offset.lerp(pt(0.445, 0.455), pt(0.630, 0.345), 0.86)!,
        diagDir,
        routeColor,
      );

      _drawFilledArrow(canvas, pt(0.715, 0.345), const Offset(1, 0), routeColor);
      _drawFilledArrow(canvas, pt(0.930, 0.635), const Offset(0, 1), routeColor);
      _drawFilledArrow(canvas, pt(0.740, 0.920), const Offset(-1, 0), routeColor);
      _drawFilledArrow(canvas, pt(0.555, 0.580), const Offset(0, -1), routeColor);
      _drawFilledArrow(canvas, pt(0.555, 0.244), const Offset(0, -1), routeColor);
      return;
    }

    // Praxis (دورة بخور الإبركسيس): inner/front chorus circuit only
    final pts = <Offset>[
      pt(0.550, 0.292), // Start under بداية (right-of-center)
      pt(0.550, 0.365), // Down into front chorus
      pt(0.750, 0.365), // Right to South Sanctuary Door notch
      pt(0.750, 0.275), // Notch up around badge ١ (باب الهيكل القبلي)
      pt(0.830, 0.275), // Across South door
      pt(0.830, 0.365), // Notch down
      pt(0.930, 0.365), // Right to South edge of inner chorus
      pt(0.930, 0.415), // Short U-turn step down
      pt(0.250, 0.415), // Long sweep Left across inner chorus to North Door notch
      pt(0.250, 0.295), // Notch up around badge ٢ (باب الهيكل البحري)
      pt(0.170, 0.295), // Across North door
      pt(0.170, 0.415), // Notch down
      pt(0.070, 0.415), // Left to North edge of inner chorus
      pt(0.070, 0.462), // Short U-turn step down
      pt(0.450, 0.462), // Return Right in front of صفوف الرجال
      pt(0.450, 0.242), // Straight Up back to عتبة باب الهيكل
    ];
    for (int i = 0; i < pts.length - 1; i++) {
      _drawDashedSegment(canvas, pts[i], pts[i + 1], goldDashed);
    }

    // Directional arrowheads along the Praxis inner-chorus circuit
    _drawFilledArrow(canvas, pt(0.550, 0.340), const Offset(0, 1), routeColor);
    _drawFilledArrow(canvas, pt(0.715, 0.365), const Offset(1, 0), routeColor);
    _drawFilledArrow(canvas, pt(0.930, 0.412), const Offset(0, 1), routeColor);
    _drawFilledArrow(canvas, pt(0.680, 0.415), const Offset(-1, 0), routeColor);
    _drawFilledArrow(canvas, pt(0.355, 0.415), const Offset(-1, 0), routeColor);
    _drawFilledArrow(canvas, pt(0.105, 0.415), const Offset(-1, 0), routeColor);
    _drawFilledArrow(canvas, pt(0.070, 0.459), const Offset(0, 1), routeColor);
    _drawFilledArrow(canvas, pt(0.245, 0.462), const Offset(1, 0), routeColor);
    _drawFilledArrow(canvas, pt(0.450, 0.335), const Offset(0, -1), routeColor);
  }

  void _drawDashedSegment(Canvas canvas, Offset a, Offset b, Paint paint) {
    final total = (b - a).distance;
    if (total <= 0) return;
    final dir = (b - a) / total;
    const dashLen = 6.0;
    const gapLen = 4.2;
    double dist = 0;
    while (dist < total) {
      final end = math.min(dist + dashLen, total);
      canvas.drawLine(a + dir * dist, a + dir * end, paint);
      dist += dashLen + gapLen;
    }
  }

  void _drawFilledArrow(
    Canvas canvas,
    Offset tip,
    Offset dir,
    Color color, {
    double len = 8.0,
    double halfW = 4.2,
  }) {
    final dLen = dir.distance;
    if (dLen == 0) return;
    final ux = dir.dx / dLen;
    final uy = dir.dy / dLen;
    final px = -uy;
    final py = ux;
    final base = Offset(tip.dx - ux * len, tip.dy - uy * len);
    final p1 = Offset(base.dx + px * halfW, base.dy + py * halfW);
    final p2 = Offset(base.dx - px * halfW, base.dy - py * halfW);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _ChurchPlanPainter oldDelegate) =>
      oldDelegate.planType != planType || oldDelegate.c != c;
}

// ---------------------------------------------------------------------------
// Chart 8: رشومات إفنوتي ناي نان (Compass + curved counter-clockwise arcs + 7 stops)
// ---------------------------------------------------------------------------
class _CompassSignsChart extends StatelessWidget {
  const _CompassSignsChart({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final w = isWide ? 360.0 : 320.0;
    const h = 300.0;

    Widget posBadge(double u, double v, String text, {bool emphasis = false}) {
      const s = 22.0;
      return Positioned(
        left: w * u - s / 2,
        top: h * v - s / 2,
        width: s,
        height: s,
        child: _GoldBadge(text: text, c: c, size: s, emphasis: emphasis),
      );
    }

    final compass = Center(
      child: Container(
        width: w,
        height: h,
        decoration: BoxDecoration(
          color: c.surface,
          border: Border.all(color: c.hairline, width: 1),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: _CompassPainter(c: c)),
            ),
            // Cardinal direction labels
            Align(
              alignment: const Alignment(0, -0.92),
              child: _PlanLabel('شرق', c: c, bold: true, accent: true),
            ),
            Align(
              alignment: const Alignment(0, 0.92),
              child: _PlanLabel('غرب', c: c, bold: true, oxblood: true),
            ),
            Align(
              alignment: const Alignment(0.90, 0),
              child: _PlanLabel('قبلي', c: c, bold: true),
            ),
            Align(
              alignment: const Alignment(-0.90, 0),
              child: _PlanLabel('بحري', c: c, bold: true),
            ),
            // Center: الكاهن
            Align(
              alignment: Alignment.center,
              child: Container(
                width: 64,
                height: 64,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: c.bg,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.gold, width: 1.8),
                ),
                child: Text(
                  'الكاهن',
                  style: TextStyle(
                    fontFamily: AppTheme.uiFont,
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: c.ink,
                  ),
                ),
              ),
            ),
            // 7 numbered stops matching the counter-clockwise liturgical sequence:
            // ١ (East, no sign), ٢ (East -> North curve), ٣ (North/بحري),
            // ٤ (West/غرب), ٥ (South/قبلي), ٦ (South -> East curve), ٧ (East completion)
            posBadge(0.42, 0.21, '١'),
            posBadge(0.32, 0.34, '٢'),
            posBadge(0.28, 0.50, '٣'),
            posBadge(0.50, 0.74, '٤', emphasis: true),
            posBadge(0.72, 0.50, '٥'),
            posBadge(0.68, 0.34, '٦'),
            posBadge(0.58, 0.21, '٧'),
          ],
        ),
      ),
    );

    final otherNodes = chart.nodes.where((n) => n.id != 'en_4').toList();
    final box4 = chart.nodes.where((n) => n.id == 'en_4').toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        compass,
        const SizedBox(height: 16),
        if (isWide)
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final n in otherNodes)
                SizedBox(
                  width: 270,
                  child: _FlowNodeCard(node: n, c: c),
                ),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (int i = 0; i < otherNodes.length; i++) ...[
                if (i > 0) const SizedBox(height: 10),
                _FlowNodeCard(node: otherNodes[i], c: c),
              ],
            ],
          ),
        if (box4.isNotEmpty) ...[
          const SizedBox(height: 12),
          _FlowNodeCard(node: box4.first, c: c),
        ],
      ],
    );
  }
}

class _CompassPainter extends CustomPainter {
  const _CompassPainter({required this.c});
  final ChartColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = c.gold
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final cx = size.width / 2;
    final cy = size.height / 2;

    // 4 cardinal arrows from center outward
    canvas.drawLine(Offset(cx, cy - 33), Offset(cx, 40), paint);
    canvas.drawLine(Offset(cx, cy + 33), Offset(cx, size.height - 40), paint);
    canvas.drawLine(Offset(cx + 33, cy), Offset(size.width - 56, cy), paint);
    canvas.drawLine(Offset(cx - 33, cy), Offset(56, cy), paint);

    _drawTip(canvas, Offset(cx, 38), const Offset(0, -1));
    _drawTip(canvas, Offset(cx, size.height - 38), const Offset(0, 1));
    _drawTip(canvas, Offset(size.width - 54, cy), const Offset(1, 0));
    _drawTip(canvas, Offset(54, cy), const Offset(-1, 0));

    // 4 counter-clockwise curved transition arcs around الكاهن
    const arcR = 56.0;
    final arcRect = Rect.fromCircle(center: Offset(cx, cy), radius: arcR);
    const sweepDeg = -44.0;
    for (final startDeg in [-113.0, 157.0, 67.0, -23.0]) {
      final startRad = startDeg * math.pi / 180.0;
      final sweepRad = sweepDeg * math.pi / 180.0;
      canvas.drawArc(arcRect, startRad, sweepRad, false, paint);
      final endRad = startRad + sweepRad;
      final tip = Offset(
        cx + arcR * math.cos(endRad),
        cy + arcR * math.sin(endRad),
      );
      // Tangent direction for decreasing angle: (+sin(t), -cos(t))
      final tangent = Offset(math.sin(endRad), -math.cos(endRad));
      _drawTip(canvas, tip, tangent, len: 7.0, halfW: 3.6);
    }
  }

  void _drawTip(
    Canvas canvas,
    Offset tip,
    Offset dir, {
    double len = 8.0,
    double halfW = 4.2,
  }) {
    final d = dir.distance;
    if (d == 0) return;
    final ux = dir.dx / d;
    final uy = dir.dy / d;
    final px = -uy;
    final py = ux;
    final base = Offset(tip.dx - ux * len, tip.dy - uy * len);
    final path = Path()
      ..moveTo(tip.dx, tip.dy)
      ..lineTo(base.dx + px * halfW, base.dy + py * halfW)
      ..lineTo(base.dx - px * halfW, base.dy - py * halfW)
      ..close();
    canvas.drawPath(
      path,
      Paint()
        ..color = c.gold
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _CompassPainter oldDelegate) =>
      oldDelegate.c != c;
}

// ---------------------------------------------------------------------------
// Chart 10: رشومات التقديس (Line art schematics + real Arabic labels)
// ---------------------------------------------------------------------------
class _ConsecrationDiagramChart extends StatelessWidget {
  const _ConsecrationDiagramChart({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final topBlocks = [
      _LineArtCard(
        title: 'وضع اليد (ألفا — أوميجا)',
        caption: 'يمسك الكاهن القربانة بتوقير: الألف والياء.',
        c: c,
        diagram: SizedBox(
          height: 118,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(180, 110),
                painter: _AlphaOmegaPainter(c: c),
              ),
              Positioned(
                right: 26,
                child: _PlanLabel('ألفا', c: c, bold: true, accent: true),
              ),
              Positioned(
                left: 22,
                child: _PlanLabel('أوميجا', c: c, bold: true, accent: true),
              ),
            ],
          ),
        ),
      ),
      _LineArtCard(
        title: 'القربانة والرشومات الثلاثة',
        caption: '١. فباركه · ٢. وقدّسه · ٣. وقسمه',
        c: c,
        diagram: SizedBox(
          height: 118,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(150, 110),
                painter: _ThreeSignsLoafPainter(c: c),
              ),
              Align(
                alignment: const Alignment(0, -0.78),
                child: _GoldBadge(text: '١', c: c, size: 22),
              ),
              Align(
                alignment: const Alignment(0.55, 0.55),
                child: _GoldBadge(text: '٢', c: c, size: 22),
              ),
              Align(
                alignment: const Alignment(-0.55, 0.55),
                child: _GoldBadge(text: '٣', c: c, size: 22),
              ),
            ],
          ),
        ),
      ),
    ];

    final loafPartsCard = _LineArtCard(
      title: 'أجزاء القربانة',
      caption: 'توزيع الأجزاء الستة للقربانة المقدسة قبل القسمة.',
      c: c,
      diagram: SizedBox(
        height: 220,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CustomPaint(
              size: const Size(240, 210),
              painter: _QorbanPartsPainter(c: c),
            ),
            Align(
              alignment: const Alignment(0, -0.88),
              child: _PlanLabel('أعلى القربانة', c: c, bold: true),
            ),
            Align(
              alignment: const Alignment(0.86, -0.18),
              child: _PlanLabel('ثلث القربانة الأيمن', c: c),
            ),
            Align(
              alignment: const Alignment(-0.86, -0.18),
              child: _PlanLabel('ثلث القربانة الأيسر', c: c),
            ),
            Align(
              alignment: const Alignment(0, 0),
              child: _PlanLabel('الإسفنجتين', c: c, bold: true, accent: true),
            ),
            Align(
              alignment: const Alignment(0.75, 0.50),
              child: _PlanLabel('باقي القربانة', c: c),
            ),
            Align(
              alignment: const Alignment(0, 0.88),
              child: _PlanLabel('القطعة إلى تحت', c: c, bold: true),
            ),
          ],
        ),
      ),
    );

    final fiveHolesCard = _LineArtCard(
      title: 'الخمس ثقوب في القربانة',
      caption: 'تشير إلى جراحات السيد المسيح الخمس: ٣ على اليمين و٢ على اليسار.',
      c: c,
      emphasis: true,
      diagram: SizedBox(
        height: 150,
        child: Center(
          child: CustomPaint(
            size: const Size(150, 140),
            painter: _FiveHolesLoafPainter(c: c),
          ),
        ),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: topBlocks[0]),
              const SizedBox(width: 12),
              Expanded(child: topBlocks[1]),
            ],
          )
        else ...[
          topBlocks[0],
          const SizedBox(height: 12),
          topBlocks[1],
        ],
        const SizedBox(height: 14),
        if (isWide)
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(flex: 3, child: loafPartsCard),
              const SizedBox(width: 12),
              Expanded(flex: 2, child: fiveHolesCard),
            ],
          )
        else ...[
          loafPartsCard,
          const SizedBox(height: 12),
          fiveHolesCard,
        ],
      ],
    );
  }
}

class _LineArtCard extends StatelessWidget {
  const _LineArtCard({
    required this.title,
    required this.caption,
    required this.diagram,
    required this.c,
    this.emphasis = false,
  });
  final String title;
  final String caption;
  final Widget diagram;
  final ChartColors c;
  final bool emphasis;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(
          color: emphasis ? c.oxblood : c.hairline,
          width: emphasis ? 1.5 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            title,
            style: TextStyle(
              fontFamily: AppTheme.uiFont,
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: emphasis ? c.oxblood : c.ink,
            ),
          ),
          const SizedBox(height: 8),
          diagram,
          const SizedBox(height: 8),
          Text(
            caption,
            style: TextStyle(
              fontFamily: AppTheme.chantFont,
              fontSize: 14,
              height: 1.55,
              color: c.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _AlphaOmegaPainter extends CustomPainter {
  const _AlphaOmegaPainter({required this.c});
  final ChartColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = c.gold
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final cx = size.width / 2;
    final cy = size.height / 2;
    canvas.drawCircle(Offset(cx, cy), 34, p);
    canvas.drawLine(Offset(cx - 12, cy), Offset(cx + 12, cy), p);
    canvas.drawLine(Offset(cx, cy - 12), Offset(cx, cy + 12), p);
  }

  @override
  bool shouldRepaint(covariant _AlphaOmegaPainter oldDelegate) =>
      oldDelegate.c != c;
}

class _ThreeSignsLoafPainter extends CustomPainter {
  const _ThreeSignsLoafPainter({required this.c});
  final ChartColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final loafPaint = Paint()
      ..color = c.hairline
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final goldPaint = Paint()
      ..color = c.gold
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 34, loafPaint);
    canvas.drawCircle(center, 26, loafPaint);
    // Central cross
    canvas.drawLine(
      Offset(center.dx - 10, center.dy),
      Offset(center.dx + 10, center.dy),
      goldPaint,
    );
    canvas.drawLine(
      Offset(center.dx, center.dy - 10),
      Offset(center.dx, center.dy + 10),
      goldPaint,
    );
  }

  @override
  bool shouldRepaint(covariant _ThreeSignsLoafPainter oldDelegate) =>
      oldDelegate.c != c;
}

class _QorbanPartsPainter extends CustomPainter {
  const _QorbanPartsPainter({required this.c});
  final ChartColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = Paint()
      ..color = c.hairline
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;
    final gold = Paint()
      ..color = c.gold
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;

    final center = Offset(size.width / 2, size.height / 2);
    const r = 68.0;
    canvas.drawCircle(center, r, stroke);
    // Vertical thirds
    canvas.drawLine(
      Offset(center.dx - 22, center.dy - 64),
      Offset(center.dx - 22, center.dy + 64),
      gold,
    );
    canvas.drawLine(
      Offset(center.dx + 22, center.dy - 64),
      Offset(center.dx + 22, center.dy + 64),
      gold,
    );
    // Center Esbadikon box
    canvas.drawRect(
      Rect.fromCenter(center: center, width: 44, height: 44),
      gold,
    );
  }

  @override
  bool shouldRepaint(covariant _QorbanPartsPainter oldDelegate) =>
      oldDelegate.c != c;
}

class _FiveHolesLoafPainter extends CustomPainter {
  const _FiveHolesLoafPainter({required this.c});
  final ChartColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..color = c.hairline
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;
    final hole = Paint()
      ..color = c.oxblood
      ..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);
    canvas.drawCircle(center, 54, ring);
    // 3 holes on right, 2 on left
    final pts = [
      Offset(center.dx + 20, center.dy - 22),
      Offset(center.dx + 24, center.dy),
      Offset(center.dx + 20, center.dy + 22),
      Offset(center.dx - 20, center.dy - 14),
      Offset(center.dx - 20, center.dy + 14),
    ];
    for (final pt in pts) {
      canvas.drawCircle(pt, 4.5, hole);
    }
  }

  @override
  bool shouldRepaint(covariant _FiveHolesLoafPainter oldDelegate) =>
      oldDelegate.c != c;
}

// ---------------------------------------------------------------------------
// Chart 11: القسمة المنفصلة (10-step loaf grid + wide الشكل النهائي)
// ---------------------------------------------------------------------------
class _FractionGridChart extends StatelessWidget {
  const _FractionGridChart({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final steps = chart.nodes.where((n) => n.id != 'f_final').toList();
    final finalNode = chart.nodes.where((n) => n.id == 'f_final').toList();

    final cols = isWide ? 5 : 2;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: steps.length,
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cols,
            crossAxisSpacing: 10,
            mainAxisSpacing: 10,
            childAspectRatio: isWide ? 0.85 : 0.92,
          ),
          itemBuilder: (context, index) {
            final step = steps[index];
            return Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: c.surface,
                border: Border.all(color: c.hairline, width: 1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      _GoldBadge(text: step.badge, c: c, size: 22),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          step.label,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: AppTheme.uiFont,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: c.ink,
                            height: 1.25,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: Center(
                      child: CustomPaint(
                        size: const Size(64, 64),
                        painter: _FractionStepPainter(
                          stepIndex: index + 1,
                          c: c,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    step.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontFamily: AppTheme.chantFont,
                      fontSize: 12,
                      color: c.secondary,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
        if (finalNode.isNotEmpty) ...[
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: c.surface,
              border: Border.all(color: c.oxblood, width: 1.5),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                CustomPaint(
                  size: const Size(74, 74),
                  painter: _FractionStepPainter(stepIndex: 11, c: c),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        finalNode.first.label,
                        style: TextStyle(
                          fontFamily: AppTheme.uiFont,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                          color: c.oxblood,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        finalNode.first.body,
                        style: TextStyle(
                          fontFamily: AppTheme.chantFont,
                          fontSize: 14.5,
                          height: 1.6,
                          color: c.ink,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}

class _FractionStepPainter extends CustomPainter {
  const _FractionStepPainter({required this.stepIndex, required this.c});
  final int stepIndex;
  final ChartColors c;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..color = c.hairline
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke;
    final cut = Paint()
      ..color = stepIndex == 11 ? c.oxblood : c.gold
      ..strokeWidth = 1.6
      ..style = PaintingStyle.stroke;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width * 0.44;

    canvas.drawCircle(Offset(cx, cy), r, ring);

    if (stepIndex >= 1) {
      // Right vertical third cut
      canvas.drawLine(
        Offset(cx + r * 0.34, cy - r * 0.90),
        Offset(cx + r * 0.34, cy + r * 0.90),
        cut,
      );
    }
    if (stepIndex >= 2) {
      // Split right third horizontally
      for (final dy in [-0.45, 0.0, 0.45]) {
        canvas.drawLine(
          Offset(cx + r * 0.34, cy + r * dy),
          Offset(cx + r * 0.88, cy + r * dy),
          cut,
        );
      }
    }
    if (stepIndex >= 3) {
      // Top horizontal cut in middle third
      canvas.drawLine(
        Offset(cx - r * 0.34, cy - r * 0.36),
        Offset(cx + r * 0.34, cy - r * 0.36),
        cut,
      );
    }
    if (stepIndex >= 4) {
      // Bottom horizontal cut in middle third
      canvas.drawLine(
        Offset(cx - r * 0.34, cy + r * 0.36),
        Offset(cx + r * 0.34, cy + r * 0.36),
        cut,
      );
    }
    if (stepIndex >= 6) {
      // Left vertical third cut
      canvas.drawLine(
        Offset(cx - r * 0.34, cy - r * 0.90),
        Offset(cx - r * 0.34, cy + r * 0.90),
        cut,
      );
    }
    if (stepIndex >= 7) {
      // Split left third horizontally
      for (final dy in [-0.45, 0.0, 0.45]) {
        canvas.drawLine(
          Offset(cx - r * 0.88, cy + r * dy),
          Offset(cx - r * 0.34, cy + r * dy),
          cut,
        );
      }
    }
    if (stepIndex >= 9) {
      // Cross highlight in center (Esbadikon)
      canvas.drawRect(
        Rect.fromCenter(center: Offset(cx, cy), width: r * 0.52, height: r * 0.52),
        cut,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _FractionStepPainter oldDelegate) =>
      oldDelegate.stepIndex != stepIndex || oldDelegate.c != c;
}

// ---------------------------------------------------------------------------
// Chart 12: الأعياد السيدية الكبرى والصغرى (Side-by-side on tablet, stacked on phone)
// ---------------------------------------------------------------------------
class _DualFeastsTables extends StatelessWidget {
  const _DualFeastsTables({
    required this.chart,
    required this.c,
    required this.isWide,
  });
  final GuideChart chart;
  final ChartColors c;
  final bool isWide;

  @override
  Widget build(BuildContext context) {
    final majorTitle =
        (chart.extra['majorTitle'] as String?) ?? 'الأعياد السيدية الكبرى';
    final minorTitle =
        (chart.extra['minorTitle'] as String?) ?? 'الأعياد السيدية الصغرى';
    final majorRows = ((chart.extra['majorRows'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();
    final minorRows = ((chart.extra['minorRows'] as List?) ?? const [])
        .cast<Map<String, dynamic>>();

    final majorTable = _FeastsTableCard(
      title: majorTitle,
      rows: majorRows,
      c: c,
      emphasisHeader: true,
    );
    final minorTable = _FeastsTableCard(
      title: minorTitle,
      rows: minorRows,
      c: c,
      emphasisHeader: false,
    );

    if (isWide) {
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(child: majorTable),
          const SizedBox(width: 14),
          Expanded(child: minorTable),
        ],
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        majorTable,
        const SizedBox(height: 16),
        minorTable,
      ],
    );
  }
}

class _FeastsTableCard extends StatelessWidget {
  const _FeastsTableCard({
    required this.title,
    required this.rows,
    required this.c,
    required this.emphasisHeader,
  });
  final String title;
  final List<Map<String, dynamic>> rows;
  final ChartColors c;
  final bool emphasisHeader;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(
          color: emphasisHeader ? c.oxblood : c.hairline,
          width: emphasisHeader ? 1.4 : 1,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(
                  color: emphasisHeader ? c.oxblood : c.gold,
                  width: 1.5,
                ),
              ),
            ),
            child: Text(
              title,
              style: TextStyle(
                fontFamily: AppTheme.uiFont,
                fontSize: 14.5,
                fontWeight: FontWeight.w700,
                color: emphasisHeader ? c.oxblood : c.gold,
              ),
            ),
          ),
          for (int i = 0; i < rows.length; i++)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                border: i < rows.length - 1
                    ? Border(bottom: BorderSide(color: c.hairline, width: 1))
                    : null,
              ),
              child: Row(
                children: [
                  _GoldBadge(
                    text: (rows[i]['num'] as String?) ?? '',
                    c: c,
                    size: 22,
                    emphasis: emphasisHeader && i == 4,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 3,
                    child: Text(
                      (rows[i]['name'] as String?) ?? '',
                      style: TextStyle(
                        fontFamily: AppTheme.chantFont,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: c.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 2,
                    child: Text(
                      (rows[i]['date'] as String?) ?? '',
                      textAlign: TextAlign.end,
                      style: TextStyle(
                        fontFamily: AppTheme.uiFont,
                        fontSize: 12.5,
                        color: c.secondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

String _arabicNum(int n) {
  const digits = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
  return n
      .toString()
      .split('')
      .map((ch) {
        final d = int.tryParse(ch);
        return d == null ? ch : digits[d];
      })
      .join();
}
