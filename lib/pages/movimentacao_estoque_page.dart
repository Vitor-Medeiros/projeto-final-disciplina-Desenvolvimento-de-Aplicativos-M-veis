import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../data/produto_dao.dart';
import '../model/movimentacao.dart';
import '../model/produto.dart';

class MovimentacaoEstoquePage extends StatefulWidget {
  final List<Produto> produtos;
  final Future<void> Function(Movimentacao) onMovimentacaoSalva;

  const MovimentacaoEstoquePage({
    super.key,
    required this.produtos,
    required this.onMovimentacaoSalva,
  });

  @override
  State<MovimentacaoEstoquePage> createState() =>
      _MovimentacaoEstoquePageState();
}

class _MovimentacaoEstoquePageState extends State<MovimentacaoEstoquePage>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Movimentação'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(
              icon: Icon(Icons.arrow_downward),
              text: 'Entrada',
            ),
            Tab(
              icon: Icon(Icons.arrow_upward),
              text: 'Saída',
            ),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          MovimentacaoTab(
            produtos: widget.produtos,
            tipo: TipoMovimentacao.entrada,
            onSalvar: widget.onMovimentacaoSalva,
          ),
          MovimentacaoTab(
            produtos: widget.produtos,
            tipo: TipoMovimentacao.saida,
            onSalvar: widget.onMovimentacaoSalva,
          ),
        ],
      ),
    );
  }
}

class MovimentacaoTab extends StatefulWidget {
  final List<Produto> produtos;
  final TipoMovimentacao tipo;
  final Future<void> Function(Movimentacao) onSalvar;

  const MovimentacaoTab({
    super.key,
    required this.produtos,
    required this.tipo,
    required this.onSalvar,
  });

  @override
  State<MovimentacaoTab> createState() => _MovimentacaoTabState();
}

class _MovimentacaoTabState extends State<MovimentacaoTab> {
  final ProdutoDao _produtoDao = ProdutoDao();
  final Map<int, TextEditingController> _quantidades = {};

  bool get _entrada => widget.tipo == TipoMovimentacao.entrada;

  @override
  void initState() {
    super.initState();
    _recriarControllers();
  }

  @override
  void didUpdateWidget(covariant MovimentacaoTab oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.produtos.length != widget.produtos.length) {
      _limparControllers();
      _recriarControllers();
    }
  }

  void _recriarControllers() {
    for (var produto in widget.produtos) {
      if (produto.id != null) {
        _quantidades[produto.id!] = TextEditingController();
      }
    }
  }

  void _limparControllers() {
    for (var controller in _quantidades.values) {
      controller.dispose();
    }
    _quantidades.clear();
  }

  @override
  void dispose() {
    _limparControllers();
    super.dispose();
  }

  Future<void> _salvarMovimentacao() async {
    final List<ItemMovimentacao> itens = [];

    for (var produto in widget.produtos) {
      if (produto.id == null) continue;

      final controller = _quantidades[produto.id!];
      final qtd = int.tryParse(controller?.text ?? '') ?? 0;

      if (qtd > 0) {
        if (!_entrada && qtd > produto.quantidade) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Estoque insuficiente para ${produto.nome}. Disponível: ${produto.quantidade}',
              ),
            ),
          );
          return;
        }

        itens.add(
          ItemMovimentacao(
            produto: produto,
            quantidade: qtd,
          ),
        );
      }
    }

    if (itens.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Digite pelo menos uma quantidade'),
        ),
      );
      return;
    }

    for (var item in itens) {
      if (_entrada) {
        item.produto.quantidade += item.quantidade;
      } else {
        item.produto.quantidade -= item.quantidade;
      }

      await _produtoDao.atualizar(item.produto);
      _quantidades[item.produto.id!]?.clear();
    }

    final movimentacao = Movimentacao(
      itens: itens,
      tipo: widget.tipo,
      data: DateTime.now(),
    );

    await widget.onSalvar(movimentacao);

    if (!mounted) return;

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          _entrada
              ? 'Entrada registrada com sucesso'
              : 'Saída registrada com sucesso',
        ),
        backgroundColor: _entrada ? Colors.green : Colors.red,
      ),
    );
  }

  Widget _cabecalho() {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: _entrada ? Colors.green.shade50 : Colors.red.shade50,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: _entrada ? Colors.green : Colors.red,
            child: Icon(
              _entrada ? Icons.arrow_downward : Icons.arrow_upward,
              color: Colors.white,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              _entrada
                  ? 'Informe as quantidades que entraram no estoque.'
                  : 'Informe as quantidades que saíram do estoque.',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
                color: _entrada ? Colors.green.shade900 : Colors.red.shade900,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _produtoItem(Produto produto) {
    final controller = _quantidades[produto.id!]!;
    final estoqueBaixo = produto.quantidade <= 5;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(14),
              ),
              child: const Icon(
                Icons.inventory_2,
                color: Color(0xFF1565C0),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    produto.nome,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Estoque atual: ${produto.quantidade}',
                    style: TextStyle(
                      fontSize: 13,
                      color:
                      estoqueBaixo ? Colors.red.shade700 : Colors.black54,
                      fontWeight:
                      estoqueBaixo ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              width: 86,
              child: TextField(
                controller: controller,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                textAlign: TextAlign.center,
                decoration: const InputDecoration(
                  hintText: 'Qtd',
                  contentPadding: EdgeInsets.symmetric(
                    vertical: 8,
                    horizontal: 8,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.produtos.isEmpty) {
      return const Center(
        child: Text(
          'Nenhum produto cadastrado',
          style: TextStyle(
            fontSize: 18,
            color: Colors.black54,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          _cabecalho(),
          Expanded(
            child: ListView.builder(
              itemCount: widget.produtos.length,
              itemBuilder: (context, index) {
                final produto = widget.produtos[index];

                if (produto.id == null) {
                  return const SizedBox.shrink();
                }

                return _produtoItem(produto);
              },
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor:
                _entrada ? Colors.green.shade700 : Colors.red.shade700,
              ),
              onPressed: _salvarMovimentacao,
              icon: Icon(
                _entrada ? Icons.check_circle : Icons.remove_circle,
              ),
              label: Text(
                _entrada ? 'Salvar Entrada' : 'Salvar Saída',
              ),
            ),
          ),
        ],
      ),
    );
  }
}