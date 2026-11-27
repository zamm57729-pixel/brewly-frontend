import 'package:intl/intl.dart';

final NumberFormat _formatRupiah = NumberFormat.currency(
  locale: 'id_ID',
  symbol: 'Rp ',
  decimalDigits: 0,
);

/// 24000.0 -> "Rp 24.000"
String rupiah(num nilai) => _formatRupiah.format(nilai);

const List<String> _bulan = [
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

const List<String> _bulanSingkat = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

/// 2026-11-12 08:52 -> "12 November 2026, 08.52"
String tanggalWaktu(DateTime waktu) {
  final lokal = waktu.toLocal();
  final jam = lokal.hour.toString().padLeft(2, '0');
  final menit = lokal.minute.toString().padLeft(2, '0');

  return '${lokal.day} ${_bulan[lokal.month - 1]} ${lokal.year}, $jam.$menit';
}

/// 2026-11-12 -> "12 Nov 2026"
String tanggalSingkat(DateTime waktu) {
  final lokal = waktu.toLocal();

  return '${lokal.day} ${_bulanSingkat[lokal.month - 1]} ${lokal.year}';
}

/// "qris" -> "QRIS"
String labelPembayaran(String metode) {
  switch (metode) {
    case 'cash':
      return 'Cash';
    case 'qris':
      return 'QRIS';
    case 'transfer':
      return 'Transfer';
    default:
      return metode;
  }
}

/// "pending" -> "Menunggu"
String labelStatus(String status) {
  switch (status) {
    case 'pending':
      return 'Menunggu';
    case 'paid':
      return 'Lunas';
    case 'cancelled':
      return 'Dibatalkan';
    default:
      return status;
  }
}
