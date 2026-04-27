import '../database/database_helper.dart';
import '../models/contacto.dart';

class ContactoDao {

  // CREAR
  Future<int> insert(Contacto contacto) async {
    final db = await DatabaseHelper.database;
    return await db.insert('contactos', contacto.toMap());
  }

  // READ (obtener todos)
  Future<List<Contacto>> getAll() async {
    final db = await DatabaseHelper.database;

    final List<Map<String, dynamic>> maps =
        await db.query('contactos');

    return maps.map((map) => Contacto.fromMap(map)).toList();
  }

  // ACTUALIZAR
  Future<int> update(Contacto contacto) async {
    final db = await DatabaseHelper.database;

    return await db.update(
      'contactos',
      contacto.toMap(),
      where: 'id = ?',
      whereArgs: [contacto.id],
    );
  }

  // ELMINAR
  Future<int> delete(int id) async {
    final db = await DatabaseHelper.database;

    return await db.delete(
      'contactos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}