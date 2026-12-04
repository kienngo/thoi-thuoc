import 'package:flutter_test/flutter_test.dart';
import 'package:thoi_thuoc/data/content.dart';

void main() {
  test('formatMoney thêm dấu chấm hàng nghìn', () {
    expect(formatMoney(0), '0 đ');
    expect(formatMoney(25000), '25.000 đ');
    expect(formatMoney(1234567), '1.234.567 đ');
  });

  test('ftndLabel', () {
    expect(ftndLabel(2), 'Rất thấp');
    expect(ftndLabel(6), 'Cao');
    expect(ftndLabel(9), 'Rất cao');
  });
}
