import 'dart:io';
import 'manajemen_tugas.dart';

enum StatusKomplain {
  masuk('Masuk'),
  proses('Sedang Diproses'),
  selesai('Selesai'),
  batal('Dibatalkan');

  final String label;
  const StatusKomplain(this.label);
}

enum JenisLaporan {
  gangguan('Gangguan'),
  pasangBaru('Pasang Baru');

  final String label;
  const JenisLaporan(this.label);

  static JenisLaporan fromString(String value) {
    switch (value) {
      case '1':
      case 'gangguan':
        return JenisLaporan.gangguan;
      case '2':
      case 'pasang_baru':
        return JenisLaporan.pasangBaru;
      default:
        throw ArgumentError('Jenis laporan tidak valid: $value');
    }
  }
}

class Komplain {
  static List<Komplain> daftarKomplain = [];
  static Map<String, Komplain> mapKomplain = {};

  String? id;
  String? nama;
  String? alamat;
  String? noHp;
  String? idPelanggan;
  String? idTeknisi;
  String? deskripsi;
  StatusKomplain status;
  JenisLaporan jenisLaporan;
  DateTime? createdAt;

  File _fileCsv = File('data/komplain.csv');

  Komplain({
    this.id,
    this.nama,
    this.alamat,
    this.noHp,
    this.idPelanggan,
    required this.deskripsi,
    required this.jenisLaporan,
    this.status = StatusKomplain.masuk,
    this.idTeknisi,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  void simpanCsv() {
    if (!_fileCsv.parent.existsSync()) {
      _fileCsv.parent.createSync(recursive: true);
    }
    String dataKomplain =
        "$id,$idPelanggan,$idTeknisi,$deskripsi,${status.name},${jenisLaporan.name},$createdAt\n";
    _fileCsv.writeAsStringSync(dataKomplain, mode: FileMode.append);

    ManajemenTugas.tambahKeAntrian(this);

    print("\nData berhasil disimpan");
  }

  void updateStatus(StatusKomplain statusBaru) {
    status = statusBaru;
  }

  static void _muatDariCsv() {
    daftarKomplain.clear();
    mapKomplain.clear();

    File file = File('data/komplain.csv');
    if (!file.existsSync()) return;

    List<String> baris = file.readAsLinesSync().where((b) => b.isNotEmpty).toList();
    for (String baris in baris) {
      List<String> kolom = baris.split(',');
      if (kolom.length >= 6) {
        Komplain k = Komplain(
          id: kolom[0],
          idPelanggan: kolom[1],
          idTeknisi: kolom[2],
          deskripsi: kolom[3],
          status: StatusKomplain.values.firstWhere((e) => e.name == kolom[4]),
          jenisLaporan: JenisLaporan.values.firstWhere((e) => e.name == kolom[5]),
        );
        daftarKomplain.add(k);
        mapKomplain[k.id!] = k;
      }
    }
  }

  @override
  String toString() {
    String teksDeskripsi = deskripsi ?? "";
    return 'Komplain[$id] $teksDeskripsi | ${status.label}';
  }

  //==============FUNGSI UNTUK MEMBUAT LAPORAN GANGGUAN=============//

  void inputGangguan() {
    stdout.write('| ID Pelanggan : ');
    String idPelangganInput = stdin.readLineSync() ?? '';
    if (idPelangganInput.isEmpty) {
      print('ID Pelanggan tidak boleh kosong.');
      return;
    }

    final filePelanggan = File('data/pelanggan.csv');
    if (!filePelanggan.existsSync()) {
      print('Belum ada data pelanggan.');
      return;
    }
    bool terdaftar = false;
    List<String> barisPelanggan = filePelanggan.readAsLinesSync();
    for (String baris in barisPelanggan) {
      if (baris.isEmpty) continue;
      List<String> kolom = baris.split(',');
      if (kolom[0] == idPelangganInput) {
        terdaftar = true;
        break;
      }
    }
    if (!terdaftar) {
      print('ID Pelanggan tidak ditemukan!');
      return;
    }

    stdout.write(' Keterangan   : ');
    String keterangan = stdin.readLineSync() ?? '';

    if (keterangan.isEmpty) {
      print('Keterangan tidak boleh kosong.');
      return;
    }

    _muatDariCsv();
    int jumlahBaris = daftarKomplain.length;
    String idLaporan = 'KP${(jumlahBaris + 1).toString().padLeft(3, '0')}';

    while (mapKomplain.containsKey(idLaporan)) {
      jumlahBaris++;
      idLaporan = 'KP${(jumlahBaris + 1).toString().padLeft(3, '0')}';
    }

    Komplain komplainBaru = Komplain(
      id: idLaporan,
      idPelanggan: idPelangganInput,
      deskripsi: keterangan,
      jenisLaporan: JenisLaporan.gangguan,
      status: StatusKomplain.masuk,
      idTeknisi: "-",
    );

    komplainBaru.simpanCsv();

    print('\nLaporan Berhasil Dibuat!');
    print('ID Laporan: $idLaporan');
    print('Jenis     : ${JenisLaporan.gangguan.label}');
    print('Waktu     : ${komplainBaru.createdAt.toString().substring(0, 16)}');
    print('Status    : ${komplainBaru.status.label}');
  }


  void inputPasangBaru() {
    print('\n|──── Masukkan Data Pelanggan Baru ────|');

    stdout.write(' Nama         : ');
    String nama = stdin.readLineSync() ?? '';

    stdout.write(' No. HP       : ');
    String noHp = stdin.readLineSync() ?? '';

    stdout.write(' Alamat       : ');
    String alamat = stdin.readLineSync() ?? '';

    if (nama.isEmpty || alamat.isEmpty) {
      print('Nama dan Alamat tidak boleh kosong.');
      return;
    }

    stdout.write(' Keterangan   : ');
    String keterangan = stdin.readLineSync() ?? '';
    if (keterangan.isEmpty) {
      print('Keterangan tidak boleh kosong.');
      return;
    }

    stdout.write('|──────────────────────────────────────────────|');

    File filePelanggan = File('data/pelanggan.csv');
    int jumlahPelanggan = 0;
    if (filePelanggan.existsSync()) {
      jumlahPelanggan =
          filePelanggan.readAsLinesSync().where((b) => b.isNotEmpty).length;
    }
    String idPelangganBaru = 'P${(jumlahPelanggan + 1).toString().padLeft(3, '0')}';

    if (!filePelanggan.parent.existsSync()) {
      filePelanggan.parent.createSync(recursive: true);
    }
    String dataPelanggan = "$idPelangganBaru,$nama,$alamat,$noHp\n";
    filePelanggan.writeAsStringSync(dataPelanggan, mode: FileMode.append);

    _muatDariCsv();
    int jumlahBaris = daftarKomplain.length;
    String idLaporan = 'KP${(jumlahBaris + 1).toString().padLeft(3, '0')}';

    while (mapKomplain.containsKey(idLaporan)) {
      jumlahBaris++;
      idLaporan = 'KP${(jumlahBaris + 1).toString().padLeft(3, '0')}';
    }

    Komplain komplainBaru = Komplain(
      id: idLaporan,
      idPelanggan: idPelangganBaru,
      deskripsi: keterangan,
      jenisLaporan: JenisLaporan.pasangBaru,
      status: StatusKomplain.masuk,
      idTeknisi: "-",
    );
    komplainBaru.simpanCsv();
    print('\n Laporan Berhasil Dibuat!  ');
    print('ID Laporan  : ${komplainBaru.id}');
    print('ID Pelanggan: $idPelangganBaru');
    print('Jenis       : Pasang Baru');
    print('Status      : ${komplainBaru.status.label}');
  }

  void buatLaporan() {
    print('\n|──────────────────────────────────────────────|');
    print('|                BUAT LAPORAN                  |');
    print('|──────────────────────────────────────────────|');
    print(' Jenis laporan :');
    print(' 1. Gangguan');
    print(' 2. Pasang Baru');
    stdout.write(' Pilihan      : ');
    String pilihan = stdin.readLineSync() ?? '';
    if (pilihan == '1') {
      inputGangguan();
    } else if (pilihan == '2') {
      inputPasangBaru();
    } else {
      print('Pilihan tidak valid.');
    }
  }
}
