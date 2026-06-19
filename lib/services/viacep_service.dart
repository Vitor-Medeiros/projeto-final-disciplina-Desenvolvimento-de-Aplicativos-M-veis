import 'dart:convert';
import 'package:http/http.dart' as http;
import '../model/endereco.dart';

class ViaCepService {
  Future<Endereco> buscarEndereco(String cep) async {
    final cepLimpo = cep.replaceAll(RegExp(r'[^0-9]'), '');

    if (cepLimpo.length != 8) {
      throw Exception('CEP inválido. Informe 8 números.');
    }

    final url = Uri.parse('https://viacep.com.br/ws/$cepLimpo/json/');
    final response = await http.get(url);

    if (response.statusCode != 200) {
      throw Exception('Erro ao consultar CEP.');
    }

    final dados = jsonDecode(response.body);

    if (dados['erro'] == true) {
      throw Exception('CEP não encontrado.');
    }

    return Endereco.fromJson(dados);
  }
}