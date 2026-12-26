class Simulation {
  const Simulation({
    required this.id,
    required this.name,
    required this.housePrice,
    required this.downPayment,
    required this.termYears,
    required this.annualInterest,
    required this.monthlyIncome,
  });

  factory Simulation.fromMap(Map<String, Object?> map) {
    return Simulation(
      id: map['id'] as String,
      name: map['name'] as String,
      housePrice: map['housePrice'] as int,
      downPayment: map['downPayment'] as int,
      termYears: map['termYears'] as int,
      annualInterest: (map['annualInterest'] as num).toDouble(),
      monthlyIncome: map['monthlyIncome'] as int,
    );
  }

  final String id;
  final String name;
  final int housePrice;
  final int downPayment;
  final int termYears;
  final double annualInterest;
  final int monthlyIncome;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'housePrice': housePrice,
    'downPayment': downPayment,
    'termYears': termYears,
    'annualInterest': annualInterest,
    'monthlyIncome': monthlyIncome,
  };
}
