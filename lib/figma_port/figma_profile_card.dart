import 'package:flutter/material.dart';

/// กรอบฟอร์มสีขาวไล่สี (Rectangle49 จาก Figma)
class FigmaProfileCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;

  const FigmaProfileCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(16, 16, 16, 12),
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      decoration: const BoxDecoration(
        borderRadius: BorderRadius.all(Radius.circular(13)),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(32, 83, 63, 0.8),
            offset: Offset(-3, -1),
            blurRadius: 10,
          ),
        ],
        gradient: LinearGradient(
          begin: Alignment(0.0, 1.6),
          end: Alignment(-1.6, 0.0),
          colors: [Color(0xFFFFFFFF), Color(0xFFDCF5E3)],
        ),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(13)),
        child: Container(
          padding: padding,
          color: Colors.white.withOpacity(0.02),
          child: child,
        ),
      ),
    );
  }
}
