import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/tag_model.dart';

class TagService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'tags';

  // Criar nova tag
  Future<String?> criarTag(Tag tag) async {
    try {
      DocumentReference docRef = await _firestore.collection(_collection).add(tag.toMap());
      return docRef.id; // Retorna o ID da tag criada
    } catch (e) {
      print('Erro ao criar tag: $e');
      return null;
    }
  }

  // Buscar todas as tags de um usuário
  Future<List<Tag>> buscarTagsPorUsuario(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('nomeTag')
          .get();

      return snapshot.docs
          .map((doc) => Tag.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar tags: $e');
      return [];
    }
  }

  // Buscar uma tag específica por ID
  Future<Tag?> buscarTagPorId(String tagId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(_collection).doc(tagId).get();
      
      if (doc.exists) {
        return Tag.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar tag: $e');
      return null;
    }
  }

  // Verificar se uma tag com o mesmo nome já existe para o usuário
  Future<bool> tagExiste(String userId, String nomeTag) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .where('nomeTag', isEqualTo: nomeTag)
          .get();

      return snapshot.docs.isNotEmpty;
    } catch (e) {
      print('Erro ao verificar tag: $e');
      return false;
    }
  }

  // Atualizar uma tag
  Future<bool> atualizarTag(Tag tag) async {
    try {
      if (tag.id == null) return false;
      
      await _firestore.collection(_collection).doc(tag.id).update(tag.toMap());
      return true;
    } catch (e) {
      print('Erro ao atualizar tag: $e');
      return false;
    }
  }

  // Deletar uma tag
  Future<bool> deletarTag(String tagId) async {
    try {
      await _firestore.collection(_collection).doc(tagId).delete();
      return true;
    } catch (e) {
      print('Erro ao deletar tag: $e');
      return false;
    }
  }

  // Stream para monitorar tags de um usuário em tempo real
  Stream<List<Tag>> streamTagsPorUsuario(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('nomeTag')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Tag.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Contar quantas tags um usuário tem
  Future<int> contarTags(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      
      return snapshot.size;
    } catch (e) {
      print('Erro ao contar tags: $e');
      return 0;
    }
  }
}