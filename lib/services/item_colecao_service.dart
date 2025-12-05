import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/item_colecao_model.dart';

class ItemColecaoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'itens_colecao';

  // Criar novo item
  Future<String?> criarItem(ItemColecao item) async {
    try {
      DocumentReference docRef = await _firestore.collection(_collection).add(item.toMap());
      return docRef.id; // Retorna o ID do item criado
    } catch (e) {
      print('Erro ao criar item: $e');
      return null;
    }
  }

  // Buscar todos os itens de uma coleção
  Future<List<ItemColecao>> buscarItensPorColecao(String colecaoId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('colecaoId', isEqualTo: colecaoId)
          .orderBy('dataAdicao', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ItemColecao.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar itens: $e');
      return [];
    }
  }

  // Buscar todos os itens de um usuário (de todas as coleções)
  Future<List<ItemColecao>> buscarItensPorUsuario(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('dataAdicao', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ItemColecao.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar itens: $e');
      return [];
    }
  }

  // Buscar um item específico por ID
  Future<ItemColecao?> buscarItemPorId(String itemId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(_collection).doc(itemId).get();
      
      if (doc.exists) {
        return ItemColecao.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar item: $e');
      return null;
    }
  }

  // Buscar itens por tag
  Future<List<ItemColecao>> buscarItensPorTag(String userId, String tag) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('tags', arrayContains: tag)
          .orderBy('dataAdicao', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ItemColecao.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar itens por tag: $e');
      return [];
    }
  }

  // Buscar itens por artista
  Future<List<ItemColecao>> buscarItensPorArtista(String userId, String artista) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('artista', isEqualTo: artista)
          .orderBy('dataAdicao', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => ItemColecao.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar itens por artista: $e');
      return [];
    }
  }

  // Atualizar um item
  Future<bool> atualizarItem(ItemColecao item) async {
    try {
      if (item.id == null) return false;
      
      await _firestore.collection(_collection).doc(item.id).update(item.toMap());
      return true;
    } catch (e) {
      print('Erro ao atualizar item: $e');
      return false;
    }
  }

  // Deletar um item
  Future<bool> deletarItem(String itemId) async {
    try {
      await _firestore.collection(_collection).doc(itemId).delete();
      return true;
    } catch (e) {
      print('Erro ao deletar item: $e');
      return false;
    }
  }

  // Stream para monitorar itens de uma coleção em tempo real
  Stream<List<ItemColecao>> streamItensPorColecao(String colecaoId) {
    return _firestore
        .collection(_collection)
        .where('colecaoId', isEqualTo: colecaoId)
        .orderBy('dataAdicao', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ItemColecao.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Contar quantos itens tem uma coleção
  Future<int> contarItensPorColecao(String colecaoId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('colecaoId', isEqualTo: colecaoId)
          .get();
      
      return snapshot.size;
    } catch (e) {
      print('Erro ao contar itens: $e');
      return 0;
    }
  }

  // Contar total de itens do usuário
  Future<int> contarItensPorUsuario(String userId) async {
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
}