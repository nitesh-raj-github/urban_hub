import 'package:flutter_test/flutter_test.dart';
import 'package:urban_hub/core/format.dart';

void main() {
  test('rupees uses Indian grouping', () {
    expect(formatRupees(500), '₹500');
    expect(formatRupees(8500), '₹8,500');
    expect(formatRupees(24000), '₹24,000');
    expect(formatRupees(100000), '₹1,00,000');
    expect(formatRupees(12345678), '₹1,23,45,678');
  });

  test('plural keeps a single unit singular', () {
    expect(plural(1, 'hour'), '1 hour');
    expect(plural(4, 'week'), '4 weeks');
  });
}
