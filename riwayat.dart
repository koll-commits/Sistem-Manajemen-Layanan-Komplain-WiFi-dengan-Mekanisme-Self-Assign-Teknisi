import 'dart:io';
import 'stack.dart';

class Riwayat {
  static Stack<Map<String, String>> stack = Stack();
  static File _fileCsv = File('data/riwayat.csv');

  static void inisialisasi() {
    _loadDariCsv();
  }

  static void _loadDariCsv() {
    if (!_fileCsv.existsSync()) return;

    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    for (String baris in baris) {
      List<String> kolom = baris.split(',');
      if (kolom.length >= 6) {
        Map<String, String> data = {
          'id': kolom[0],
          'nama': kolom[1],
          'keterangan': kolom[2],
          'idTeknisi': kolom[3],
          'status': kolom[4],
          'waktu': kolom[5],
        };
        stack.push(data);
      }
    }
  }

  static void tambahRiwayat(Map<String, String> data) {
    stack.push(data);
    _simpanCsv(data);
  }

  static void _simpanCsv(Map<String, String> data) {
    if (!_fileCsv.parent.existsSync()) {
      _fileCsv.parent.createSync(recursive: true);
    }
    String baris = "${data['id']},${data['nama']},${data['keterangan']},${data['idTeknisi']},${data['status']},${data['waktu']}\n";
    _fileCsv.writeAsStringSync(baris, mode: FileMode.append);
  }

  static void _hapusDariCsv(String id) {
    if (!_fileCsv.existsSync()) return;

    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    baris.removeWhere((b) {
      List<String> kolom = b.split(',');
      return kolom.isNotEmpty && kolom[0] == id;
    });

    _fileCsv.writeAsStringSync(baris.join('\n') + (baris.isNotEmpty ? '\n' : ''));
  }

  static Map<String, String>? undoRiwayat() {
    if (stack.isEmpty()) return null;
    Map<String, String> data = stack.pop();
    _hapusDariCsv(data['id']!);
    return data;
  }

  static Map<String, String>? lihatAtas() {
    if (stack.isEmpty()) return null;
    return stack.top();
  }

  static void lihatRiwayat() {
    if (stack.isEmpty()) {
      print("Belum ada riwayat.");
      return;
    }
    print("\n=================== Riwayat Tugas ===================");
    int no = 1;
    for (int i = stack.elements.length - 1; i >= 0; i--) {
      var data = stack.elements[i];
      print(" $no. ${data['id']} - ${data['nama']} - ${data['keterangan']} (${data['idTeknisi']}) - ${data['waktu']}");
      no++;
    }
    print("======================================================");
  }

  static void lihatRiwayatPelanggan(String idPelanggan) {
    File fileKomplain = File('data/komplain.csv');
    if (!fileKomplain.existsSync()) {
      print("Belum ada riwayat.");
      return;
    }

    List<String> baris = fileKomplain.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    List<String> riwayatPelanggan = [];

    for (String baris in baris) {
      List<String> kolom = baris.split(',');
      if (kolom.length >= 6 && kolom[1] == idPelanggan) {
        riwayatPelanggan.add(baris);
      }
    }

    if (riwayatPelanggan.isEmpty) {
      print("Tidak ada riwayat untuk ID Pelanggan $idPelanggan.");
      return;
    }

    print("\n=================== Riwayat Laporan ===================");
    for (String baris in riwayatPelanggan) {
      List<String> kolom = baris.split(',');
      print("| ${kolom[0]} - ${kolom[5]} - ${kolom[3]} - ${kolom[4]}");
    }
    print("=====================================================");
  }
}
