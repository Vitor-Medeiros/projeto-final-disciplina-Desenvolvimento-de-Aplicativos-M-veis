import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../model/categoria.dart';
import '../model/produto.dart';

class DatabaseProvider {
  static const _dbName = 'estoque.db';
  static const _dbVersion = 2;

  DatabaseProvider._internal();
  static final DatabaseProvider instance = DatabaseProvider._internal();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final pathDB = await getDatabasesPath();
    final path = join(pathDB, _dbName);

    return openDatabase(
      path,
      version: _dbVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${Categoria.nomeTabela}(
        ${Categoria.campoId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${Categoria.campoNome} TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${Produto.nomeTabela}(
        ${Produto.campoId} INTEGER PRIMARY KEY AUTOINCREMENT,
        ${Produto.campoNome} TEXT NOT NULL,
        ${Produto.campoCategoria} INTEGER,
        ${Produto.campoQuantidade} INTEGER,
        ${Produto.campoObservacao} TEXT,
        ${Produto.campoPrecoCompra} REAL,
        ${Produto.campoPrecoVenda} REAL,
        ${Produto.campoImagem} TEXT
      )
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        ALTER TABLE ${Produto.nomeTabela}
        ADD COLUMN ${Produto.campoImagem} TEXT
      ''');
    }
  }
}