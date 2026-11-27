import 'package:flutter_test/flutter_test.dart';
import 'package:einbuergerungstest/monetization.dart';

void main() {
  test('pass days from product id', () {
    expect(Pro.passDays('com.roidnet.einbuergerungstest.pass_1week'), 7);
    expect(Pro.passDays('com.roidnet.einbuergerungstest.pass_1month'), 30);
    expect(Pro.passDays('com.roidnet.einbuergerungstest.pro_lifetime'), isNull);
  });
  test('expiry = purchase date + days, latest wins', () {
    final t = DateTime.utc(2027, 1, 1);
    final e = Pro.passExpiryMs([
      ('x.pass_1week', t),
      ('x.pass_1month', t.add(const Duration(days: 1))),
    ]);
    expect(e, t.add(const Duration(days: 31)).millisecondsSinceEpoch);
  });
}
