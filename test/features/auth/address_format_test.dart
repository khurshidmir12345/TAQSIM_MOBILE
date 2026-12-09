import 'package:flutter_test/flutter_test.dart';

import 'package:taqseem/features/auth/presentation/screens/location_picker_screen.dart';

void main() {
  test('qisqa manzil: ko\'cha uy, mahalla, shahar', () {
    expect(
      formatNominatimAddress({
        'display_name': 'uzun manzil, O\'zbekiston',
        'address': {
          'road': 'Amir Temur ko\'chasi',
          'house_number': '12',
          'suburb': 'Yunusobod',
          'city': 'Toshkent',
          'country': 'O\'zbekiston',
        },
      }),
      "Amir Temur ko'chasi 12, Yunusobod, Toshkent",
    );
  });

  test('O\'zbekistondagi javob: tuman va mahalla', () {
    expect(
      formatNominatimAddress({
        'address': {
          'district': 'Yunusobod Tumani',
          'city': 'Qashqar mahalla',
          'country': 'Oʻzbekiston',
        },
      }),
      'Yunusobod Tumani, Qashqar mahalla',
    );
  });

  test('tarkibi bo\'lmasa to\'liq manzil, umuman bo\'lmasa null', () {
    expect(formatNominatimAddress({'display_name': 'Chust'}), 'Chust');
    expect(formatNominatimAddress({'error': 'Unable to geocode'}), isNull);
    expect(formatNominatimAddress(null), isNull);
  });
}
