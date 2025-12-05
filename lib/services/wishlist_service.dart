import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/wishlist_model.dart';

class WishlistService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'wishlist';

  // Adicionar item à wishlist
  Future<String?> adicionarItem(WishlistItem item) async {
    try {
      DocumentReference docRef = await _firestore.collection(_collection).add(item.toMap());
      return docRef.id; // Retorna o ID do item criado
    } catch (e) {
      print('Erro ao adicionar item à wishlist: $e');
      return null;
    }
  }

  // Buscar todos os itens da wishlist de um usuário
  Future<List<WishlistItem>> buscarItensPorUsuario(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('dataAdicao', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => WishlistItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar wishlist: $e');
      return [];
    }
  }

  // Buscar apenas itens não adquiridos
  Future<List<WishlistItem>> buscarItensNaoAdquiridos(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('adquirido', isEqualTo: false)
          .orderBy('dataAdicao', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => WishlistItem.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar itens não adquiridos: $e');
      return [];
    }
  }

  // Buscar um item específico por ID
  Future<WishlistItem?> buscarItemPorId(String itemId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(_collection).doc(itemId).get();
      
      if (doc.exists) {
        return WishlistItem.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar item: $e');
      return null;
    }
  }

  // Atualizar item da wishlist
  Future<bool> atualizarItem(WishlistItem item) async {
    try {
      if (item.id == null) return false;
      
      await _firestore.collection(_collection).doc(item.id).update(item.toMap());
      return true;
    } catch (e) {
      print('Erro ao atualizar item: $e');
      return false;
    }
  }

  // Marcar item como adquirido
  Future<bool> marcarComoAdquirido(String itemId) async {
    try {
      await _firestore.collection(_collection).doc(itemId).update({
        'adquirido': true,
      });
      return true;
    } catch (e) {
      print('Erro ao marcar item como adquirido: $e');
      return false;
    }
  }

  // Deletar item da wishlist
  Future<bool> deletarItem(String itemId) async {
    try {
      await _firestore.collection(_collection).doc(itemId).delete();
      return true;
    } catch (e) {
      print('Erro ao deletar item: $e');
      return false;
    }
  }

  // Stream para monitorar wishlist em tempo real
  Stream<List<WishlistItem>> streamItensPorUsuario(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('dataAdicao', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => WishlistItem.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Stream para monitorar apenas itens não adquiridos
  Stream<List<WishlistItem>> streamItensNaoAdquiridos(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .where('adquirido', isEqualTo: false)
        .orderBy('dataAdicao', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => WishlistItem.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Contar total de itens na wishlist
  Future<int> contarItens(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      
      return snapshot.size;
    } catch (e) {
      print('Erro ao contar itens: $e');
      return 0;
    }
  }

  // Contar apenas itens não adquiridos
  Future<int> contarItensNaoAdquiridos(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('adquirido', isEqualTo: false)
          .get();
      
      return snapshot.size;
    } catch (e) {
      print('Erro ao contar itens não adquiridos: $e');
      return 0;
    }
  }
}