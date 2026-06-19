class Categoria {
  static const nomeTabela = 'categorias';
  static const campoId = '_id';
  static const campoNome = 'nome';

  int? id;
  String nome;

  Categoria({this.id, required this.nome});

  Map<String, dynamic> toMap() {
    return {
      campoId: id,
      campoNome: nome,
    };
  }

  factory Categoria.fromMap(Map<String, dynamic> map) {
    return Categoria(
      id: map[campoId],
      nome: map[campoNome],
    );
  }
}