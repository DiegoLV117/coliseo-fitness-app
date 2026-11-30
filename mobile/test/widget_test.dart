import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:coliseo_fitness/main.dart';

void main() {
  testWidgets('La app arranca mostrando el indicador de carga', (tester) async {
    await tester.pumpWidget(const ColiseoApp());
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
}
