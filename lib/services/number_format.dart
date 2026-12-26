String groupedRupiah(int amount) {
  return amount.toString().replaceAllMapped(
    RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
    (match) => '${match[1]}.',
  );
}

String rupiah(int amount) => 'Rp${groupedRupiah(amount)}';

String percent(double value) {
  final fixed = value.toStringAsFixed(2);
  return "${fixed.replaceFirst(RegExp(r'\.?0+$'), '').replaceAll('.', ',')}%";
}
