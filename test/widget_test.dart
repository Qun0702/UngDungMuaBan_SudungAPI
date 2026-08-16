// Smoke test cơ bản cho ứng dụng BuyNest.
//
// File mặc định do `flutter create .` sinh ra tham chiếu tới một class tên
// `MyApp` (ứng dụng đếm số mặc định của Flutter). Ứng dụng của chúng ta có
// widget gốc tên `BuyNestApp` (khai báo trong lib/main.dart), nên cần sửa lại
// import và tên widget cho khớp.

import 'package:flutter_test/flutter_test.dart';

import 'package:buynest_app/main.dart';

void main() {
  testWidgets('App khởi động và hiển thị SplashScreen', (WidgetTester tester) async {
    // Build app và trigger 1 frame.
    await tester.pumpWidget(const BuyNestApp());

    // Splash screen hiển thị tên thương hiệu "BuyNest".
    expect(find.text('BuyNest'), findsOneWidget);
  });
}
