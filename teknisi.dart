import 'dart:io';

class Teknisi {
  String? _id;
  String? _nama;
  String? _noTelepon;
  bool? _status;

  static final File _fileCsv = File('data/teknisi.csv');
  static List<Teknisi> daftarTeknisi = [];
  static Map<String, Teknisi> mapTeknisi = {};

  Teknisi({String? id, String? nama, String? noTelepon, bool status = false})
      : _id = id,
        _nama = nama,
        _noTelepon = noTelepon,
        _status = status;

  String? get id => _id;
  set id(String? value) => _id = value;

  String? get nama => _nama;
  set nama(String? value) => _nama = value;

  String? get noTelepon => _noTelepon;
  set noTelepon(String? value) => _noTelepon = value;

  bool? get status => _status;
  set status(bool? value) => _status = value;


  void simpanCsv() {
    if (!_fileCsv.parent.existsSync()) {
      _fileCsv.parent.createSync(recursive: true);
    }
    String dataTeknisi = "$_id,$_nama,$_noTelepon,$_status\n";
    _fileCsv.writeAsStringSync(dataTeknisi, mode: FileMode.append);
    print("\nData berhasil disimpan");
  }


  static void tambahTeknisi() {
    print("\n|──────────────────────────────────────────────|");
    print("|                TAMBAH TEKNISI                |");
    print("|──────────────────────────────────────────────|");

    muatDariCsv();

    int jumlahBaris = daftarTeknisi.length;
    String idOtomatis = 'T${(jumlahBaris + 1).toString().padLeft(3, '0')}';

    while (mapTeknisi.containsKey(idOtomatis)) {
      jumlahBaris++;
      idOtomatis = 'T${(jumlahBaris + 1).toString().padLeft(3, '0')}';
    }
    print('ID Teknisi : $idOtomatis (Otomatis)');

    stdout.write(" Nama         : ");
    String namaInput = stdin.readLineSync() ?? "";

    stdout.write(" No Telepon   : ");
    String noTeleponInput = stdin.readLineSync() ?? "";
    print("──────────────────────────────────────────────|");

    if (idOtomatis.isEmpty || namaInput.isEmpty || noTeleponInput.isEmpty) {
      print("\nData tidak boleh kosong. Gagal menambahkan teknisi.");
      return;
    }

    Teknisi teknisiBaru = Teknisi(
      id: idOtomatis,
      nama: namaInput,
      noTelepon: noTeleponInput,
      status: true,
    );
    teknisiBaru.simpanCsv();
    daftarTeknisi.add(teknisiBaru);
    mapTeknisi[teknisiBaru.id!] = teknisiBaru;
  }

  static void muatDariCsv() {
    daftarTeknisi.clear();
    mapTeknisi.clear();

    if (!_fileCsv.existsSync()) return;

    List<String> baris = _fileCsv.readAsLinesSync().where((b) => b.isNotEmpty).toList();

    for (String b in baris) {
      List<String> data = b.split(',');
      if (data.length >= 4) {
        Teknisi t = Teknisi(
          id: data[0],
          nama: data[1],
          noTelepon: data[2],
          status: data[3] == 'true',
        );
        daftarTeknisi.add(t);
        mapTeknisi[t.id!] = t;
      }
    }
  }

  static void infoTeknisi() {
    muatDariCsv();

    if (daftarTeknisi.isEmpty) {
      print('\n Belum ada data teknisi.');
      return;
    }

    print('\n==================== DAFTAR TEKNISI ====================');
    for (int i = 0; i < daftarTeknisi.length; i++) {
      Teknisi t = daftarTeknisi[i];
      String statusTampil = (t.status == true) ? "Tersedia" : "Tidak Tersedia";
      print('${i + 1}. ID: ${t.id} | Nama: ${t.nama} | Telp: ${t.noTelepon} | Status: $statusTampil');
    }
    print('==========================================================');
  }
}