import 'dart:math' as math;

import '../models/simulation.dart';

class Installment {
  const Installment({
    required this.month,
    required this.payment,
    required this.interest,
    required this.principal,
    required this.balance,
  });

  final int month;
  final int payment;
  final int interest;
  final int principal;
  final int balance;
}

class MortgageResult {
  const MortgageResult({
    required this.principal,
    required this.monthlyPayment,
    required this.incomeShare,
    required this.isEligible,
    required this.schedule,
  });

  final int principal;
  final int monthlyPayment;
  final double incomeShare;
  final bool isEligible;
  final List<Installment> schedule;

  int get totalInterest => schedule.fold(0, (sum, row) => sum + row.interest);
  int get totalPayment => principal + totalInterest;
}

class MortgageCalculator {
  const MortgageCalculator();

  // Ubah konstanta ini untuk latihan perubahan aturan bisnis saat demo.
  static const int minimumDownPaymentPercent = 10;
  static const int minimumTermYears = 5;
  static const int maximumTermYears = 25;
  static const int maximumIncomePercent = 30;

  static String? validateHousePrice(int? value) {
    return value == null || value <= 0
        ? 'Masukkan harga rumah di atas Rp0.'
        : null;
  }

  static String? validateDownPayment(int? value, int? housePrice) {
    if (value == null || value < 0) return 'Masukkan uang muka yang valid.';
    if (housePrice == null || housePrice <= 0) return null;
    if (value > housePrice) {
      return 'Uang muka tidak boleh melebihi harga rumah.';
    }
    if (value / housePrice < minimumDownPaymentPercent / 100) {
      return 'Uang muka minimal $minimumDownPaymentPercent% dari harga rumah.';
    }
    return null;
  }

  static String? validateTerm(int? value) {
    if (value == null || value < minimumTermYears || value > maximumTermYears) {
      return 'Pilih tenor antara $minimumTermYears dan $maximumTermYears tahun.';
    }
    return null;
  }

  static String? validateInterest(double? value, {int? housePrice}) {
    if (value == null || !value.isFinite || value < 0) {
      return 'Masukkan bunga tahunan 0% atau lebih.';
    }
    // Jaga pembayaran dan akumulasi bunga di rentang bilangan bulat yang presisi.
    if (housePrice != null &&
        housePrice * (1 + value / 100 * maximumTermYears) >= 9007199254740991) {
      return 'Kombinasi bunga dan harga rumah terlalu besar untuk dihitung.';
    }
    return null;
  }

  static String? validateIncome(int? value) {
    return value == null || value <= 0
        ? 'Masukkan penghasilan di atas Rp0.'
        : null;
  }

  MortgageResult calculate(Simulation simulation, {int? termYears}) {
    final term = termYears ?? simulation.termYears;
    final validationError =
        validateHousePrice(simulation.housePrice) ??
        validateDownPayment(simulation.downPayment, simulation.housePrice) ??
        validateTerm(term) ??
        validateInterest(
          simulation.annualInterest,
          housePrice: simulation.housePrice,
        ) ??
        validateIncome(simulation.monthlyIncome);
    if (validationError != null) throw ArgumentError(validationError);

    final principal = simulation.housePrice - simulation.downPayment;
    final monthlyRate = simulation.annualInterest / 1200;
    final months = term * 12;
    final exactPayment = _annuityPayment(principal, monthlyRate, months);
    final payment = exactPayment.round();
    final incomeShare = payment / simulation.monthlyIncome;

    return MortgageResult(
      principal: principal,
      monthlyPayment: payment,
      incomeShare: incomeShare,
      isEligible: incomeShare <= maximumIncomePercent / 100,
      schedule: List.unmodifiable(
        _schedule(principal, monthlyRate, payment, months),
      ),
    );
  }

  double _annuityPayment(int principal, double rate, int months) {
    if (rate == 0) return principal / months;
    if (rate < 1e-8) {
      // The equivalent sum avoids subtracting nearly equal doubles.
      var factor = 1.0;
      var discountedMonths = 0.0;
      for (var month = 0; month < months; month++) {
        factor /= 1 + rate;
        discountedMonths += factor;
      }
      return principal / discountedMonths;
    }
    return principal * rate / (1 - math.pow(1 + rate, -months));
  }

  List<Installment> _schedule(
    int principal,
    double rate,
    int payment,
    int months,
  ) {
    var balance = principal;
    return List.generate(months, (index) {
      final interest = (balance * rate).round();
      // Sesuaikan cicilan terakhir agar pembulatan rupiah tidak menyisakan saldo.
      final principalPaid = index == months - 1
          ? balance
          : (payment - interest).clamp(0, balance);
      balance -= principalPaid;
      return Installment(
        month: index + 1,
        payment: principalPaid + interest,
        interest: interest,
        principal: principalPaid,
        balance: balance,
      );
    });
  }
}
