import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:io';
import '../services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthService _authService = AuthService();
  
  bool _isLoading = false;
  String? _errorMessage;
  User? _currentUser;

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  User? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;

  AuthViewModel() {
    // Monitorar mudanças de autenticação
    _authService.authStateChanges.listen((User? user) {
      _currentUser = user;
      notifyListeners();
    });
    
    // Inicializar com o usuário atual (se houver)
    _currentUser = _authService.currentUser;
  }

  // Fazer login
  Future<bool> signIn(String email, String senha) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final error = await _authService.signIn(email: email, senha: senha);
    
    _isLoading = false;
    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    
    notifyListeners();
    return true;
  }

  // Fazer cadastro
  Future<bool> signUp(String email, String senha, String nome) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final error = await _authService.signUp(
      email: email,
      senha: senha,
      nome: nome,
    );
    
    _isLoading = false;
    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    
    notifyListeners();
    return true;
  }

  // Fazer logout
  Future<void> signOut() async {
    _isLoading = true;
    notifyListeners();

    try {
      await _authService.signOut();
      // O listener do authStateChanges vai atualizar o _currentUser automaticamente
    } catch (e) {
      print('Erro ao fazer logout: $e');
    }

    _isLoading = false;
    notifyListeners();
  }

  // Resetar senha
  Future<bool> resetPassword(String email) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    final error = await _authService.resetPassword(email);
    
    _isLoading = false;
    if (error != null) {
      _errorMessage = error;
      notifyListeners();
      return false;
    }
    
    notifyListeners();
    return true;
  }

  // Atualizar foto do perfil
  Future<bool> updateProfilePhoto(File imageFile) async {
    try {
      if (_currentUser == null) return false;

      _isLoading = true;
      notifyListeners();

      // 1. Upload da imagem para Firebase Storage
      final storageRef = FirebaseStorage.instance
          .ref()
          .child('profile_photos')
          .child('${_currentUser!.uid}.jpg');

      await storageRef.putFile(imageFile);

      // 2. Pegar URL da imagem
      final photoURL = await storageRef.getDownloadURL();

      // 3. Atualizar perfil do usuário
      await _currentUser!.updatePhotoURL(photoURL);
      await _currentUser!.reload();
      _currentUser = FirebaseAuth.instance.currentUser;

      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      print('Erro ao atualizar foto: $e');
      _errorMessage = 'Erro ao salvar foto';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // Limpar mensagem de erro
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}