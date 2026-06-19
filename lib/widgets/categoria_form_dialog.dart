import 'package:flutter/material.dart';
import '../model/categoria.dart';

class CategoriaFormDialog extends StatefulWidget {
  final Categoria? categoriaAtual;

  const CategoriaFormDialog({
    super.key,
    this.categoriaAtual,
  });

  @override
  State<CategoriaFormDialog> createState() => CategoriaFormDialogState();
}

class CategoriaFormDialogState extends State<CategoriaFormDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();

  @override
  void initState() {
    super.initState();

    if (widget.categoriaAtual != null) {
      _nomeController.text = widget.categoriaAtual!.nome;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    super.dispose();
  }

  bool formValido() {
    return _formKey.currentState?.validate() ?? false;
  }

  Categoria getCategoria() {
    return Categoria(
      id: widget.categoriaAtual?.id,
      nome: _nomeController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 380,
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFE3F2FD),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Row(
                children: [
                  CircleAvatar(
                    backgroundColor: Color(0xFF1565C0),
                    child: Icon(
                      Icons.category,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Informe o nome da categoria para organizar seus produtos.',
                      style: TextStyle(
                        color: Color(0xFF0D47A1),
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            TextFormField(
              controller: _nomeController,
              decoration: const InputDecoration(
                labelText: 'Nome da Categoria',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              validator: (valor) {
                if (valor == null || valor.trim().isEmpty) {
                  return 'Informe o nome';
                }
                return null;
              },
            ),
          ],
        ),
      ),
    );
  }
}