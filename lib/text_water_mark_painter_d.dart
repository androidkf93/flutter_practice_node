import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'water_mark_painter.dart';

class TextWaterMarkPainterD extends WaterMarkPainter {
  final double rotate; // 文本旋转的度数，是角度不是弧度
  final TextStyle textStyle; // 文本样式
  final EdgeInsets padding; // 文本的 padding
  final String text; // 文本
  final TextDirection textDirection; // 文本方向

  TextWaterMarkPainterD({
    required this.text,
    double? rotate,
    EdgeInsets? padding,
    TextDirection? textDirection,
    TextStyle? textStyle,
  })  : assert(rotate == null || rotate >= -90 && rotate <= 90),
        rotate = rotate ?? 0,
        textDirection = textDirection ?? TextDirection.ltr,
        padding = padding ?? const EdgeInsets.all(10.0),
        textStyle = textStyle ??
            const TextStyle(
              color: Color.fromARGB(20, 0, 0, 0),
              fontSize: 14,
            );

  @override
  Size paintUnit(Canvas canvas, double devicePixelRatio) {
    // 创建适应设备像素比的文本样式
    final scaledPadding = _scalePadding(padding, devicePixelRatio);

    // 构建文本画笔
    final painter = TextPainter(
      textDirection: textDirection,
      textScaleFactor: devicePixelRatio,
    );

    painter.text = TextSpan(text: text, style: textStyle);
    painter.layout();

    // 文本占用的真实宽度和高度
    final textWidth = painter.width;
    final textHeight = painter.height;

    // 将角度转化为弧度
    final radians = math.pi * rotate / 180;
    final sinValue = math.sin(radians);
    final cosValue = math.cos(radians);

    // 计算旋转后的边界
    final width = textWidth * cosValue.abs() + textHeight * sinValue.abs();
    final height = textWidth * sinValue.abs() + textHeight * cosValue.abs();

    // 保存画布状态
    canvas.save();

    // 应用平移和旋转
    canvas.translate(
      scaledPadding.left + textHeight * sinValue.abs(),
      scaledPadding.top,
    );
    canvas.rotate(radians);

    // 绘制文本
    painter.paint(canvas, Offset.zero);

    // 恢复画布状态
    canvas.restore();

    // 返回逻辑像素大小
    return Size(
      (width + scaledPadding.horizontal) ,
      (height + scaledPadding.vertical),
    );
  }

  @override
  bool shouldRepaint(TextWaterMarkPainterD oldPainter) {
    return oldPainter.rotate != rotate ||
        oldPainter.text != text ||
        oldPainter.padding != padding ||
        oldPainter.textDirection != textDirection ||
        oldPainter.textStyle != textStyle;
  }

  // 缩放 padding
  EdgeInsets _scalePadding(EdgeInsets padding, double devicePixelRatio) {
    return EdgeInsets.fromLTRB(
      padding.left * devicePixelRatio,
      padding.top * devicePixelRatio,
      padding.right * devicePixelRatio,
      padding.bottom * devicePixelRatio,
    );
  }
}