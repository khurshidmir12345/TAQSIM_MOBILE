import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/l10n/translations.dart';
import '../../../auth/domain/providers/auth_provider.dart';

String _tag(BuildContext context) {
  final l = Localizations.localeOf(context);
  return l.countryCode != null && l.countryCode!.isNotEmpty
      ? '${l.languageCode}_${l.countryCode}'
      : l.languageCode;
}

/// Miqdor: butun bo'lsa kasrsiz, aks holda 2 xonagacha ("12,5").
String invQty(BuildContext context, double v) {
  final tag = _tag(context);
  if (v == v.truncateToDouble()) {
    return NumberFormat.decimalPattern(tag).format(v);
  }
  return NumberFormat.decimalPatternDigits(
    locale: tag,
    decimalDigits: 2,
  ).format(v).replaceAll(RegExp(r'[.,]?0+$'), '');
}

/// Pul: yaxlitlangan, guruhlangan ("1 250 000").
String invMoney(BuildContext context, double v) =>
    NumberFormat.decimalPattern(_tag(context)).format(v.round());

/// Do'kon valyutasi belgisi.
String invCurrency(WidgetRef ref, S s) {
  final sym = ref.read(shopProvider).selected?.currency?.symbol;
  return (sym != null && sym.isNotEmpty) ? sym : s.currency;
}

/// Kun soni: 0.5 → "0,5", 12.0 → "12".
String invDays(BuildContext context, double d) =>
    d >= 10 ? '${d.round()}' : invQty(context, (d * 10).floor() / 10);
