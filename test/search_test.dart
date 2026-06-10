import 'package:flutter_test/flutter_test.dart';
import 'package:reader/controllers/editor_controller.dart';

void main() {
  test('findOffsets is case insensitive', () {
    expect(findOffsets('Alpha beta alpha', 'alpha'), [0, 11]);
  });
}
