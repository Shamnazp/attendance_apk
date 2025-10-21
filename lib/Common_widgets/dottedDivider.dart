import 'package:flutter/material.dart';

Widget dottedDivider(dynamic input) {
  int dotCount;

  if (input is BuildContext) {
    final screenWidth = MediaQuery.of(input).size.width;

    const dotSize = 2.0;
    const spacing = 4.0; // horizontal padding
    final dotWithSpace = dotSize + spacing;

    dotCount = (screenWidth / dotWithSpace).floor();
  } else if (input is int) {
    // Fixed mode → use given number
    dotCount = input;
  } else {
    throw ArgumentError(
      "Invalid argument: must pass either BuildContext or int",
    );
  }

  return Row(
    mainAxisAlignment: MainAxisAlignment.center,
    children: List.generate(
      dotCount,
      (_) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 1.7),
        child: Container(
          width: 2,
          height: 2,
          decoration: const BoxDecoration(
            shape: BoxShape.circle,
            color: Colors.grey,
          ),
        ),
      ),
    ),
  );
}
