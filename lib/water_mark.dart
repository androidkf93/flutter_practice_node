import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_practice_note/water_mark_painter.dart';
import 'package:flutter/cupertino.dart';

class WaterMark extends StatefulWidget {
  /// 单元水印画笔
  final WaterMarkPainter painter;

  /// 单元水印的重复方式
  final ImageRepeat repeat;

  const WaterMark({super.key, required this.painter, this.repeat = ImageRepeat.repeat});

  @override
  State<WaterMark> createState() => _WaterMarkState();
}

class _WaterMarkState extends State<WaterMark> {
  late Future<MemoryImage> _memoryImageFuture;
  late final double devicePixelRatio;

  @override
  void initState() {
    devicePixelRatio = MediaQueryData.fromWindow(window).devicePixelRatio;
    _memoryImageFuture = _getWaterMarkImage();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox.expand(
      child: FutureBuilder(
        future: _memoryImageFuture,
        builder: (BuildContext context, AsyncSnapshot snapshot) {
          if (snapshot.connectionState != ConnectionState.done || snapshot.data == null) {
            // 如果单元水印还没有绘制好先返回一个空的Container
            return Container();
          } else {
            // 如果单元水印已经绘制好，则渲染水印
            return DecoratedBox(
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: snapshot.data, // 背景图，即我们绘制的单元水印图片
                  repeat: widget.repeat, // 指定重复方式
                  scale: devicePixelRatio,
                  alignment: Alignment.topLeft,
                  isAntiAlias: true,
                ),
              ),
            );
          }
        },
      ),
    );
  }

  @override
  void didUpdateWidget(WaterMark oldWidget) {
    if (widget.painter.runtimeType != oldWidget.painter.runtimeType ||
        widget.painter.shouldRepaint(oldWidget.painter)) {
      //先释放之前的缓存
      _memoryImageFuture.then((value) => value.evict());
      //重新绘制并缓存
      _memoryImageFuture = _getWaterMarkImage();
    }
    super.didUpdateWidget(oldWidget);
  }

  // 离屏绘制单元水印并将绘制结果转为图片缓存起来
  Future<MemoryImage> _getWaterMarkImage() async {
    // 创建一个 Canvas 进行离屏绘制，细节和原理请查看本书后面14.5节。

    if (kDebugMode) {
      print('设备像素比: $devicePixelRatio');
    }
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    // 绘制单元水印并获取其大小
    /*final size = widget.painter.paintUnit(canvas, MediaQueryData
        .fromView(View.of(context))
        .devicePixelRatio,);*/

    final size = widget.painter.paintUnit(canvas, devicePixelRatio);
    final picture = recorder.endRecording();
    if (kDebugMode) {
      print('devicePixelRatio: $devicePixelRatio width ${size.width} height ${size.height}');
    }
    //将单元水印导为图片并缓存起来
    final img = await picture.toImage(size.width.ceil(), size.height.ceil());
    final byteData = await img.toByteData(format: ImageByteFormat.png);
    final pngBytes = byteData!.buffer.asUint8List();
     return MemoryImage(pngBytes);
    /*print('devicePixelRatio2:');
    // 2. 压缩尺寸（根据 devicePixelRatio）
    final compressedWidth = (size.width / devicePixelRatio).ceil();
    final compressedHeight = (size.height / devicePixelRatio).ceil();

    // 3. 将图片转换为字节数据
    final byteData = await img.toByteData(format: ImageByteFormat.png);
    final originalBytes = byteData!.buffer.asUint8List();

    // 4. 使用 flutter_image_compress 压缩
    final compressedBytes = await FlutterImageCompress.compressWithList(
      originalBytes,
      minWidth: compressedWidth,
      minHeight: compressedHeight,
      quality: 100, // 质量 0-100
      format: CompressFormat.png,
    );
    return MemoryImage(compressedBytes);*/
  }

  @override
  void dispose() {
    //释放图片缓存
    _memoryImageFuture.then((value) => value.evict());
    super.dispose();
  }
}
