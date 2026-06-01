import 'package:flutter/material.dart';

class CustomButton extends StatelessWidget {
  final String text;
  final VoidCallback onPressed;
  final Color? backgroundColor;

  const CustomButton({
    super.key,
    required this.text,
    required this.onPressed,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    final defaultStyle = Theme.of(context).elevatedButtonTheme.style;
    
    return ElevatedButton(
      onPressed: onPressed,
      style: backgroundColor != null
          ? defaultStyle?.copyWith(
              backgroundColor: WidgetStateProperty.all(backgroundColor),
            )
          : defaultStyle,
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
