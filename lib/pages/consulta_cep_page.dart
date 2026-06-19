import 'package:flutter/material.dart';
import '../model/endereco.dart';
import '../services/viacep_service.dart';

class ConsultaCepPage extends StatefulWidget {
  const ConsultaCepPage({super.key});

  @override
  State<ConsultaCepPage> createState() => _ConsultaCepPageState();
}

class _ConsultaCepPageState extends State<ConsultaCepPage> {
  final _cepController = TextEditingController();
  final ViaCepService _viaCepService = ViaCepService();

  Endereco? _endereco;
  bool _carregando = false;
  String? _erro;

  @override
  void dispose() {
    _cepController.dispose();
    super.dispose();
  }

  Future<void> _buscarCep() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _carregando = true;
      _erro = null;
      _endereco = null;
    });

    try {
      final endereco = await _viaCepService.buscarEndereco(
        _cepController.text,
      );

      setState(() {
        _endereco = endereco;
      });
    } catch (e) {
      setState(() {
        _erro = e.toString().replaceAll('Exception: ', '');
      });
    } finally {
      setState(() {
        _carregando = false;
      });
    }
  }

  Widget _resultado() {
    if (_carregando) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.only(top: 30),
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_erro != null) {
      return Card(
        color: Colors.red.shade50,
        child: Padding(
          padding: const EdgeInsets.all(18),
          child: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.red),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  _erro!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_endereco == null) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: const [
              Icon(
                Icons.location_searching,
                size: 46,
                color: Color(0xFF1565C0),
              ),
              SizedBox(height: 12),
              Text(
                'Digite um CEP para consultar o endereço.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFFE3F2FD),
                  child: const Icon(
                    Icons.location_on,
                    color: Color(0xFF1565C0),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Endereço encontrado',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF101828),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            const Divider(),
            const SizedBox(height: 10),
            _linhaEndereco(
              icone: Icons.local_post_office,
              titulo: 'CEP',
              valor: _endereco!.cep,
            ),
            _linhaEndereco(
              icone: Icons.home,
              titulo: 'Rua',
              valor: _endereco!.logradouro.isEmpty
                  ? 'Não informado'
                  : _endereco!.logradouro,
            ),
            _linhaEndereco(
              icone: Icons.place,
              titulo: 'Bairro',
              valor: _endereco!.bairro.isEmpty
                  ? 'Não informado'
                  : _endereco!.bairro,
            ),
            _linhaEndereco(
              icone: Icons.location_city,
              titulo: 'Cidade',
              valor: _endereco!.cidade,
            ),
            _linhaEndereco(
              icone: Icons.map,
              titulo: 'UF',
              valor: _endereco!.uf,
            ),
          ],
        ),
      ),
    );
  }

  Widget _linhaEndereco({
    required IconData icone,
    required String titulo,
    required String valor,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icone,
            size: 22,
            color: const Color(0xFF1565C0),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 70,
            child: Text(
              titulo,
              style: const TextStyle(
                fontSize: 15,
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Expanded(
            child: Text(
              valor,
              style: const TextStyle(
                fontSize: 16,
                color: Color(0xFF101828),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cabecalho() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFFE3F2FD),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Row(
        children: const [
          CircleAvatar(
            backgroundColor: Color(0xFF1565C0),
            child: Icon(
              Icons.public,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 14),
          Expanded(
            child: Text(
              'Consulte endereços usando a API ViaCEP.',
              style: TextStyle(
                fontSize: 16,
                color: Color(0xFF0D47A1),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Consulta de CEP'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _cabecalho(),
            const SizedBox(height: 16),
            TextField(
              controller: _cepController,
              keyboardType: TextInputType.number,
              maxLength: 8,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              decoration: const InputDecoration(
                labelText: 'CEP',
                hintText: 'Ex: 01001000',
                prefixIcon: Icon(Icons.search),
              ),
              onSubmitted: (_) => _buscarCep(),
            ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: FilledButton.icon(
                onPressed: _carregando ? null : _buscarCep,
                icon: const Icon(Icons.search),
                label: const Text('Buscar CEP'),
              ),
            ),
            const SizedBox(height: 18),
            _resultado(),
          ],
        ),
      ),
    );
  }
}