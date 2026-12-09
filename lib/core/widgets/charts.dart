import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../services/calculation_engine/investment_engine.dart';

class DonutBreakdownChart extends StatelessWidget {
  final String primaryLabel;
  final double primaryValue;
  final Color primaryColor;
  final String secondaryLabel;
  final double secondaryValue;
  final Color secondaryColor;
  final String centerTitle;
  final String centerSubtitle;

  const DonutBreakdownChart({
    super.key,
    required this.primaryLabel,
    required this.primaryValue,
    required this.primaryColor,
    required this.secondaryLabel,
    required this.secondaryValue,
    required this.secondaryColor,
    required this.centerTitle,
    required this.centerSubtitle,
  });

  @override
  Widget build(BuildContext context) {
    final total = math.max(0.0, primaryValue) + math.max(0.0, secondaryValue);
    final primaryPct = total <= 0 ? 0.5 : (primaryValue / total).clamp(0.0, 1.0);
    final secondaryPct = total <= 0 ? 0.5 : (secondaryValue / total).clamp(0.0, 1.0);

    return Column(
      children: [
        SizedBox(
          height: 200,
          width: 200,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: const Size(190, 190),
                painter: _DonutPainter(
                  primaryRatio: primaryPct,
                  primaryColor: primaryColor,
                  secondaryColor: secondaryColor,
                  trackColor: Theme.of(context).dividerColor.withOpacity(0.15),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    centerTitle,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    centerSubtitle,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(
              color: primaryColor,
              label: '$primaryLabel (${(primaryPct * 100).toStringAsFixed(1)}%)',
            ),
            const SizedBox(width: 18),
            _LegendDot(
              color: secondaryColor,
              label:
                  '$secondaryLabel (${(secondaryPct * 100).toStringAsFixed(1)}%)',
            ),
          ],
        ),
      ],
    );
  }
}

class _LegendDot extends StatelessWidget {
  final Color color;
  final String label;
  const _LegendDot({required this.color, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 11,
          height: 11,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _DonutPainter extends CustomPainter {
  final double primaryRatio;
  final Color primaryColor;
  final Color secondaryColor;
  final Color trackColor;

  _DonutPainter({
    required this.primaryRatio,
    required this.primaryColor,
    required this.secondaryColor,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) / 2) - 16;
    const strokeWidth = 26.0;
    final rect = Rect.fromCircle(center: center, radius: radius);

    final bgPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, bgPaint);

    final p1 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..color = primaryColor;

    final p2 = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt
      ..color = secondaryColor;

    const startAngle = -math.pi / 2;
    final sweep1 = primaryRatio * 2 * math.pi;
    final sweep2 = (1.0 - primaryRatio) * 2 * math.pi;

    canvas.drawArc(rect, startAngle, sweep1, false, p1);
    canvas.drawArc(rect, startAngle + sweep1, sweep2, false, p2);
  }

  @override
  bool shouldRepaint(covariant _DonutPainter oldDelegate) =>
      oldDelegate.primaryRatio != primaryRatio ||
      oldDelegate.primaryColor != primaryColor ||
      oldDelegate.secondaryColor != secondaryColor;
}

class YearlyGrowthBarChart extends StatelessWidget {
  final List<YearlyScheduleRow> rows;
  final Color primaryColor;
  final Color secondaryColor;
  final String primaryLabel;
  final String secondaryLabel;

  const YearlyGrowthBarChart({
    super.key,
    required this.rows,
    required this.primaryColor,
    required this.secondaryColor,
    required this.primaryLabel,
    required this.secondaryLabel,
  });

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) {
      return const SizedBox(
        height: 180,
        child: Center(child: Text('No schedule data')),
      );
    }

    // Downsample if > 15 years so bars stay crisp on mobile screens
    final displayRows = rows.length <= 14
        ? rows
        : [
            for (int i = 0; i < rows.length; i++)
              if (i == 0 ||
                  i == rows.length - 1 ||
                  i % ((rows.length / 12).ceil()) == 0)
                rows[i]
          ];

    final maxTotal = displayRows.fold<double>(
      1.0,
      (m, r) => math.max(m, math.max(r.balance, r.investedOrPaid + r.returnsOrInterest)),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 210,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: displayRows.map((row) {
              final totalBar = math.max(0.0, row.balance);
              final totalRatio = (totalBar / maxTotal).clamp(0.04, 1.0);
              final invRatio = totalBar <= 0
                  ? 0.5
                  : (row.investedOrPaid / totalBar).clamp(0.0, 1.0);
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 3),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.bottomCenter,
                          child: FractionallySizedBox(
                            heightFactor: totalRatio,
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(6),
                              ),
                              child: Column(
                                children: [
                                  Expanded(
                                    flex: ((1 - invRatio) * 100).round().clamp(1, 100),
                                    child: Container(color: secondaryColor),
                                  ),
                                  Expanded(
                                    flex: (invRatio * 100).round().clamp(1, 100),
                                    child: Container(color: primaryColor),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Y${row.year}',
                        style: Theme.of(context).textTheme.labelSmall,
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _LegendDot(color: primaryColor, label: primaryLabel),
            const SizedBox(width: 18),
            _LegendDot(color: secondaryColor, label: secondaryLabel),
          ],
        ),
      ],
    );
  }
}

class ComparisonBarPair extends StatelessWidget {
  final String labelA;
  final double valueA;
  final String formattedA;
  final Color colorA;
  final String labelB;
  final double valueB;
  final String formattedB;
  final Color colorB;

  const ComparisonBarPair({
    super.key,
    required this.labelA,
    required this.valueA,
    required this.formattedA,
    required this.colorA,
    required this.labelB,
    required this.valueB,
    required this.formattedB,
    required this.colorB,
  });

  @override
  Widget build(BuildContext context) {
    final maxVal = math.max(1.0, math.max(valueA.abs(), valueB.abs()));
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _barRow(context, labelA, formattedA, (valueA / maxVal).clamp(0.04, 1.0), colorA),
        const SizedBox(height: 12),
        _barRow(context, labelB, formattedB, (valueB / maxVal).clamp(0.04, 1.0), colorB),
      ],
    );
  }

  Widget _barRow(
    BuildContext context,
    String label,
    String formatted,
    double ratio,
    Color color,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w600)),
            Text(formatted,
                style: TextStyle(fontWeight: FontWeight.w800, color: color)),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: ratio,
            minHeight: 14,
            backgroundColor: Theme.of(context).dividerColor.withOpacity(0.15),
            valueColor: AlwaysStoppedAnimation<Color>(color),
          ),
        ),
      ],
    );
  }
}
