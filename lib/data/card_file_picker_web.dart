// 仅在 web 编译时使用：用浏览器原生 input 选 PNG，不引入 Android 插件。
// ignore: avoid_web_libraries_in_flutter
import 'dart:html' as html;
import 'dart:typed_data';

Future<Uint8List?> pickCardImageBytes() async {
  final input = html.FileUploadInputElement()..accept = 'image/png';
  input.click();
  await input.onChange.first;
  final files = input.files;
  if (files == null || files.isEmpty) return null;
  final reader = html.FileReader();
  reader.readAsArrayBuffer(files.first);
  await reader.onLoad.first;
  final result = reader.result;
  if (result is ByteBuffer) return result.asUint8List();
  if (result is Uint8List) return result;
  return null;
}
