import 'package:flutter_test/flutter_test.dart';
import 'package:simulasi_kpr/models/simulation.dart';
import 'package:simulasi_kpr/services/mortgage_calculator.dart';

Simulation example({
  int housePrice = 125000000,
  int downPayment = 25000000,
  int termYears = 10,
  double annualInterest = 12,
  int monthlyIncome = 4000000,
}) => Simulation(
  id: 'contoh',
  name: 'Rumah contoh',
  housePrice: housePrice,
  downPayment: downPayment,
  termYears: termYears,
  annualInterest: annualInterest,
  monthlyIncome: monthlyIncome,
);

void main() {
  const calculator = MortgageCalculator();

  test('pokok Rp100 juta dengan bunga 12% selama 10 tahun', () {
    final result = calculator.calculate(example());
    expect(result.principal, 100000000);
    expect(result.monthlyPayment, 1434709);
    expect(result.schedule.length, 120);
  });

  test('bunga, pokok dan saldo pada bulan pertama sesuai contoh', () {
    final first = calculator.calculate(example()).schedule.first;
    expect(first.month, 1);
    expect(first.interest, 1000000);
    expect(first.principal, 434709);
    expect(first.balance, 99565291);
  });

  test('cicilan Rp1.434.709 tidak layak pada penghasilan Rp4 juta', () {
    final result = calculator.calculate(example());
    expect(result.incomeShare, greaterThan(0.30));
    expect(result.isEligible, isFalse);
  });

  test('DP Rp25 juta ditolak untuk harga Rp500 juta', () {
    expect(
      () => calculator.calculate(example(housePrice: 500000000)),
      throwsArgumentError,
    );
  });

  test('DP tepat 10% dan tenor pada kedua batas diterima', () {
    for (final term in [5, 25]) {
      final result = calculator.calculate(
        example(housePrice: 500000000, downPayment: 50000000, termYears: term),
      );
      expect(result.schedule.length, term * 12);
    }
  });

  test('uang muka penuh menghasilkan pokok nol dan DP berlebih ditolak', () {
    final result = calculator.calculate(example(downPayment: 125000000));
    expect(result.principal, 0);
    expect(result.monthlyPayment, 0);
    expect(result.schedule.last.balance, 0);
    expect(
      () => calculator.calculate(example(downPayment: 125000001)),
      throwsArgumentError,
    );
  });

  test('tenor di luar batas ditolak', () {
    for (final term in [4, 26]) {
      expect(
        () => calculator.calculate(example(termYears: term)),
        throwsArgumentError,
      );
    }
  });

  test('cicilan tepat 30% penghasilan masih layak', () {
    final result = calculator.calculate(
      example(
        housePrice: 120000000,
        downPayment: 12000000,
        annualInterest: 0,
        monthlyIncome: 3000000,
      ),
    );
    expect(result.monthlyPayment, 900000);
    expect(result.incomeShare, 0.30);
    expect(result.isEligible, isTrue);
  });

  test('cicilan sedikit di atas 30% penghasilan tidak layak', () {
    final result = calculator.calculate(
      example(
        housePrice: 120000000,
        downPayment: 12000000,
        annualInterest: 0,
        monthlyIncome: 2999999,
      ),
    );
    expect(result.monthlyPayment, 900000);
    expect(result.isEligible, isFalse);
  });

  test('bunga 0% membagi pokok tanpa bunga dan menutup saldo', () {
    final result = calculator.calculate(example(annualInterest: 0));
    expect(result.monthlyPayment, 833333);
    expect(result.totalInterest, 0);
    expect(result.schedule.last.balance, 0);
    expect(result.totalPayment, 100000000);
  });

  test(
    'baris amortisasi berakhir dengan saldo nol dan seluruh pokok terbayar',
    () {
      final result = calculator.calculate(example());
      var balance = result.principal;
      for (final row in result.schedule) {
        expect(row.interest, (balance * 0.01).round());
        expect(row.payment, row.principal + row.interest);
        expect(row.balance, balance - row.principal);
        balance = row.balance;
      }
      final allPayments = result.schedule.fold<int>(
        0,
        (sum, row) => sum + row.payment,
      );
      expect(allPayments, result.totalPayment);
      expect(balance, 0);
    },
  );

  test('model memulihkan setiap atribut dari map penyimpanan', () {
    final original = example(annualInterest: 7.5);
    final restored = Simulation.fromMap(original.toMap());
    expect(restored.toMap(), original.toMap());
  });
}
