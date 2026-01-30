import 'package:test/test.dart';
import 'package:buildstation/src/models/device.dart';

void main() {
  group('Device', () {
    test('isOnline returns true when status is device', () {
      final d = Device(id: 'abc123', model: 'Pixel', status: 'device');
      expect(d.isOnline, isTrue);
    });

    test('isOnline returns false for other statuses', () {
      for (final s in ['offline', 'unauthorized', 'no device', '']) {
        final d = Device(id: 'x', model: 'm', status: s);
        expect(d.isOnline, isFalse, reason: 'status=$s');
      }
    });

    test('toString format', () {
      final d = Device(id: 'abc', model: 'Pixel7', status: 'device');
      expect(d.toString(), 'abc (Pixel7) [device]');
    });
  });
}
