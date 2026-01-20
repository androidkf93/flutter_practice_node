import 'dart:math' as math;
import 'package:flutter_practice_note/water_mark_painter.dart';
import 'package:flutter/material.dart';

class TextWaterMarkPainter extends WaterMarkPainter {
  double rotate; // 文本旋转的度数，是角度不是弧度
  TextStyle textStyle; // 文本样式
  EdgeInsets padding; // 文本的 padding
  String text; // 文本
  TextDirection textDirection; // 文本方向
  TextWaterMarkPainter({
    key,
    double? rotate,
    EdgeInsets? padding,
    TextDirection? textDirection,
    TextStyle? textStyle,
    required this.text,
  }) : assert(rotate == null || rotate >= -90 && rotate <= 90),
       rotate = rotate ?? 0,
       textDirection = textDirection ?? TextDirection.ltr,
       padding = padding ?? const EdgeInsets.all(10.0),
       textStyle = textStyle ?? const TextStyle(color: Color.fromARGB(20, 0, 0, 0), fontSize: 14);

  @override
  Size paintUnit(Canvas canvas, double devicePixelRatio) {
   /* final size = MediaQueryData.fromWindow(window).size;
    _painter(size, canvas, devicePixelRatio);
    return size;*/
    //构建文本画笔
    TextPainter painter = TextPainter(
      text: TextSpan(text: text, style: textStyle),     //添加文本和样式
      textDirection: TextDirection.ltr,
      textScaleFactor: devicePixelRatio,
    );
    //对文本进行布局
    painter.layout();
    //文本占用的真实宽度
    final textWidth = painter.width;
    //文本占用的真实高度
    final textHeight = painter.height;

    // 将弧度转化为度数
    final radians = math.pi * rotate / 180;
    //通过三角函数计算旋转后的位置和size
    final orgSin = math.sin(radians);
    final sin = orgSin.abs();
    final cos = math.cos(radians).abs();

    final width = textWidth * cos;
    final height = textWidth * sin;
    final adjustWidth = (textHeight * sin);
    final adjustHeight = textHeight * cos;

    // 为什么要平移？下面解释
    if (orgSin >= 0) {
      // 旋转角度为正
      canvas.translate(adjustWidth + padding.left, padding.top);
    } else {
      // 旋转角度为负
      canvas.translate(padding.left, height + padding.top);
    }
    canvas.rotate(radians);
    // 绘制文本
    painter.paint(canvas, Offset.zero);
    return Size(
      (width + adjustWidth + padding.horizontal),
      (height + adjustHeight + padding.vertical),
    );
  }

  _painter(Size size, Canvas canvas, double devicePixelRatio) {
    final Alignment alignment = Alignment.center;
    final spacing = 10;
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
  bool shouldRepaint(TextWaterMarkPainter oldPainter) {
    return oldPainter.rotate != rotate ||
        oldPainter.text != text ||
        oldPainter.padding != padding ||
        oldPainter.textDirection != textDirection ||
        oldPainter.textStyle != textStyle;
  }

  TextStyle _handleTextStyle(double devicePixelRatio) {
    var style = textStyle;
    double scale(attr) => attr == null ? 1.0 : devicePixelRatio;
    return style.apply(
      decorationThicknessFactor: scale(style.decorationThickness),
      letterSpacingFactor: scale(style.letterSpacing),
      wordSpacingFactor: scale(style.wordSpacing),
      heightFactor: scale(style.height),
    );
  }
}
