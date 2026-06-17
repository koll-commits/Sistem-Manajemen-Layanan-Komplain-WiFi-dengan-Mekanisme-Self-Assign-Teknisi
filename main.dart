import 'dart:io';
import 'teknisi.dart';
import 'komplain.dart';
import 'pelanggan.dart';
import 'manajemen_tugas.dart';
import 'riwayat.dart';

void main() {
  ManajemenTugas.inisialisasi();
  Riwayat.inisialisasi();
  Komplain komplain = Komplain(
      id: '',
      idPelanggan: '',
      deskripsi: '',
      jenisLaporan: JenisLaporan.gangguan);
  Pelanggan pelanggan = Pelanggan();

  while (true) {
    print("\n=== SISTEM KOMPLAIN WiFi ===");
    print("1. Menu Pelanggan");
    print("2. Menu Teknisi");
    print("3. Menu Pengelola");
    print("0. Keluar");
    stdout.write("Pilih: ");
    String pilihan = stdin.readLineSync() ?? "";

    switch (pilihan) {
      case "1":
        menuPelanggan(komplain);
        break;
      case "2":
        menuTeknisi(komplain, pelanggan);
        break;
      case "3":
        menuPengelola(pelanggan);
        break;
      case "0":
        print("Sampai jumpa!");
        return;
      default:
        print("Pilihan salah!");
    }
  }
}

void menuPelanggan(Komplain komplain) {
  while (true) {
    print("\n=== MENU PELANGGAN ===");
    print("1. Buat Laporan");
    print("2. Lihat Laporan");
    print("0. Kembali");
    stdout.write("Pilih: ");
    String pilihan = stdin.readLineSync() ?? "";

    switch (pilihan) {
      case "1":
        komplain.buatLaporan();
        break;
      case "2":
        stdout.write("ID Pelanggan: ");
        String idPelanggan = stdin.readLineSync() ?? '';
        Riwayat.lihatRiwayatPelanggan(idPelanggan);
        break;
      case "0":
        return;
      default:
        print("Pilihan salah!");
    }
  }
}

void menuTeknisi(Komplain komplain, Pelanggan pelanggan) {
  while (true) {
    print("\n=== MENU TEKNISI ===");
    print("1. Lihat Antrian Tugas");
    print("2. Tampilkan Semua Pelanggan");
    print("3. Ambil Tugas");
    print("4. Lihat Tugas Aktif");
    print("5. Selesaikan Tugas");
    print("6. Riwayat Tugas");
    print("0. Kembali");
    stdout.write("Pilih: ");
    String pilihan = stdin.readLineSync() ?? "";

    switch (pilihan) {
      case "1":
        ManajemenTugas.lihatAntrian();
        break;
      case "2":
        Pelanggan.infoPelanggan();
        break;
      case "3":
        stdout.write("ID Teknisi: ");
        String idTeknisi = stdin.readLineSync() ?? '';
        ManajemenTugas.ambilTugas(idTeknisi);
        break;
      case "4":
        ManajemenTugas.lihatTugasAktif();
        break;
      case "5":
        stdout.write("ID Laporan: ");
        String idLaporan = stdin.readLineSync() ?? '';
        ManajemenTugas.selesaikanTugas(idLaporan);
        break;
      case "6":
        Riwayat.lihatRiwayat();
        break;
      case "0":
        return;
      default:
        print("Pilihan salah!");
    }
  }
}

void menuPengelola(Pelanggan pelanggan) {
  while (true) {
    print("\n=== MENU PENGELOLA ===");
    print("1. Tambah Teknisi");
    print("2. Tambah Pelanggan");
    print("3. Lihat Semua Teknisi");
    print("4. Lihat Semua Pelanggan");
    print("0. Kembali");
    stdout.write("Pilih: ");
    String pilihan = stdin.readLineSync() ?? "";

    switch (pilihan) {
      case "1":
        Teknisi.tambahTeknisi();
        break;
      case "2":
        Pelanggan.tambahPelanggan();
        break;
      case "3":
        Teknisi.infoTeknisi();
        break;
      case "4":
        Pelanggan.infoPelanggan();
        break;
      case "0":
        return;
      default:
        print("Pilihan salah!");
    }
  }
}
