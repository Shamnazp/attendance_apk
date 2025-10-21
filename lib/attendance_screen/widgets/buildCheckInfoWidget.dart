  import 'package:flutter/material.dart';

Widget buildCheckInfo(
    IconData icon,
    String label,
    String time,
    Color color,
  ) {
    return Row(
      children: [
        Icon(icon, color: color),
        const SizedBox(width: 6),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(time, style: TextStyle(color: color)),
          ],
        ),
      ],
    );
  }