import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../model/movimentacao.dart';

class RelatorioPage extends StatefulWidget {
  final List<Movimentacao> historico;

  const RelatorioPage({
    super.key,
    required this.historico,
  });

  @override
  State<RelatorioPage> createState() => _RelatorioPageState();
}

enum FiltroTipo { todos, entrada, saida }

class _RelatorioPageState extends State<RelatorioPage> {
  FiltroTipo _filtro = FiltroTipo.todos;
  DateTime? _dataInicio;
  DateTime? _dataFim;

  final DateFormat _formatadorData = DateFormat('dd/MM/yyyy HH:mm');
  final DateFormat _formatadorFiltro = DateFormat('dd/MM/yyyy');

  List<Movimentacao> get _movimentacoesFiltradas {
    return widget.historico.where((m) {
      final tipoValido = _filtro == FiltroTipo.todos ||
          (_filtro == FiltroTipo.entrada &&
              m.tipo == TipoMovimentacao.entrada) ||
          (_filtro == FiltroTipo.saida && m.tipo == TipoMovimentacao.saida);

      bool dataValida = true;

      if (_dataInicio != null) {
        dataValida =
            m.data.isAfter(_dataInicio!.subtract(const Duration(days: 1)));
      }

      if (_dataFim != null) {
        dataValida =
            dataValida && m.data.isBefore(_dataFim!.add(const Duration(days: 1)));
      }

      return tipoValido && dataValida;
    }).toList();
  }

  int get _totalMovEntradas => _movimentacoesFiltradas
      .where((m) => m.tipo == TipoMovimentacao.entrada)
      .length;

  int get _totalMovSaidas => _movimentacoesFiltradas
      .where((m) => m.tipo == TipoMovimentacao.saida)
      .length;

  int get _totalProdutosMovimentados {
    int total = 0;

    for (final mov in _movimentacoesFiltradas) {
      for (final item in mov.itens) {
        total += item.quantidade;
      }
    }

    return total;
  }

  Future<void> _selecionarDataInicio() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataInicio ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _dataInicio = picked;
      });
    }
  }

  Future<void> _selecionarDataFim() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataFim ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() {
        _dataFim = picked;
      });
    }
  }

  Color _corMovimentacao(TipoMovimentacao tipo) {
    return tipo == TipoMovimentacao.entrada ? Colors.green : Colors.red;
  }

  Widget _cardResumo({
    required String titulo,
    required String valor,
    required IconData icone,
    required Color cor,
  }) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            children: [
              CircleAvatar(
                backgroundColor: cor.withAlpha(25),
                child: Icon(
                  icone,
                  color: cor,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                valor,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.black54,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _filtros() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Filtros',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<FiltroTipo>(
              value: _filtro,
              decoration: const InputDecoration(
                labelText: 'Tipo de movimentação',
              ),
              items: const [
                DropdownMenuItem(
                  value: FiltroTipo.todos,
                  child: Text('Todos'),
                ),
                DropdownMenuItem(
                  value: FiltroTipo.entrada,
                  child: Text('Entrada'),
                ),
                DropdownMenuItem(
                  value: FiltroTipo.saida,
                  child: Text('Saída'),
                ),
              ],
              onChanged: (valor) {
                if (valor != null) {
                  setState(() {
                    _filtro = valor;
                  });
                }
              },
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                OutlinedButton.icon(
                  onPressed: _selecionarDataInicio,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _dataInicio == null
                        ? 'Data início'
                        : _formatadorFiltro.format(_dataInicio!),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: _selecionarDataFim,
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    _dataFim == null
                        ? 'Data fim'
                        : _formatadorFiltro.format(_dataFim!),
                  ),
                ),
                if (_dataInicio != null || _dataFim != null)
                  OutlinedButton.icon(
                    onPressed: () {
                      setState(() {
                        _dataInicio = null;
                        _dataFim = null;
                      });
                    },
                    icon: const Icon(Icons.clear),
                    label: const Text('Limpar'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _listaMovimentacoes() {
    if (_movimentacoesFiltradas.isEmpty) {
      return const Expanded(
        child: Center(
          child: Text(
            'Nenhuma movimentação encontrada',
            style: TextStyle(
              fontSize: 16,
              color: Colors.black54,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      );
    }

    return Expanded(
      child: ListView.builder(
        itemCount: _movimentacoesFiltradas.length,
        itemBuilder: (context, index) {
          final mov = _movimentacoesFiltradas[index];
          final entrada = mov.tipo == TipoMovimentacao.entrada;
          final cor = _corMovimentacao(mov.tipo);

          return Card(
            child: ExpansionTile(
              leading: CircleAvatar(
                backgroundColor: cor.withAlpha(25),
                child: Icon(
                  entrada ? Icons.arrow_downward : Icons.arrow_upward,
                  color: cor,
                ),
              ),
              title: Text(
                entrada ? 'Entrada de estoque' : 'Saída de estoque',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: cor,
                ),
              ),
              subtitle: Text(_formatadorData.format(mov.data)),
              trailing: Text(
                '${mov.itens.length} item(ns)',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.black54,
                ),
              ),
              children: mov.itens.map((item) {
                return ListTile(
                  title: Text(
                    item.produto.nome,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  subtitle: Text(
                    'Estoque atual: ${item.produto.quantidade}',
                  ),
                  trailing: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: cor.withAlpha(25),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      'Qtd: ${item.quantidade}',
                      style: TextStyle(
                        color: cor,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Relatório'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                _cardResumo(
                  titulo: 'Entradas',
                  valor: '$_totalMovEntradas',
                  icone: Icons.arrow_downward,
                  cor: Colors.green,
                ),
                const SizedBox(width: 8),
                _cardResumo(
                  titulo: 'Saídas',
                  valor: '$_totalMovSaidas',
                  icone: Icons.arrow_upward,
                  cor: Colors.red,
                ),
                const SizedBox(width: 8),
                _cardResumo(
                  titulo: 'Produtos',
                  valor: '$_totalProdutosMovimentados',
                  icone: Icons.inventory_2,
                  cor: const Color(0xFF1565C0),
                ),
              ],
            ),
            const SizedBox(height: 8),
            _filtros(),
            const SizedBox(height: 8),
            _listaMovimentacoes(),
          ],
        ),
      ),
    );
  }
}