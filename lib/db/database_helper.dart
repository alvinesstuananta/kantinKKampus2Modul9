import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/pesanan.dart';

class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  Database? _database;
  final List<Pesanan> _webPesanan = [];
  int _webAutoId = 1;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final path = join(await getDatabasesPath(), 'kantin_kampus.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pesanan (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            ringkasan_item TEXT NOT NULL,
            total_item INTEGER NOT NULL,
            total_harga INTEGER NOT NULL,
            tanggal TEXT NOT NULL
          )
        ''');
      },
    );
  }

  Future<int> tambahPesanan(Pesanan pesanan) async {
    if (kIsWeb) {
      final idBaru = _webAutoId++;
      _webPesanan.insert(
        0,
        Pesanan(
          id: idBaru,
          ringkasanItem: pesanan.ringkasanItem,
          totalItem: pesanan.totalItem,
          totalHarga: pesanan.totalHarga,
          tanggal: pesanan.tanggal,
        ),
      );
      return idBaru;
    }
    final db = await database;
    return db.insert('pesanan', pesanan.toMap());
  }

  Future<List<Pesanan>> ambilSemuaPesanan() async {
    if (kIsWeb) {
      return List<Pesanan>.from(_webPesanan);
    }
    final db = await database;
    final hasil = await db.query('pesanan', orderBy: 'id DESC');
    return hasil.map((baris) => Pesanan.fromMap(baris)).toList();
  }

  Future<int> ubahPesanan(Pesanan pesanan) async {
    if (kIsWeb) {
      final index = _webPesanan.indexWhere((item) => item.id == pesanan.id);
      if (index < 0) return 0;
      _webPesanan[index] = pesanan;
      return 1;
    }
    final db = await database;
    return db.update(
      'pesanan',
      pesanan.toMap(),
      where: 'id = ?',
      whereArgs: [pesanan.id],
    );
  }

  Future<int> hapusPesanan(int id) async {
    if (kIsWeb) {
      final panjangAwal = _webPesanan.length;
      _webPesanan.removeWhere((item) => item.id == id);
      return panjangAwal - _webPesanan.length;
    }
    final db = await database;
    return db.delete('pesanan', where: 'id = ?', whereArgs: [id]);
  }
}
