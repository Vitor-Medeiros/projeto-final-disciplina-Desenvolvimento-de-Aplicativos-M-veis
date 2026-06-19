import 'produto.dart';

enum TipoMovimentacao { entrada, saida }

class ItemMovimentacao {
  Produto produto;
  int quantidade;

  ItemMovimentacao({
    required this.produto,
    required this.quantidade,
  });
}

class Movimentacao {
  List<ItemMovimentacao> itens;
  TipoMovimentacao tipo;
  DateTime data;

  Movimentacao({
    required this.itens,
    required this.tipo,
    required this.data,
  });
}