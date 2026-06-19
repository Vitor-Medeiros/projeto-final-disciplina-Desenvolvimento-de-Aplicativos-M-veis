class Produto {
  static const nomeTabela = 'produtos';
  static const campoId = '_id';
  static const campoNome = 'nome';
  static const campoCategoria = 'categoria_id';
  static const campoQuantidade = 'quantidade';
  static const campoObservacao = 'observacao';
  static const campoPrecoCompra = 'preco_compra';
  static const campoPrecoVenda = 'preco_venda';
  static const campoImagem = 'imagem';

  int? id;
  String nome;
  int categoriaId;
  int quantidade;
  String? observacao;
  double? compra;
  double? venda;
  String? imagem;

  Produto({
    this.id,
    required this.nome,
    required this.categoriaId,
    this.quantidade = 0,
    this.observacao,
    this.compra,
    this.venda,
    this.imagem,
  });

  Map<String, dynamic> toMap() {
    return {
      campoId: id,
      campoNome: nome,
      campoCategoria: categoriaId,
      campoQuantidade: quantidade,
      campoObservacao: observacao,
      campoPrecoCompra: compra,
      campoPrecoVenda: venda,
      campoImagem: imagem,
    };
  }

  factory Produto.fromMap(Map<String, dynamic> map) {
    return Produto(
      id: map[campoId],
      nome: map[campoNome],
      categoriaId: map[campoCategoria],
      quantidade: map[campoQuantidade] ?? 0,
      observacao: map[campoObservacao],
      compra: map[campoPrecoCompra] != null
          ? (map[campoPrecoCompra] as num).toDouble()
          : null,
      venda: map[campoPrecoVenda] != null
          ? (map[campoPrecoVenda] as num).toDouble()
          : null,
      imagem: map[campoImagem],
    );
  }
}