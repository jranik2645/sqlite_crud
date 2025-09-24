import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:sqlite_database/model/contact.dart';

class MyDbHelper {
  ///data  path and date  deceleration krona///
  static Future<Database> initDb() async {
    var dbPath = await getDatabasesPath();
    var path = join(dbPath, 'contact.db');

    return await openDatabase(path, version: 1, onCreate: _onCreate);
  }

  ///Database table create kroa
  static _onCreate(Database db, int version) async {
    var sql =
        '''CREATE TABLE tbl_contact(id INTEGER PRIMARY KEY, name TEXT, phone TEXT)''';

    await db.execute(sql);
  }

  ///Database create krona
  static Future<int> createContact(Contact contact) async {
    Database db = await MyDbHelper.initDb();
    return db.insert('tbl_contact', contact.toMap());
  }

  ///DATABASE READ KRONA
  static Future<List<Contact>> readContact() async {
    Database db = await MyDbHelper.initDb();
    var contact = await db.query('tbl_contact');
    List<Contact> contactList = contact.isNotEmpty
        ? contact.map((e) => Contact.fromMap(e)).toList()
        : [];

    return contactList;
  }

  static Future<int> updateContact(Contact contact) async {
    Database db = await MyDbHelper.initDb();
    return db.update(
      'tbl_contact',
      contact.toMap(),
      where: 'id=?',
      whereArgs: [contact.id],
    );
  }

  static Future<int> deletedContact(int id) async {
    Database db = await MyDbHelper.initDb();
    return await db.delete('tbl_contact', where: 'id=?', whereArgs: [id]);
  }
}
