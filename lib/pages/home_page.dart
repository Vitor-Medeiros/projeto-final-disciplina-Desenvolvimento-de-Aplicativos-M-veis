import 'package:flutter/material.dart';
import '../data/categoria_dao.dart';
import '../data/produto_dao.dart';
import '../model/categoria.dart';
import '../model/movimentacao.dart';
import '../model/produto.dart';
import 'lista_categorias_page.dart';
import 'lista_produtos_page.dart';
import 'movimentacao_estoque_page.dart';
import 'relatorio_page.dart';
import 'consulta_cep_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _paginaAtual = 0;

  final CategoriaDao _categoriaDao = CategoriaDao();
  final ProdutoDao _produtoDao = ProdutoDao();

  List<Produto> _produtos = [];
  List<Categoria> _categorias = [];
  final List<Movimentacao> _historico = [];

  bool _carregando = true;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final categorias = await _categoriaDao.listar();
    final produtos = await _produtoDao.listar();

    setState(() {
      _categorias = categorias;
      _produtos = produtos;
      _carregando = false;
    });
  }

  Future<void> recarregarCategorias() async {
    final categorias = await _categoriaDao.listar();
    setState(() {
      _categorias = categorias;
    });
  }

  Future<void> recarregarProdutos() async {
    final produtos = await _produtoDao.listar();
    setState(() {
      _produtos = produtos;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    final paginas = [
      ListaProdutosPage(
        produtos: _produtos,
        categorias: _categorias,
        onAtualizar: recarregarProdutos,
      ),
      ListaCategoriasPage(
        categorias: _categorias,
        onAtualizar: () async {
          await recarregarCategorias();
          await recarregarProdutos();
        },
      ),
      MovimentacaoEstoquePage(
        produtos: _produtos,
        onMovimentacaoSalva: (mov) async {
          _historico.insert(0, mov);
          await recarregarProdutos();
          setState(() {});
        },
      ),
      RelatorioPage(
        historico: _historico,
      ),
      const ConsultaCepPage(),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: paginas[_paginaAtual],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha(25),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: NavigationBar(
          selectedIndex: _paginaAtual,
          height: 72,
          backgroundColor: Colors.white,
          indicatorColor: const Color(0xFFE3F2FD),
          labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          onDestinationSelected: (index) {
            setState(() {
              _paginaAtual = index;
            });
          },
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.inventory_2_outlined),
              selectedIcon: Icon(Icons.inventory_2),
              label: 'Produtos',
            ),
            NavigationDestination(
              icon: Icon(Icons.category_outlined),
              selectedIcon: Icon(Icons.category),
              label: 'Categorias',
            ),
            NavigationDestination(
              icon: Icon(Icons.sync_alt_outlined),
              selectedIcon: Icon(Icons.sync_alt),
              label: 'Mov.',
            ),
            NavigationDestination(
              icon: Icon(Icons.analytics_outlined),
              selectedIcon: Icon(Icons.analytics),
              label: 'Relatório',
            ),
            NavigationDestination(
              icon: Icon(Icons.location_on_outlined),
              selectedIcon: Icon(Icons.location_on),
              label: 'CEP',
            ),
          ],
        ),
      ),
    );
  }
}