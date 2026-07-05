import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../models/vulnerability.dart';
import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';

class RiskPieChart extends StatelessWidget {
  final List<Vulnerability> vulnerabilities;

  const RiskPieChart({super.key, required this.vulnerabilities});

  @override
  Widget build(BuildContext context) {
    if (vulnerabilities.isEmpty) {
      return Center(
        child: Text(
          'No vulnerabilities found.',
          style: AppTextStyles.bodyLarge,
        ),
      );
    }

    final counts = {
      'Critical': 0,
      'High': 0,
      'Medium': 0,
      'Low': 0,
      'Info': 0,
    };

    for (var v in vulnerabilities) {
      final level = v.riskLevel;
      if (counts.containsKey(level)) {
        counts[level] = counts[level]! + 1;
      } else {
        // Fallback for unexpected levels
        counts['Info'] = counts['Info']! + 1;
      }
    }

    final sections = <PieChartSectionData>[];
    if (counts['Critical']! > 0) {
      sections.add(_buildSection(counts['Critical']!, AppColors.riskCritical, 'Critical'));
    }
    if (counts['High']! > 0) {
      sections.add(_buildSection(counts['High']!, AppColors.riskHigh, 'High'));
    }
    if (counts['Medium']! > 0) {
      sections.add(_buildSection(counts['Medium']!, AppColors.riskMedium, 'Medium'));
    }
    if (counts['Low']! > 0) {
      sections.add(_buildSection(counts['Low']!, AppColors.riskLow, 'Low'));
    }
    if (counts['Info']! > 0) {
      sections.add(_buildSection(counts['Info']!, AppColors.riskInfo, 'Info'));
    }

    return SizedBox(
      height: 200,
      child: PieChart(
        PieChartData(
          sections: sections,
          centerSpaceRadius: 40,
          sectionsSpace: 2,
        ),
      ),
    );
  }

  PieChartSectionData _buildSection(int value, Color color, String title) {
    return PieChartSectionData(
      color: color,
      value: value.toDouble(),
      title: value.toString(),
      radius: 50,
      titleStyle: AppTextStyles.bodyLarge.copyWith(
        fontWeight: FontWeight.bold,
        color: Colors.white,
      ),
    );
  }
}
