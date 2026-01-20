import 'package:flutter/material.dart';

/// 文字水印 Widget
class TextWaterMark extends StatelessWidget {
  final String text;
  final double fontSize;
  final Color color;
  final double opacity;
  final double rotate;
  final double spacing;
  final Alignment alignment;
  final EdgeInsets padding;
  final FontWeight fontWeight;
  final String? fontFamily;

  const TextWaterMark({
    super.key,
    required this.text,
    this.fontSize = 14,
    this.color = Colors.black,
    this.opacity = 0.1,
    this.rotate = -45,
    this.spacing = 150,
    this.alignment = Alignment.center,
    this.padding = EdgeInsets.zero,
    this.fontWeight = FontWeight.normal,
    this.fontFamily,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: CustomPaint(
        painter: _TextWaterMarkPainter(
          text: text,
          fontSize: fontSize,
          color: color.withAlpha((opacity * 255).toInt()),
          rotate: rotate,
          spacing: spacing,
          alignment: alignment,
          padding: padding,
          fontWeight: fontWeight,
          fontFamily: fontFamily,
        ),
      ),
    );
  }
}

/// 文字水印绘制器
class _TextWaterMarkPainter extends CustomPainter {
  final String text;
  final double fontSize;
  final Color color;
  final double rotate;
  final double spacing;
  final Alignment alignment;
  final EdgeInsets padding;
  final FontWeight fontWeight;
  final String? fontFamily;

  _TextWaterMarkPainter({
    required this.text,
    required this.fontSize,
    required this.color,
    required this.rotate,
    required this.spacing,
    required this.alignment,
    required this.padding,
    required this.fontWeight,
    this.fontFamily,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final textStyle = TextStyle(
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      fontFamily: fontFamily,
    );

    final textPainter = TextPainter(
      text: TextSpan(text: text, style: textStyle),
      textDirection: TextDirection.ltr,
    )..layout();

    final radians = rotate * 3.14159 / 180;
    final textWidth = textPainter.width;
    final textHeight = textPainter.height;

    // 计算水印间距
    final horizontalSpacing = textWidth + spacing;
    final verticalSpacing = textHeight + spacing;

    // 根据对齐方式计算起始位置
    final offsetX = padding.left + alignment.x * (size.width - padding.horizontal) / 2;
    final offsetY = padding.top + alignment.y * (size.height - padding.vertical) / 2;

    // 保存画布状态
    canvas.save();

    // 平移画布
    canvas.translate(offsetX, offsetY);

    // 旋转画布
    canvas.rotate(radians);

    // 绘制重复的水印
    for (var x = -size.width; x < size.width * 2; x += horizontalSpacing) {
      for (var y = -size.height; y < size.height * 2; y += verticalSpacing) {
        canvas.save();
        canvas.translate(x, y);
        textPainter.paint(canvas, Offset.zero);
        canvas.restore();
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _TextWaterMarkPainter oldDelegate) {
    return text != oldDelegate.text ||
        fontSize != oldDelegate.fontSize ||
        color != oldDelegate.color ||
        rotate != oldDelegate.rotate ||
        spacing != oldDelegate.spacing ||
        alignment != oldDelegate.alignment ||
        padding != oldDelegate.padding ||
        fontWeight != oldDelegate.fontWeight ||
        fontFamily != oldDelegate.fontFamily;
  }
}
