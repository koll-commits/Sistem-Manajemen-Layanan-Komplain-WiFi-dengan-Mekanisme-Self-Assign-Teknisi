import 'dart:io';
import 'queue.dart';
import 'komplain.dart';
import 'riwayat.dart';
class ManajemenTugas {
  static Queue antrian = Queue();
  static File _fileCsv = File('data/komplain.csv');
  
  static void inisialisasi() {
    antrian.QueueOperation(100);
    _loadDariCsv();
  }

  static void _loadDariCsv() {
    if (!_fileCsv.existsSync()) return;
    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    for (String baris in baris) {
      List<String> kolom = baris.split(',');
      if (kolom.length >= 5 && kolom[4] == 'masuk') {
        Map<String, String> data = {
          'id': kolom[0],
          'idPelanggan': kolom[1],
          'idTeknisi': kolom[2],
          'keterangan': kolom[3],
          'status': kolom[4],
        };
        antrian.enqueue(data);
      }
    }
  }
  static void tambahKeAntrian(Komplain k) {
    Map<String, String> data = {
      'id': k.id ?? '',
      'idPelanggan': k.idPelanggan ?? '',
      'idTeknisi': '',
      'keterangan': k.deskripsi ?? '',
      'status': 'masuk',
    };
    antrian.enqueue(data);
  }
  static void ambilTugas(String idTeknisi) {
    if (antrian.isEmpty()) {
      print("Tidak ada tugas dalam antrian.");
      return;
    }
    Map<String, String>? data = antrian.dequeue();
    if (data == null) {
      print("Tidak ada tugas dalam antrian.");
      return;
    }

    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    for (int i = 0; i < baris.length; i++) {
      List<String> kolom = baris[i].split(',');
      if (kolom.length >= 5 && kolom[0] == data['id'] && kolom[4] == 'masuk') {
        kolom[2] = idTeknisi;
        kolom[4] = 'proses';
        baris[i] = kolom.join(',');
        break;
      }
    }
    _fileCsv.writeAsStringSync(baris.join('\n') + '\n');
    print("\nTugas berhasil diambil:");
    print("ID Laporan  : ${data['id']}");
    print("Deskripsi   : ${data['keterangan']}");
    print("ID Teknisi  : $idTeknisi");
    print("ID Pelanggan: ${data['idPelanggan']}");
  }
  static void lihatAntrian() {
    if (!_fileCsv.existsSync()) {
      print("Antrian kosong.");
      return;
    }
    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    List<String> antrianList = [];
    for (String baris in baris) {
      List<String> kolom = baris.split(',');
      if (kolom.length >= 5 && kolom[4] == 'masuk') {
        antrianList.add(baris);
      }
    }
    if (antrianList.isEmpty) {
      print("Antrian kosong.");
      return;
    }
    print("\n=========================== Antrian Tugas ==========================");
    int no = 1;
    for (String baris in antrianList) {
      List<String> kolom = baris.split(',');
      print(" $no. ${kolom[0]} - ${kolom[1]} - ${kolom[3]}");
      no++;
    }
    print("====================================================================");
  }
  static void lihatTugasAktif() {
    if (!_fileCsv.existsSync()) {
      print("Tidak ada tugas aktif.");
      return;
    }
    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    List<String> tugasAktifList = [];
    for (String baris in baris) {
      List<String> kolom = baris.split(',');
      if (kolom.length >= 5 && kolom[4] == 'proses') {
        tugasAktifList.add(baris);
      }
    }
    if (tugasAktifList.isEmpty) {
      print("Tidak ada tugas aktif.");
      return;
    }
    print("\n=================== Tugas Aktif ===================");
    int no = 1;
    for (String baris in tugasAktifList) {
      List<String> kolom = baris.split(',');
      print(" $no. ${kolom[0]} - ${kolom[1]} - ${kolom[3]} (${kolom[2]})");
      no++;
    }
    print("===================================================");
  }
  static void selesaikanTugas(String idLaporan) {
    if (!_fileCsv.existsSync()) {
      print("Laporan $idLaporan tidak ditemukan.");
      return;
    }
    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    int indexDitemukan = -1;
    for (int i = 0; i < baris.length; i++) {
      List<String> kolom = baris[i].split(',');
      if (kolom.length >= 5 && kolom[0] == idLaporan && kolom[4] == 'proses') {
        indexDitemukan = i;
        break;
      }
    }
    if (indexDitemukan == -1) {
      print("Laporan $idLaporan tidak ditemukan atau belum diproses.");
      return;
    }
    List<String> kolom = baris[indexDitemukan].split(',');

    String waktu = DateTime.now().toString().substring(0, 16);
    Map<String, String> dataRiwayat = {
      'id': kolom[0],
      'nama': kolom[1],
      'keterangan': kolom[3],
      'idTeknisi': kolom[2],
      'status': 'selesai',
      'waktu': waktu,
    };
    Riwayat.tambahRiwayat(dataRiwayat);
    baris.removeAt(indexDitemukan);
    _fileCsv.writeAsStringSync(baris.join('\n') + (baris.isNotEmpty ? '\n' : ''));
    print("\nTugas berhasil diselesaikan!");
    print("ID Laporan : ${kolom[0]}");
    print("Deskripsi  : ${kolom[3]}");
    print("Status     : Selesai");
  }
}