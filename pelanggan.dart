import 'dart:io';

class Pelanggan {
  String? _id;
  String? _nama;
  String? _alamat;
  String? _noTelepon;

  static final File _fileCsv = File('data/pelanggan.csv');
  static List<Pelanggan> daftarPelanggan = [];
  static Map<String, Pelanggan> mapPelanggan = {};

  Pelanggan({String? id, String? nama, String? alamat, String? noTelepon})
      : _id = id,
        _nama = nama,
        _alamat = alamat,
        _noTelepon = noTelepon;

  String? get id => _id;
  set id(String? value) => _id = value;

  String? get nama => _nama;
  set nama(String? value) => _nama = value;

  String? get alamat => _alamat;
  set alamat(String? value) => _alamat = value;

  String? get noTelepon => _noTelepon;
  set noTelepon(String? value) => _noTelepon = value;

  void simpanCsv() {
    if (!_fileCsv.parent.existsSync()) {
      _fileCsv.parent.createSync(recursive: true);
    }
    String dataPelanggan = "$_id,$_nama,$_alamat,$_noTelepon\n";
    _fileCsv.writeAsStringSync(dataPelanggan, mode: FileMode.append);
    print("\nData berhasil disimpan");
  }

  void tampilkanInfo() {
    print('|──────────────────────────────────────────────|');
    print('| ID Pelanggan : $_id');
    print('| Nama         : $_nama');
    print('| Alamat       : $_alamat');
    print('| No Telepon   : $_noTelepon');
    print('|──────────────────────────────────────────────|');
  }

  static void tambahPelanggan() {
    print('\n|──────────────────────────────────────────────|');
    print('|              TAMBAHKAN PELANGGAN             |');
    print('|──────────────────────────────────────────────|');

    muatDariCsv();

    int jumlahBaris = daftarPelanggan.length;
    String idOtomatis = 'P${(jumlahBaris + 1).toString().padLeft(3, '0')}';

    while (mapPelanggan.containsKey(idOtomatis)) {
      jumlahBaris++;
      idOtomatis = 'P${(jumlahBaris + 1).toString().padLeft(3, '0')}';
    }
    print('ID Pelanggan : $idOtomatis (Otomatis)');

    stdout.write(' Nama         : ');
    String nama = stdin.readLineSync() ?? '';

    stdout.write(' Alamat       : ');
    String alamat = stdin.readLineSync() ?? '';

    stdout.write(' No Telepon   : ');
    String noTelepon = stdin.readLineSync() ?? '';

    print('──────────────────────────────────────────────|');

    if (nama.isEmpty || alamat.isEmpty || noTelepon.isEmpty) {
      print('Data tidak boleh kosong.');
      return;
    }

    Pelanggan pelangganBaru = Pelanggan(
      id: idOtomatis,
      nama: nama,
      alamat: alamat,
      noTelepon: noTelepon,
    );
    pelangganBaru.simpanCsv();
    daftarPelanggan.add(pelangganBaru);
    mapPelanggan[pelangganBaru.id!] = pelangganBaru;
  }


  static void muatDariCsv() {
    daftarPelanggan.clear();
    mapPelanggan.clear();

    if (!_fileCsv.existsSync()) return;

    List<String> baris = _fileCsv
        .readAsLinesSync()
        .where((b) => b.isNotEmpty)
        .toList();

    for (String b in baris) {
      List<String> data = b.split(',');
      if (data.length >= 4) {
        Pelanggan p = Pelanggan(
          id: data[0],
          nama: data[1],
          alamat: data[2],
          noTelepon: data[3],
        );
        daftarPelanggan.add(p);
        mapPelanggan[p.id!] = p;
      }
    }
  }

  static void infoPelanggan() {
    muatDariCsv();

    if (daftarPelanggan.isEmpty) {
      print('\n Belum ada data pelanggan.');
      return;
    }

    print('\n==================== DAFTAR PELANGGAN ====================');
    for (int i = 0; i < daftarPelanggan.length; i++) {
      Pelanggan p = daftarPelanggan[i];
      print(
          '${i + 1}. ID: ${p.id} | Nama: ${p.nama} | Alamat: ${p.alamat} | Telp: ${p.noTelepon}');
    }
    print('========================================================');
  }

  @override
  String toString() => '$_nama (ID: $_id)';
}