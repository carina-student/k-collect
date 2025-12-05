import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/colecao_model.dart';

class ColecaoService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collection = 'colecoes';

  // Criar nova coleção
  Future<String?> criarColecao(Colecao colecao) async {
    try {
      DocumentReference docRef = await _firestore.collection(_collection).add(colecao.toMap());
      return docRef.id; // Retorna o ID da coleção criada
    } catch (e) {
      print('Erro ao criar coleção: $e');
      return null;
    }
  }

  // Buscar todas as coleções de um usuário
  Future<List<Colecao>> buscarColecoesPorUsuario(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .orderBy('dataCriacao', descending: true)
          .get();

      return snapshot.docs
          .map((doc) => Colecao.fromMap(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    } catch (e) {
      print('Erro ao buscar coleções: $e');
      return [];
    }
  }

  // Buscar uma coleção específica por ID
  Future<Colecao?> buscarColecaoPorId(String colecaoId) async {
    try {
      DocumentSnapshot doc = await _firestore.collection(_collection).doc(colecaoId).get();
      
      if (doc.exists) {
        return Colecao.fromMap(doc.data() as Map<String, dynamic>, doc.id);
      }
      return null;
    } catch (e) {
      print('Erro ao buscar coleção: $e');
      return null;
    }
  }

  // Atualizar uma coleção
  Future<bool> atualizarColecao(Colecao colecao) async {
    try {
      if (colecao.id == null) return false;
      
      await _firestore.collection(_collection).doc(colecao.id).update(colecao.toMap());
      return true;
    } catch (e) {
      print('Erro ao atualizar coleção: $e');
      return false;
    }
  }

  // Deletar uma coleção
  Future<bool> deletarColecao(String colecaoId) async {
    try {
      await _firestore.collection(_collection).doc(colecaoId).delete();
      return true;
    } catch (e) {
      print('Erro ao deletar coleção: $e');
      return false;
    }
  }

  // Stream para monitorar coleções de um usuário em tempo real
  Stream<List<Colecao>> streamColecoesPorUsuario(String userId) {
    return _firestore
        .collection(_collection)
        .where('userId', isEqualTo: userId)
        .orderBy('dataCriacao', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => Colecao.fromMap(doc.data(), doc.id))
          .toList();
    });
  }

  // Contar quantas coleções um usuário tem
  Future<int> contarColecoes(String userId) async {
    try {
      QuerySnapshot snapshot = await _firestore
          .collection(_collection)
          .where('userId', isEqualTo: userId)
          .get();
      
      return snapshot.size;
    } catch (e) {
      print('Erro ao contar coleções: $e');
      return 0;
    }
  }
}