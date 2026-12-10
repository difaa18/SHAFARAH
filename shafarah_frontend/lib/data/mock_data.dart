import '../models/app_models.dart';
class MockData {
 static const journey='Umrah Mandiri', destination='Makkah · Madinah, Arab Saudi';
 static const agenda=[
  Agenda('08.00','Persiapan keberangkatan','Bandara Internasional','Terjadwal'),
  Agenda('13.30','Tiba di Jeddah','King Abdulaziz International Airport','Menunggu'),
  Agenda('17.00','Perjalanan menuju Makkah','Jeddah → Makkah','Menunggu'),
 ];
 static const members=[
  Member('Anggota keluarga','AK','Diperbarui 2 menit lalu',true),
  Member('Teman perjalanan','TP','Lokasi tidak dibagikan',false),
  Member('Pembimbing perjalanan','PP','Diperbarui 5 menit lalu',true),
 ];
 static const costs=[
  Cost('Tiket pesawat','Transportasi',4500000,'20 Nov 2026'),
  Cost('Reservasi akomodasi','Akomodasi',3000000,'21 Nov 2026'),
  Cost('Perlengkapan ibadah','Perlengkapan',1000000,'22 Nov 2026'),
 ];
 static const budget=30000000, spent=8500000;
}
