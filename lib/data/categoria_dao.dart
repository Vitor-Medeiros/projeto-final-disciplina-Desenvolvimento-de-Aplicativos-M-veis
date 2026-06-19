import 'package:sqflite/sqflite.dart';
import '../model/categoria.dart';
import 'database_provider.dart';

class CategoriaDao {
  Future<int> inserir(Categoria c) async {
    final db = await DatabaseProvider.instance.database;
    return db.insert(Categoria.nomeTabela, c.toMap());
  }

  Future<List<Categoria>> listar() async {
    final db = await DatabaseProvider.instance.database;
    final result = await db.query(Categoria.nomeTabela);
    return result.map((e) => Categoria.fromMap(e)).toList();
  }

  Future<int> atualizar(Categoria c) async {
    final db = await DatabaseProvider.instance.database;
    return db.update(
      Categoria.nomeTabela,
      c.toMap(),
      where: '_id = ?',
      whereArgs: [c.id],
    );
  }

  Future<int> excluir(int id) async {
    final db = await DatabaseProvider.instance.database;
    return db.delete(
      Categoria.nomeTabela,
      where: '_id = ?',
      whereArgs: [id],
    );
  }
}