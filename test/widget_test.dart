import 'package:flutter_test/flutter_test.dart';
import 'package:restaurant_menu/config/api_config.dart';
import 'package:restaurant_menu/main.dart';

void main() {
  setUpAll(() async {
    await ApiConfig.init();
  });

  testWidgets('App loads menu screen', (WidgetTester tester) async {
    await tester.pumpWidget(const RestaurantApp());
    expect(find.text('ڕێستۆرانتەکەم'), findsOneWidget);
  });
}
