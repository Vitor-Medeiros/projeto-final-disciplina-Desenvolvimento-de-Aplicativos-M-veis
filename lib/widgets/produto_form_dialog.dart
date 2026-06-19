import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../model/categoria.dart';
import '../model/produto.dart';
import '../utils/moeda_input_formatter.dart';

class ProdutoFormDialog extends StatefulWidget {
  final Produto? produtoAtual;
  final List<Categoria> categorias;

  const ProdutoFormDialog({
    super.key,
    this.produtoAtual,
    required this.categorias,
  });

  @override
  State<ProdutoFormDialog> createState() => ProdutoFormDialogState();
}

class ProdutoFormDialogState extends State<ProdutoFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _quantidadeController = TextEditingController();
  final _observacaoController = TextEditingController();
  final _compraController = TextEditingController();
  final _vendaController = TextEditingController();

  final ImagePicker _picker = ImagePicker();

  int? _categoriaSelecionadaId;
  String? _imagemSelecionada;

  @override
  void initState() {
    super.initState();

    if (widget.produtoAtual != null) {
      final produto = widget.produtoAtual!;

      _nomeController.text = produto.nome;
      _quantidadeController.text = produto.quantidade.toString();
      _observacaoController.text = produto.observacao ?? '';
      _imagemSelecionada = produto.imagem;

      if (produto.compra != null) {
        _compraController.text =
            produto.compra!.toStringAsFixed(2).replaceAll('.', ',');
      }

      if (produto.venda != null) {
        _vendaController.text =
            produto.venda!.toStringAsFixed(2).replaceAll('.', ',');
      }

      _categoriaSelecionadaId = produto.categoriaId;
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _quantidadeController.dispose();
    _observacaoController.dispose();
    _compraController.dispose();
    _vendaController.dispose();
    super.dispose();
  }

  bool formValido() {
    return _formKey.currentState?.validate() ?? false;
  }

  double? _converterMoeda(String texto) {
    if (texto.trim().isEmpty) return null;

    final valorTratado = texto.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(valorTratado);
  }

  Future<void> _selecionarImagem(ImageSource source) async {
    final imagem = await _picker.pickImage(
      source: source,
      imageQuality: 80,
    );

    if (imagem != null) {
      setState(() {
        _imagemSelecionada = imagem.path;
      });
    }
  }

  void _abrirOpcoesImagem() {
    showModalBottomSheet(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Wrap(
              children: [
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 6, 20, 10),
                  child: Text(
                    'Imagem do produto',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.photo_library),
                  ),
                  title: const Text('Escolher da galeria'),
                  onTap: () {
                    Navigator.pop(context);
                    _selecionarImagem(ImageSource.gallery);
                  },
                ),
                ListTile(
                  leading: const CircleAvatar(
                    child: Icon(Icons.camera_alt),
                  ),
                  title: const Text('Tirar foto'),
                  onTap: () {
                    Navigator.pop(context);
                    _selecionarImagem(ImageSource.camera);
                  },
                ),
                if (_imagemSelecionada != null)
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.red.shade50,
                      child: const Icon(Icons.delete, color: Colors.red),
                    ),
                    title: const Text('Remover imagem'),
                    onTap: () {
                      Navigator.pop(context);
                      setState(() {
                        _imagemSelecionada = null;
                      });
                    },
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Produto getProduto() {
    return Produto(
      id: widget.produtoAtual?.id,
      nome: _nomeController.text.trim(),
      categoriaId: _categoriaSelecionadaId ?? 0,
      quantidade: int.tryParse(_quantidadeController.text) ?? 0,
      observacao: _observacaoController.text.trim().isEmpty
          ? null
          : _observacaoController.text.trim(),
      compra: _converterMoeda(_compraController.text),
      venda: _converterMoeda(_vendaController.text),
      imagem: _imagemSelecionada,
    );
  }

  Widget _previewImagem() {
    return Container(
      width: double.infinity,
      height: 145,
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFD0D7DE)),
      ),
      child: _imagemSelecionada == null
          ? Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: const [
          Icon(
            Icons.add_photo_alternate_outlined,
            size: 42,
            color: Color(0xFF1565C0),
          ),
          SizedBox(height: 8),
          Text(
            'Nenhuma imagem selecionada',
            style: TextStyle(
              color: Color(0xFF1565C0),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      )
          : ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Image.file(
          File(_imagemSelecionada!),
          fit: BoxFit.cover,
        ),
      ),
    );
  }

  Widget _campoSecao(String titulo) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        titulo,
        style: const TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.bold,
          color: Color(0xFF344054),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 430,
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _previewImagem(),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: _abrirOpcoesImagem,
                  icon: const Icon(Icons.image),
                  label: const Text('Adicionar imagem'),
                ),
              ),

              const SizedBox(height: 16),
              _campoSecao('Dados do produto'),
              const SizedBox(height: 8),

              TextFormField(
                controller: _nomeController,
                decoration: const InputDecoration(
                  labelText: 'Nome',
                  prefixIcon: Icon(Icons.inventory_2_outlined),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Informe o nome';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              DropdownButtonFormField<int>(
                value: _categoriaSelecionadaId,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category_outlined),
                ),
                items: widget.categorias.map((categoria) {
                  return DropdownMenuItem<int>(
                    value: categoria.id,
                    child: Text(categoria.nome),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _categoriaSelecionadaId = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Selecione uma categoria';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: _quantidadeController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                ],
                decoration: const InputDecoration(
                  labelText: 'Quantidade (opcional)',
                  prefixIcon: Icon(Icons.numbers),
                ),
              ),

              const SizedBox(height: 16),
              _campoSecao('Valores'),
              const SizedBox(height: 8),

              TextFormField(
                controller: _compraController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  MoedaInputFormatter(),
                ],
                decoration: const InputDecoration(
                  labelText: 'Preço de compra',
                  prefixIcon: Icon(Icons.shopping_cart_outlined),
                ),
              ),

              const SizedBox(height: 10),

              TextFormField(
                controller: _vendaController,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  MoedaInputFormatter(),
                ],
                decoration: const InputDecoration(
                  labelText: 'Preço de venda',
                  prefixIcon: Icon(Icons.sell_outlined),
                ),
              ),

              const SizedBox(height: 16),
              _campoSecao('Observação'),
              const SizedBox(height: 8),

              TextFormField(
                controller: _observacaoController,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Observação',
                  prefixIcon: Icon(Icons.notes_outlined),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}