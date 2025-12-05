import 'package:flutter/material.dart';
import '../models/item_colecao_model.dart';
import '../services/item_colecao_service.dart';

class ItemColecaoViewModel extends ChangeNotifier {
  final ItemColecaoService _itemService = ItemColecaoService();
  
  bool _isLoading = false;
  String? _errorMessage;
  List<ItemColecao> _itens = [];
  ItemColecao? _itemSelecionado;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<ItemColecao> get itens => _itens;
  ItemColecao? get itemSelecionado => _itemSelecionado;

  // Criar novo item
  Future<bool> criarItem({
    required String userId,
    required String colecaoId,
    required String nome,
    String? descricao,
    String? categoria,
    String? artista,
    List<String>? fotos,
    List<String>? tags,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final item = ItemColecao(
        userId: userId,
        colecaoId: colecaoId,
        nome: nome,
        descricao: descricao,
        categoria: categoria,
        artista: artista,
        fotos: fotos ?? [],
        tags: tags ?? [],
        dataAdicao: DateTime.now(),
        adquirido: true,
      );

      final itemId = await _itemService.criarItem(item);
      
      _isLoading = false;
      
      if (itemId != null) {
        // Recarregar lista de itens da coleção
        await carregarItensPorColecao(colecaoId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao criar item';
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

  // Carregar itens de uma coleção específica
  Future<void> carregarItensPorColecao(String colecaoId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itens = await _itemService.buscarItensPorColecao(colecaoId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar itens: $e';
      notifyListeners();
    }
  }

  // Carregar todos os itens do usuário
  Future<void> carregarItensPorUsuario(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itens = await _itemService.buscarItensPorUsuario(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar itens: $e';
      notifyListeners();
    }
  }

  // Buscar itens por tag
  Future<void> buscarItensPorTag(String userId, String tag) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itens = await _itemService.buscarItensPorTag(userId, tag);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao buscar itens: $e';
      notifyListeners();
    }
  }

  // Buscar itens por artista
  Future<void> buscarItensPorArtista(String userId, String artista) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itens = await _itemService.buscarItensPorArtista(userId, artista);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao buscar itens: $e';
      notifyListeners();
    }
  }

  // Selecionar um item
  Future<void> selecionarItem(String itemId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _itemSelecionado = await _itemService.buscarItemPorId(itemId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar item: $e';
      notifyListeners();
    }
  }

  // Atualizar item existente
  Future<bool> atualizarItem({
    required String itemId,
    required String userId,
    required String colecaoId,
    required String nome,
    String? descricao,
    String? categoria,
    String? artista,
    List<String>? fotos,
    List<String>? tags,
    required DateTime dataAdicao,
    bool? adquirido,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final item = ItemColecao(
        id: itemId,
        userId: userId,
        colecaoId: colecaoId,
        nome: nome,
        descricao: descricao,
        categoria: categoria,
        artista: artista,
        fotos: fotos ?? [],
        tags: tags ?? [],
        dataAdicao: dataAdicao,
        adquirido: adquirido ?? true,
      );

      final sucesso = await _itemService.atualizarItem(item);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de itens
        await carregarItensPorColecao(colecaoId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao atualizar item';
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

  // Deletar item
  Future<bool> deletarItem(String itemId, String colecaoId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sucesso = await _itemService.deletarItem(itemId);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de itens
        await carregarItensPorColecao(colecaoId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao deletar item';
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

  // Contar itens de uma coleção
  Future<int> contarItensPorColecao(String colecaoId) async {
    try {
      return await _itemService.contarItensPorColecao(colecaoId);
    } catch (e) {
      return 0;
    }
  }

  // Contar total de itens do usuário
  Future<int> contarItensPorUsuario(String userId) async {
    try {
      return await _itemService.contarItensPorUsuario(userId);
    } catch (e) {
      return 0;
    }
  }

  // Limpar mensagem de erro
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Limpar item selecionado
  void limparSelecao() {
    _itemSelecionado = null;
    notifyListeners();
  }

  // Limpar lista de itens
  void limparItens() {
    _itens = [];
    notifyListeners();
  }
}