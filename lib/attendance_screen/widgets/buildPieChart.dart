import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

Widget buildPieChart(Map<String, int> summary) {
  final hasData = summary.values.any((value) => value > 0);

  if (!hasData) {
    return SizedBox(
      height: 200,
      child: Center(
        child: Text(
          "No data available",
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
      ),
    );
  }

  final colors = {
    "Presence": Color(0xFF4CAF50),
    "Absence": Color(0xFFE53935),
    "Leave": Color(0xFFF9A825),
    "Late": Color(0xFF1E88E5),
  };

  return SizedBox(
    height: 200,
    width: double.infinity,
    child: PieChart(
      PieChartData(
        sectionsSpace: 2,
        centerSpaceRadius: 40,
        sections:
            summary.entries.map((entry) {
              final label = "${entry.value.toString().padLeft(2, '0')} \nDays";
              return PieChartSectionData(
                value: entry.value.toDouble(),
                color: colors[entry.key],
                title: label,
                titleStyle: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Colors.white,
                ),
                radius: 60,
              );
            }).toList(),
      ),
    ),
  );
}
