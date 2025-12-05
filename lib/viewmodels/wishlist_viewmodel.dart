import 'package:flutter/material.dart';
import '../models/wishlist_model.dart';
import '../services/wishlist_service.dart';

class WishlistViewModel extends ChangeNotifier {
  final WishlistService _wishlistService = WishlistService();
  
  bool _isLoading = false;
  String? _errorMessage;
  List<WishlistItem> _itens = [];
  WishlistItem? _itemSelecionado;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<WishlistItem> get itens => _itens;
  WishlistItem? get itemSelecionado => _itemSelecionado;

  // Adicionar item à wishlist
  Future<bool> adicionarItem({
    required String userId,
    required String nome,
    String? descricao,
    String? categoria,
    String? artista,
    String? observacoes,
    List<String>? tags,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final item = WishlistItem(
        userId: userId,
        nome: nome,
        descricao: descricao,
        categoria: categoria,
        artista: artista,
        observacoes: observacoes,
        tags: tags ?? [],
        dataAdicao: DateTime.now(),
        adquirido: false,
      );

      final itemId = await _wishlistService.adicionarItem(item);
      
      _isLoading = false;
      
      if (itemId != null) {
        // Recarregar lista de itens
        await carregarItens(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao adicionar item à wishlist';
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

  // Carregar todos os itens da wishlist
  Future<void> carregarItens(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itens = await _wishlistService.buscarItensPorUsuario(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar wishlist: $e';
      notifyListeners();
    }
  }

  // Carregar apenas itens não adquiridos
  Future<void> carregarItensNaoAdquiridos(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _itens = await _wishlistService.buscarItensNaoAdquiridos(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar wishlist: $e';
      notifyListeners();
    }
  }

  // Selecionar um item
  Future<void> selecionarItem(String itemId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _itemSelecionado = await _wishlistService.buscarItemPorId(itemId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar item: $e';
      notifyListeners();
    }
  }

  // Atualizar item da wishlist
  Future<bool> atualizarItem({
    required String itemId,
    required String userId,
    required String nome,
    String? descricao,
    String? categoria,
    String? artista,
    String? observacoes,
    List<String>? tags,
    required DateTime dataAdicao,
    bool? adquirido,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final item = WishlistItem(
        id: itemId,
        userId: userId,
        nome: nome,
        descricao: descricao,
        categoria: categoria,
        artista: artista,
        observacoes: observacoes,
        tags: tags ?? [],
        dataAdicao: dataAdicao,
        adquirido: adquirido ?? false,
      );

      final sucesso = await _wishlistService.atualizarItem(item);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de itens
        await carregarItens(userId);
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

  // Marcar item como adquirido
  Future<bool> marcarComoAdquirido(String itemId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sucesso = await _wishlistService.marcarComoAdquirido(itemId);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de itens
        await carregarItens(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao marcar item como adquirido';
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

  // Deletar item da wishlist
  Future<bool> deletarItem(String itemId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sucesso = await _wishlistService.deletarItem(itemId);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de itens
        await carregarItens(userId);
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

  // Contar total de itens
  Future<int> contarItens(String userId) async {
    try {
      return await _wishlistService.contarItens(userId);
    } catch (e) {
      return 0;
    }
  }

  // Contar itens não adquiridos
  Future<int> contarItensNaoAdquiridos(String userId) async {
    try {
      return await _wishlistService.contarItensNaoAdquiridos(userId);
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