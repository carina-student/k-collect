import 'dart:typed_data'; 
import 'package:firebase_storage/firebase_storage.dart';

class ImageUploadService {
  final FirebaseStorage _storage = FirebaseStorage.instance;

  /// Faz upload de uma imagem para o Firebase Storage
  /// Retorna a URL da imagem ou null em caso de erro
  Future<String?> uploadImage({
    required String userId,
    required String itemId,
    required Uint8List imageFile, 
    required String fileName,
  }) async {
    try {
      // Caminho no Storage: users/{userId}/items/{itemId}/{fileName}
      final String path = 'users/$userId/items/$itemId/$fileName';
      final Reference ref = _storage.ref().child(path);

    
      final UploadTask uploadTask = ref.putData(imageFile);

      // Aguardar upload
      final TaskSnapshot snapshot = await uploadTask;

      // Obter URL de download
      final String downloadUrl = await snapshot.ref.getDownloadURL();

      print('✅ Imagem enviada com sucesso: $downloadUrl');
      return downloadUrl;
    } catch (e) {
      print('❌ Erro ao fazer upload da imagem: $e');
      return null;
    }
  }

  /// Faz upload de múltiplas imagens
  /// Retorna lista de URLs das imagens
  Future<List<String>> uploadMultipleImages({
    required String userId,
    required String itemId,
    required List<Uint8List> imageFiles, // ✅ Lista de Uint8List
  }) async {
    List<String> uploadedUrls = [];

    for (int i = 0; i < imageFiles.length; i++) {
      final fileName = 'foto_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';

      final url = await uploadImage(
        userId: userId,
        itemId: itemId,
        imageFile: imageFiles[i],
        fileName: fileName,
      );

      if (url != null) {
        uploadedUrls.add(url);
      }
    }

    print('✅ ${uploadedUrls.length} imagens enviadas com sucesso!');
    return uploadedUrls;
  }

  /// Deleta uma imagem do Firebase Storage pela URL
  Future<bool> deleteImage(String imageUrl) async {
    try {
      // Extrair o caminho do Storage da URL
      final Reference ref = _storage.refFromURL(imageUrl);
      await ref.delete();
      print('✅ Imagem deletada com sucesso');
      return true;
    } catch (e) {
      print('❌ Erro ao deletar imagem: $e');
      return false;
    }
  }

  /// Deleta múltiplas imagens
  Future<void> deleteMultipleImages(List<String> imageUrls) async {
    for (String url in imageUrls) {
      await deleteImage(url);
    }
  }

  /// Deleta todas as imagens de um item
  Future<void> deleteItemImages({
    required String userId,
    required String itemId,
  }) async {
    try {
      final String path = 'users/$userId/items/$itemId';
      final Reference ref = _storage.ref().child(path);

      // Listar todos os arquivos
      final ListResult result = await ref.listAll();

      // Deletar cada arquivo
      for (Reference fileRef in result.items) {
        await fileRef.delete();
      }

      print('✅ Todas as imagens do item deletadas');
    } catch (e) {
      print('❌ Erro ao deletar imagens do item: $e');
    }
  }
}