import 'package:flutter_test/flutter_test.dart';
import 'package:mohe/app.dart';

void main() {
  testWidgets('启动页与登录页显示应用名', (tester) async {
    await tester.pumpWidget(const MoheApp());

    // Splash 阶段
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('墨盒'), findsWidgets);

    // 等 Splash 计时器触发，进入登录页
    await tester.pump(const Duration(milliseconds: 1400));
    expect(find.text('墨盒'), findsWidgets);
    expect(find.text('进入'), findsWidgets);
  });
}
