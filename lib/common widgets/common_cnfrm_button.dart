import 'package:flutter/material.dart';
import 'package:make_choice/utils/appFonts.dart';

class CommonConfirmButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final BoxDecoration decoration;
  final Color textColor; // Text color parameter
  final double fontSize; // Font size parameter

  const CommonConfirmButton({
    Key? key,
    required this.text,
    required this.onTap,
    required this.decoration,
    this.textColor = Colors.white, // Default text color
    this.fontSize = 14.0, // Default font size
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 10), // Adjust vertical padding
        decoration: decoration,
        child: Center(
          child: Text(
            text,
            style: AppFonts.IBMPlexSans.copyWith(
              fontSize: fontSize, // Use dynamic font size
              color: textColor, // Use dynamic text color
            ),
          ),
        ),
      ),
    );
  }
}
