import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'models.dart';

class AppDatabase {
  static Database? _db;

  static Future<Database> get db async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'jadwal.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE master(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            kode TEXT, profil TEXT, t TEXT, l TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE jadwal(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            tgl TEXT, urut INTEGER,
            kode TEXT, profil TEXT, ket TEXT,
            jumlah INTEGER DEFAULT 0, cek INTEGER DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE catatan(tgl TEXT PRIMARY KEY, isi TEXT)
        ''');
        await db.execute('''
          CREATE TABLE periode(tutup TEXT PRIMARY KEY, master TEXT)
        ''');
      },
    );
    return _db!;
  }

  // ---- Master ----
  static Future<List<Master>> getMaster() async {
    final rows = await (await db).query('master', orderBy: 'kode, id');
    return rows.map(Master.fromMap).toList();
  }

  static Future<int> insertMaster(Master m) async =>
      (await db).insert('master', m.toMap());

  static Future<int> updateMaster(Master m) async =>
      (await db).update('master', m.toMap(), where: 'id=?', whereArgs: [m.id]);

  static Future<int> deleteMaster(int id) async =>
      (await db).delete('master', where: 'id=?', whereArgs: [id]);

  static Future<void> clearMaster() async => (await db).delete('master');

  // ---- Jadwal ----
  static Future<List<Jadwal>> getJadwal(String tgl) async {
    final rows = await (await db).query(
      'jadwal',
      where: 'tgl=?',
      whereArgs: [tgl],
      orderBy: 'urut, id',
    );
    return rows.map(Jadwal.fromMap).toList();
  }

  static Future<int> maxUrut(String tgl) async {
    final r = await (await db).rawQuery(
      'SELECT IFNULL(MAX(urut),0) as m FROM jadwal WHERE tgl=?',
      [tgl],
    );
    return (r.first['m'] as int?) ?? 0;
  }

  static Future<int> insertJadwal(Jadwal j) async =>
      (await db).insert('jadwal', j.toMap());

  static Future<int> updateJadwal(Jadwal j) async =>
      (await db).update('jadwal', j.toMap(), where: 'id=?', whereArgs: [j.id]);

  static Future<int> deleteJadwal(int id) async =>
      (await db).delete('jadwal', where: 'id=?', whereArgs: [id]);

  static Future<void> setUrut(int id, int urut) async =>
      (await db).update('jadwal', {'urut': urut}, where: 'id=?', whereArgs: [id]);

  static Future<String?> prevTgl(String tgl) async {
    final r = await (await db).rawQuery(
      'SELECT MAX(tgl) as m FROM jadwal WHERE tgl<?',
      [tgl],
    );
    return r.first['m'] as String?;
  }

  static Future<List<BelumCekRow>> belumCek(String batas) async {
    final rows = await (await db).rawQuery('''
      SELECT tgl, kode, profil, jumlah FROM jadwal
      WHERE cek=0 AND jumlah>0 AND tgl>?
      ORDER BY tgl, urut
    ''', [batas]);
    return rows.map(BelumCekRow.fromMap).toList();
  }

  static Future<int> countBelumCek(String awal, String akhir) async {
    final r = await (await db).rawQuery('''
      SELECT COUNT(*) as c FROM jadwal
      WHERE cek=0 AND jumlah>0 AND tgl>? AND tgl<=?
    ''', [awal, akhir]);
    return (r.first['c'] as int?) ?? 0;
  }

  static Future<bool> hasJadwalInRange(String awal, String akhir) async {
    final r = await (await db).rawQuery('''
      SELECT 1 FROM jadwal WHERE tgl>? AND tgl<=? AND jumlah>0 LIMIT 1
    ''', [awal, akhir]);
    return r.isNotEmpty;
  }

  static Future<List<Jadwal>> getJadwalRange(String awal, String tutup) async {
    final rows = await (await db).query(
      'jadwal',
      where: 'tgl>? AND tgl<=?',
      whereArgs: [awal, tutup],
      orderBy: 'tgl, urut, id',
    );
    return rows.map(Jadwal.fromMap).toList();
  }

  // ---- Catatan ----
  static Future<String> getCatatan(String tgl) async {
    final r = await (await db).query('catatan', where: 'tgl=?', whereArgs: [tgl]);
    if (r.isEmpty) return '';
    return r.first['isi'] as String? ?? '';
  }

  static Future<void> saveCatatan(String tgl, String isi) async {
    await (await db).insert(
      'catatan',
      {'tgl': tgl, 'isi': isi},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  // ---- Periode ----
  static Future<String> lastTutup() async {
    final r = await (await db).rawQuery("SELECT IFNULL(MAX(tutup),'') as m FROM periode");
    return (r.first['m'] as String?) ?? '';
  }

  static Future<void> insertPeriode(String tutup, String masterJson) async {
    await (await db).insert(
      'periode',
      {'tutup': tutup, 'master': masterJson},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  static Future<List<Map<String, dynamic>>> getPeriodeRows() async {
    return (await db).query('periode', orderBy: 'tutup');
  }

  static Future<List<PeriodeInfo>> loadArsip() async {
    final list = await getPeriodeRows();
    var awal = '';
    final result = <PeriodeInfo>[];
    for (final p in list) {
      final tutup = p['tutup'] as String;
      final rows = await getJadwalRange(awal, tutup);
      final byDate = <String, List<Jadwal>>{};
      for (final j in rows) {
        byDate.putIfAbsent(j.tgl, () => []).add(j);
      }
      final hari = byDate.length;
      final total = rows.fold<int>(0, (s, j) => s + j.jumlah);
      final sudah = rows.where((j) => j.cek == 1 && j.jumlah > 0).length;
      final belum = rows.where((j) => j.cek == 0 && j.jumlah > 0).length;
      List<List<String>> masterSnap = [];
      try {
        final decoded = jsonDecode(p['master'] as String? ?? '[]') as List;
        masterSnap = decoded
            .map((e) => (e as List).map((x) => x.toString()).toList())
            .toList();
      } catch (_) {}
      final mulai = byDate.keys.isEmpty
          ? tutup
          : (byDate.keys.toList()..sort()).first;
      result.add(PeriodeInfo(
        awal: awal,
        mulai: mulai,
        tutup: tutup,
        hari: hari,
        total: total,
        sudahCek: sudah,
        belumCek: belum,
        master: masterSnap,
      ));
      awal = tutup;
    }
    return result.reversed.toList();
  }
}
