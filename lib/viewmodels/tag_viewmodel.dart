import 'package:flutter/material.dart';
import '../models/tag_model.dart';
import '../services/tag_service.dart';

class TagViewModel extends ChangeNotifier {
  final TagService _tagService = TagService();
  
  bool _isLoading = false;
  String? _errorMessage;
  List<Tag> _tags = [];
  Tag? _tagSelecionada;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<Tag> get tags => _tags;
  Tag? get tagSelecionada => _tagSelecionada;

  // Criar nova tag
  Future<bool> criarTag({
    required String userId,
    required String nomeTag,
    String? cor,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // Verificar se a tag já existe
      final existe = await _tagService.tagExiste(userId, nomeTag);
      
      if (existe) {
        _isLoading = false;
        _errorMessage = 'Esta tag já existe';
        notifyListeners();
        return false;
      }

      final tag = Tag(
        userId: userId,
        nomeTag: nomeTag,
        cor: cor,
      );

      final tagId = await _tagService.criarTag(tag);
      
      _isLoading = false;
      
      if (tagId != null) {
        // Recarregar lista de tags
        await carregarTags(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao criar tag';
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

  // Carregar todas as tags do usuário
  Future<void> carregarTags(String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _tags = await _tagService.buscarTagsPorUsuario(userId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar tags: $e';
      notifyListeners();
    }
  }

  // Selecionar uma tag
  Future<void> selecionarTag(String tagId) async {
    _isLoading = true;
    notifyListeners();

    try {
      _tagSelecionada = await _tagService.buscarTagPorId(tagId);
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _isLoading = false;
      _errorMessage = 'Erro ao carregar tag: $e';
      notifyListeners();
    }
  }

  // Atualizar tag existente
  Future<bool> atualizarTag({
    required String tagId,
    required String userId,
    required String nomeTag,
    String? cor,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final tag = Tag(
        id: tagId,
        userId: userId,
        nomeTag: nomeTag,
        cor: cor,
      );

      final sucesso = await _tagService.atualizarTag(tag);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de tags
        await carregarTags(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao atualizar tag';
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

  // Deletar tag
  Future<bool> deletarTag(String tagId, String userId) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final sucesso = await _tagService.deletarTag(tagId);
      
      _isLoading = false;
      
      if (sucesso) {
        // Recarregar lista de tags
        await carregarTags(userId);
        notifyListeners();
        return true;
      } else {
        _errorMessage = 'Erro ao deletar tag';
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

  // Verificar se tag existe
  Future<bool> tagExiste(String userId, String nomeTag) async {
    try {
      return await _tagService.tagExiste(userId, nomeTag);
    } catch (e) {
      return false;
    }
  }

  // Contar total de tags
  Future<int> contarTags(String userId) async {
    try {
      return await _tagService.contarTags(userId);
    } catch (e) {
      return 0;
    }
  }

  // Buscar tag pelo nome (útil para filtros)
  Tag? buscarTagPorNome(String nomeTag) {
    try {
      return _tags.firstWhere(
        (tag) => tag.nomeTag.toLowerCase() == nomeTag.toLowerCase(),
      );
    } catch (e) {
      return null;
    }
  }

  // Limpar mensagem de erro
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }

  // Limpar tag selecionada
  void limparSelecao() {
    _tagSelecionada = null;
    notifyListeners();
  }

  // Limpar lista de tags
  void limparTags() {
    _tags = [];
    notifyListeners();
  }
}