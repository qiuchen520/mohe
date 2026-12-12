import 'dart:typed_data';

import 'card_file_picker_stub.dart'
    if (dart.library.html) 'card_file_picker_web.dart';

/// 选一张 PNG（web 用浏览器文件框，其它平台暂不支持）。
Future<Uint8List?> pickCardImage() => pickCardImageBytes();
