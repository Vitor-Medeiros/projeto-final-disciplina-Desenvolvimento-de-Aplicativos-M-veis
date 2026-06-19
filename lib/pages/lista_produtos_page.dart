import 'dart:io';

import 'package:flutter/material.dart';
import '../data/produto_dao.dart';
import '../model/categoria.dart';
import '../model/produto.dart';
import '../widgets/produto_form_dialog.dart';

class ListaProdutosPage extends StatefulWidget {
  final List<Produto> produtos;
  final List<Categoria> categorias;
  final Future<void> Function() onAtualizar;

  const ListaProdutosPage({
    super.key,
    required this.produtos,
    required this.categorias,
    required this.onAtualizar,
  });

  @override
  State<ListaProdutosPage> createState() => _ListaProdutosPageState();
}

class _ListaProdutosPageState extends State<ListaProdutosPage> {
  final ProdutoDao _produtoDao = ProdutoDao();

  String _getNomeCategoria(int id) {
    final categoria = widget.categorias.firstWhere(
          (cat) => cat.id == id,
      orElse: () => Categoria(id: 0, nome: 'Sem categoria'),
    );
    return categoria.nome;
  }

  Future<void> _abrirForm({Produto? produtoAtual}) async {
    if (widget.categorias.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Cadastre uma categoria primeiro')),
      );
      return;
    }

    final key = GlobalKey<ProdutoFormDialogState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            produtoAtual == null
                ? 'Novo Produto'
                : 'Editar Produto (${produtoAtual.id})',
          ),
          content: ProdutoFormDialog(
            key: key,
            produtoAtual: produtoAtual,
            categorias: widget.categorias,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                if (key.currentState != null && key.currentState!.formValido()) {
                  final produto = key.currentState!.getProduto();

                  if (produtoAtual == null) {
                    await _produtoDao.inserir(produto);
                  } else {
                    produto.id = produtoAtual.id;
                    await _produtoDao.atualizar(produto);
                  }

                  if (mounted) {
                    Navigator.pop(context);
                  }
                }
              },
              child: const Text('Salvar'),
            ),
          ],
        );
      },
    );

    await widget.onAtualizar();
    setState(() {});
  }

  Future<void> _excluirProduto(Produto produto) async {
    if (produto.id == null) return;

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmar exclusão'),
          content: Text('Deseja excluir o produto "${produto.nome}"?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Colors.red,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Excluir'),
            ),
          ],
        );
      },
    );

    if (confirmar == true) {
      await _produtoDao.excluir(produto.id!);
      await widget.onAtualizar();

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Produto excluído com sucesso')),
      );
    }
  }

  Widget _imagemProduto(Produto produto) {
    if (produto.imagem == null || produto.imagem!.isEmpty) {
      return Container(
        width: 58,
        height: 58,
        decoration: BoxDecoration(
          color: const Color(0xFFE3F2FD),
          borderRadius: BorderRadius.circular(14),
        ),
        child: const Icon(
          Icons.inventory_2,
          color: Color(0xFF1565C0),
          size: 30,
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.file(
        File(produto.imagem!),
        width: 58,
        height: 58,
        fit: BoxFit.cover,
      ),
    );
  }

  Widget _criarBody() {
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

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: widget.produtos.length,
      itemBuilder: (context, index) {
        final produto = widget.produtos[index];
        final estoqueBaixo = produto.quantidade <= 5;

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _abrirForm(produtoAtual: produto),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Row(
                children: [
                  _imagemProduto(produto),
                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          produto.nome,
                          style: const TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF101828),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _getNomeCategoria(produto.categoriaId),
                          style: const TextStyle(
                            fontSize: 13,
                            color: Color(0xFF667085),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),
                          decoration: BoxDecoration(
                            color: estoqueBaixo
                                ? Colors.red.shade50
                                : Colors.green.shade50,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            'Qtd: ${produto.quantidade}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: estoqueBaixo
                                  ? Colors.red.shade700
                                  : Colors.green.shade700,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  IconButton(
                    tooltip: 'Excluir produto',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: () => _excluirProduto(produto),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Produtos'),
      ),
      body: _criarBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirForm(),
        icon: const Icon(Icons.add),
        label: const Text('Produto'),
      ),
    );
  }
}