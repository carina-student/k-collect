class WishlistItem {
  final String? id;
  final String userId;
  final String nome;
  final String? descricao;
  final String? categoria;
  final String? artista;
  final String? observacoes; // Observações sobre onde comprar, preço estimado, etc
  final List<String> tags;
  final DateTime dataAdicao;
  final bool adquirido; // Se já foi comprado/adquirido

  WishlistItem({
    this.id,
    required this.userId,
    required this.nome,
    this.descricao,
    this.categoria,
    this.artista,
    this.observacoes,
    this.tags = const [],
    required this.dataAdicao,
    this.adquirido = false,
  });

  // Converter de Map (Firestore) para WishlistItem
  factory WishlistItem.fromMap(Map<String, dynamic> map, String id) {
    return WishlistItem(
      id: id,
      userId: map['userId'] ?? '',
      nome: map['nome'] ?? '',
      descricao: map['descricao'],
      categoria: map['categoria'],
      artista: map['artista'],
      observacoes: map['observacoes'],
      tags: List<String>.from(map['tags'] ?? []),
      dataAdicao: map['dataAdicao']?.toDate() ?? DateTime.now(),
      adquirido: map['adquirido'] ?? false,
    );
  }

  // Converter de WishlistItem para Map (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'nome': nome,
      'descricao': descricao,
      'categoria': categoria,
      'artista': artista,
      'observacoes': observacoes,
      'tags': tags,
      'dataAdicao': dataAdicao,
      'adquirido': adquirido,
    };
  }

  // Criar cópia com modificações
  WishlistItem copyWith({
    String? id,
    String? userId,
    String? nome,
    String? descricao,
    String? categoria,
    String? artista,
    String? observacoes,
    List<String>? tags,
    DateTime? dataAdicao,
    bool? adquirido,
  }) {
    return WishlistItem(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      categoria: categoria ?? this.categoria,
      artista: artista ?? this.artista,
      observacoes: observacoes ?? this.observacoes,
      tags: tags ?? this.tags,
      dataAdicao: dataAdicao ?? this.dataAdicao,
      adquirido: adquirido ?? this.adquirido,
    );
  }

  // Converter WishlistItem para ItemColecao (quando marcar como adquirido)
  Map<String, dynamic> toItemColecaoMap() {
    return {
      'userId': userId,
      'nome': nome,
      'descricao': descricao,
      'categoria': categoria,
      'artista': artista,
      'fotos': <String>[], // Sem fotos inicialmente
      'tags': tags,
      'dataAdicao': DateTime.now(),
      'adquirido': true,
    };
  }
}