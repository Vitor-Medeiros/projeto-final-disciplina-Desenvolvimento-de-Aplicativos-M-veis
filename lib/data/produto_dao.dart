import 'package:sqflite/sqflite.dart';
import '../model/produto.dart';
import 'database_provider.dart';

class ProdutoDao {
  Future<int> inserir(Produto p) async {
    final db = await DatabaseProvider.instance.database;
    return db.insert(Produto.nomeTabela, p.toMap());
  }

  Future<List<Produto>> listar() async {
    final db = await DatabaseProvider.instance.database;
    final result = await db.query(Produto.nomeTabela);
    return result.map((e) => Produto.fromMap(e)).toList();
  }

  Future<int> atualizar(Produto p) async {
    final db = await DatabaseProvider.instance.database;
    return db.update(
      Produto.nomeTabela,
      p.toMap(),
      where: '_id = ?',
      whereArgs: [p.id],
    );
  }

  Future<int> excluir(int id) async {
    final db = await DatabaseProvider.instance.database;
    return db.delete(
      Produto.nomeTabela,
      where: '_id = ?',
      whereArgs: [id],
    );
  }

  Future<bool> existeProdutoNaCategoria(int categoriaId) async {
    final db = await DatabaseProvider.instance.database;

    final result = await db.query(
      Produto.nomeTabela,
      columns: [Produto.campoId],
      where: '${Produto.campoCategoria} = ?',
      whereArgs: [categoriaId],
      limit: 1,
    );

    return result.isNotEmpty;
  }
}