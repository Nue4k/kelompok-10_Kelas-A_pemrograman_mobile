/// Kalimat penyemangat di header Beranda, berganti setiap hari.
const homeQuotes = [
  'Tidak ada yang lebih besar dari pada cintaku padamu',
  'Karya hebat lahir dari langkah kecil yang konsisten.',
  'Selesaikan satu tugas, lalu rayakan sebentar.',
  'Ide bagus tidak menunggu sempurna, ia menunggu dikerjakan.',
  'Kerja tim membuat mimpi besar jadi mungkin.',
  'Deadline bukan musuh, ia pengingat bahwa kita bisa.',
  'Kreativitas adalah kecerdasan yang sedang bersenang-senang.',
];

String quoteOfTheDay(DateTime now) {
  final dayOfYear = now.difference(DateTime(now.year)).inDays;
  return homeQuotes[dayOfYear % homeQuotes.length];
}
