import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vyuh_node_flow/connections/connection.dart';

void main() {
  group('Connection', () {
    test('initializes with default values', () {
      final connection = Connection(
        id: 'c1',
        sourceNodeId: 'n1',
        sourcePortId: 'p1',
        targetNodeId: 'n2',
        targetPortId: 'p2',
      );

      expect(connection.color, isNull);
      expect(connection.selectedColor, isNull);
    });

    test('initializes with provided color values', () {
      const color = Color(0xFFFF0000);
      const selectedColor = Color(0xFF00FF00);

      final connection = Connection(
        id: 'c1',
        sourceNodeId: 'n1',
        sourcePortId: 'p1',
        targetNodeId: 'n2',
        targetPortId: 'p2',
        color: color,
        selectedColor: selectedColor,
      );

      expect(connection.color, equals(color));
      expect(connection.selectedColor, equals(selectedColor));
    });

    test('updates color properties reactively', () {
      final connection = Connection(
        id: 'c1',
        sourceNodeId: 'n1',
        sourcePortId: 'p1',
        targetNodeId: 'n2',
        targetPortId: 'p2',
      );

      const newColor = Color(0xFF0000FF);
      const newSelectedColor = Color(0xFFFFFF00);

      connection.color = newColor;
      connection.selectedColor = newSelectedColor;

      expect(connection.color, equals(newColor));
      expect(connection.selectedColor, equals(newSelectedColor));
    });

    test('serializes and deserializes colors correctly', () {
      const color = Color(0xFFFF0000);
      const selectedColor = Color(0xFF00FF00);

      final original = Connection(
        id: 'c1',
        sourceNodeId: 'n1',
        sourcePortId: 'p1',
        targetNodeId: 'n2',
        targetPortId: 'p2',
        color: color,
        selectedColor: selectedColor,
      );

      final json = original.toJson();

      expect(json['color'], equals('#FFFF0000'));
      expect(json['selectedColor'], equals('#FF00FF00'));

      final restored = Connection.fromJson(json);

      expect(restored.color, equals(color));
      expect(restored.selectedColor, equals(selectedColor));
    });

    test('serialization handles null colors', () {
      final original = Connection(
        id: 'c1',
        sourceNodeId: 'n1',
        sourcePortId: 'p1',
        targetNodeId: 'n2',
        targetPortId: 'p2',
      );

      final json = original.toJson();

      expect(json.containsKey('color'), isFalse);
      expect(json.containsKey('selectedColor'), isFalse);

      final restored = Connection.fromJson(json);

      expect(restored.color, isNull);
      expect(restored.selectedColor, isNull);
    });
  });
}
