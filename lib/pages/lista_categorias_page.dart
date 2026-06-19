import 'package:flutter/material.dart';
import '../data/categoria_dao.dart';
import '../data/produto_dao.dart';
import '../model/categoria.dart';
import '../widgets/categoria_form_dialog.dart';

class ListaCategoriasPage extends StatefulWidget {
  final List<Categoria> categorias;
  final Future<void> Function() onAtualizar;

  const ListaCategoriasPage({
    super.key,
    required this.categorias,
    required this.onAtualizar,
  });

  @override
  State<ListaCategoriasPage> createState() => _ListaCategoriasPageState();
}

class _ListaCategoriasPageState extends State<ListaCategoriasPage> {
  final CategoriaDao _categoriaDao = CategoriaDao();
  final ProdutoDao _produtoDao = ProdutoDao();

  Future<void> _abrirForm({Categoria? categoriaAtual}) async {
    final key = GlobalKey<CategoriaFormDialogState>();

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(
            categoriaAtual == null
                ? 'Nova Categoria'
                : 'Editar Categoria (${categoriaAtual.id})',
          ),
          content: CategoriaFormDialog(
            key: key,
            categoriaAtual: categoriaAtual,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () async {
                if (key.currentState != null && key.currentState!.formValido()) {
                  final categoria = key.currentState!.getCategoria();

                  if (categoriaAtual == null) {
                    await _categoriaDao.inserir(categoria);
                  } else {
                    categoria.id = categoriaAtual.id;
                    await _categoriaDao.atualizar(categoria);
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

  Future<void> _excluirCategoria(Categoria categoria) async {
    if (categoria.id == null) return;

    final categoriaEmUso =
    await _produtoDao.existeProdutoNaCategoria(categoria.id!);

    if (categoriaEmUso) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Não é possível excluir esta categoria porque existem produtos vinculados a ela.',
          ),
        ),
      );
      return;
    }

    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Confirmar exclusão'),
          content: Text('Deseja excluir a categoria "${categoria.nome}"?'),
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
      await _categoriaDao.excluir(categoria.id!);
      await widget.onAtualizar();

      if (!mounted) return;

      setState(() {});

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Categoria excluída com sucesso'),
        ),
      );
    }
  }

  Widget _criarBody() {
    if (widget.categorias.isEmpty) {
      return const Center(
        child: Text(
          'Nenhuma categoria cadastrada',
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
      itemCount: widget.categorias.length,
      itemBuilder: (context, index) {
        final categoria = widget.categorias[index];

        return Card(
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: () => _abrirForm(categoriaAtual: categoria),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                children: [
                  Container(
                    width: 54,
                    height: 54,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE3F2FD),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.category,
                      color: Color(0xFF1565C0),
                      size: 30,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Text(
                      categoria.nome,
                      style: const TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF101828),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Excluir categoria',
                    icon: const Icon(
                      Icons.delete_outline,
                      color: Colors.red,
                    ),
                    onPressed: () => _excluirCategoria(categoria),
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
        title: const Text('Categorias'),
      ),
      body: _criarBody(),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirForm(),
        icon: const Icon(Icons.add),
        label: const Text('Categoria'),
      ),
    );
  }
}