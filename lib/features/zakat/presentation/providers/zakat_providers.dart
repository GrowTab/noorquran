import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/di/core_providers.dart';
import '../../domain/zakat_calculator.dart';

const String _kInputs = 'zakat_inputs';
const String _kPayments = 'zakat_payments';

class ZakatPayment {
  final DateTime date;
  final double amount;
  final bool isZakat; // false means sadaqah

  const ZakatPayment({required this.date, required this.amount, required this.isZakat});

  Map<String, dynamic> toMap() => {'date': date.toIso8601String(), 'amount': amount, 'zakat': isZakat};

  static ZakatPayment? fromMap(dynamic m) {
    if (m is! Map) return null;
    final date = DateTime.tryParse('${m['date']}');
    final amount = m['amount'];
    if (date == null || amount is! num) return null;
    return ZakatPayment(date: date, amount: amount.toDouble(), isZakat: m['zakat'] != false);
  }
}

/// Saved form values (as text so the fields keep exactly what was typed).
class ZakatFormNotifier extends Notifier<Map<String, String>> {
  @override
  Map<String, String> build() {
    try {
      final raw = ref.read(settingsBoxProvider).get(_kInputs);
      if (raw is Map) return {for (final e in raw.entries) '${e.key}': '${e.value}'};
    } catch (_) {}
    return {};
  }

  Future<void> set(String key, String value) async {
    state = {...state, key: value};
    try {
      await ref.read(settingsBoxProvider).put(_kInputs, state);
    } catch (_) {}
  }
}

final zakatFormProvider = NotifierProvider<ZakatFormNotifier, Map<String, String>>(ZakatFormNotifier.new);

double parseAmount(String? text) => double.tryParse((text ?? '').replaceAll(',', '').trim()) ?? 0;

final zakatInputProvider = Provider<ZakatInput>((ref) {
  final f = ref.watch(zakatFormProvider);
  return ZakatInput(
    cash: parseAmount(f['cash']),
    bankSavings: parseAmount(f['bank']),
    goldGrams: parseAmount(f['goldGrams']),
    silverGrams: parseAmount(f['silverGrams']),
    investments: parseAmount(f['investments']),
    businessStock: parseAmount(f['business']),
    moneyOwedToYou: parseAmount(f['owed']),
    debtsYouOwe: parseAmount(f['debts']),
    goldPricePerGram: parseAmount(f['goldPrice']),
    silverPricePerGram: parseAmount(f['silverPrice']),
    basis: f['basis'] == 'gold' ? NisabBasis.gold : NisabBasis.silver,
  );
});

final zakatResultProvider = Provider<ZakatResult>((ref) => calculateZakat(ref.watch(zakatInputProvider)));

class ZakatPaymentsNotifier extends Notifier<List<ZakatPayment>> {
  @override
  List<ZakatPayment> build() {
    try {
      final raw = ref.read(settingsBoxProvider).get(_kPayments);
      if (raw is List) return raw.map(ZakatPayment.fromMap).whereType<ZakatPayment>().toList();
    } catch (_) {}
    return [];
  }

  Future<void> _save() async {
    try {
      await ref.read(settingsBoxProvider).put(_kPayments, state.map((p) => p.toMap()).toList());
    } catch (_) {}
  }

  Future<void> add(ZakatPayment p) async {
    state = [p, ...state];
    await _save();
  }

  Future<void> removeAt(int index) async {
    if (index < 0 || index >= state.length) return;
    state = [...state]..removeAt(index);
    await _save();
  }
}

final zakatPaymentsProvider = NotifierProvider<ZakatPaymentsNotifier, List<ZakatPayment>>(ZakatPaymentsNotifier.new);
