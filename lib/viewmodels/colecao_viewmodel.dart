import 'package:flutter/material.dart';
import '../models/colecao_model.dart';
import '../services/colecao_service.dart';

class ColecaoViewModel extends ChangeNotifier {
  final ColecaoService _colecaoService = ColecaoService();
  
  bool _isLoading = false;
  String? _errorMessage;
  List<Colecao> _colecoes = [];
  Colecao? _colecaoSelecionada;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Colecao> get colecoes => _colecoes;
  Colecao? get colecaoSelecionada => _colecaoSelecionada;

  // Criar nova coleção
  Future<bool> criarColecao({
    required String userId,
    required String nomeColecao,
    String? descricaoColecao,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final colecao = Colecao(
        userId: userId,
        nomeColecao: nomeColecao,
        descricaoColecao: descricaoColecao,
        dataCriacao: DateTime.now(),
      );

      final colecaoId = await _colecaoService.criarColecao(colecao);
      
      _isLoading = false;
      
      if (colecaoId != null) {
        // Recarregar lista de coleções
        await carregarColecoes(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao criar coleção';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro inesperado: $e';
      notifyListeners();
      return false;
    }
  }

  // Carregar todas as coleções do usuário
  Future<void> carregarColecoes(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _colecoes = await _colecaoService.buscarColecoesPorUsuario(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar coleções: $e';
      notifyListeners();
    }
  }

  // Selecionar uma coleção
  Future<void> selecionarColecao(String colecaoId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _colecaoSelecionada = await _colecaoService.buscarColecaoPorId(colecaoId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar coleção: $e';
      notifyListeners();
    }
  }

  // Atualizar coleção existente
  Future<bool> atualizarColecao({
    required String colecaoId,
    required String userId,
    required String nomeColecao,
    String? descricaoColecao,
    required DateTime dataCriacao,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final colecao = Colecao(
        id: colecaoId,
        userId: userId,
        nomeColecao: nomeColecao,
        descricaoColecao: descricaoColecao,
        dataCriacao: dataCriacao,
      );

      final sucesso = await _colecaoService.atualizarColecao(colecao);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de coleções
        await carregarColecoes(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao atualizar coleção';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro inesperado: $e';
      notifyListeners();
      return false;
    }
  }

  // Deletar coleção
  Future<bool> deletarColecao(String colecaoId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sucesso = await _colecaoService.deletarColecao(colecaoId);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de coleções
        await carregarColecoes(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao deletar coleção';
        notifyListeners();
        return false;
      }
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro inesperado: $e';
      notifyListeners();
      return false;
    }
  }

  // Contar total de coleções
  Future<int> contarColecoes(String userId) async {
    try {
      return await _colecaoService.contarColecoes(userId);
    } catch (e) {
      return 0;
    }
  }

  // Limpar mensagem de erro
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Limpar coleção selecionada
  void limparSelecao() {
    _colecaoSelecionada = null;
    notifyListeners();
  }
}