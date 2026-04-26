// test/widget_test.dart
// اختبار الوحدات الأساسي

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:task_manager/main.dart';

void main() {
  testWidgets('App smoke test - يتحقق من بدء التطبيق بدون أخطاء', (WidgetTester tester) async {
    await tester.pumpWidget(const TaskFlowApp());
    expect(find.byType(MaterialApp), findsOneWidget);
  });
}
