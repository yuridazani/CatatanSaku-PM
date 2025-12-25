import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SQLHelper {
  static Future<Database> db() async {
    return openDatabase(
      join(await getDatabasesPath(), 'catatansaku.db'),
      version: 1,
      onCreate: (database, version) async {
        await database.execute("""
          CREATE TABLE catatan(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            judul TEXT,
            isi TEXT
          )
        """);
      },
    );
  }

  static Future<int> tambahCatatan(String judul, String isi) async {
    final db = await SQLHelper.db();
    final data = {'judul': judul, 'isi': isi};
    return await db.insert('catatan', data);
  }

  // 3. READ (Ambil Semua Data)
  static Future<List<Map<String, dynamic>>> ambilSemuaCatatan() async {
    final db = await SQLHelper.db();
    return db.query('catatan', orderBy: "id DESC");
  }

  static Future<int> ubahCatatan(int id, String judul, String isi) async {
    final db = await SQLHelper.db();
    final data = {'judul': judul, 'isi': isi};
    return await db.update('catatan', data, where: "id = ?", whereArgs: [id]);
  }

  static Future<void> hapusCatatan(int id) async {
    final db = await SQLHelper.db();
    await db.delete('catatan', where: "id = ?", whereArgs: [id]);
  }
}