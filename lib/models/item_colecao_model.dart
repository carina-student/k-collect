class ItemColecao {
  final String? id;
  final String userId;
  final String colecaoId; // Referência à coleção que este item pertence
  final String nome;
  final String? descricao;
  final String? categoria; 
  final String? artista; 
  final List<String> fotos; 
  final List<String> tags; 
  final DateTime dataAdicao;
  final bool adquirido; 

  ItemColecao({
    this.id,
    required this.userId,
    required this.colecaoId,
    required this.nome,
    this.descricao,
    this.categoria,
    this.artista,
    this.fotos = const [],
    this.tags = const [],
    required this.dataAdicao,
    this.adquirido = true,
  });

  // Converter de Map (Firestore) para ItemColecao
  factory ItemColecao.fromMap(Map<String, dynamic> map, String id) {
    return ItemColecao(
      id: id,
      userId: map['userId'] ?? '',
      colecaoId: map['colecaoId'] ?? '',
      nome: map['nome'] ?? '',
      descricao: map['descricao'],
      categoria: map['categoria'],
      artista: map['artista'],
      fotos: List<String>.from(map['fotos'] ?? []),
      tags: List<String>.from(map['tags'] ?? []),
      dataAdicao: map['dataAdicao']?.toDate() ?? DateTime.now(),
      adquirido: map['adquirido'] ?? true,
    );
  }

  // Converter de ItemColecao para Map (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'colecaoId': colecaoId,
      'nome': nome,
      'descricao': descricao,
      'categoria': categoria,
      'artista': artista,
      'fotos': fotos,
      'tags': tags,
      'dataAdicao': dataAdicao,
      'adquirido': adquirido,
    };
  }

  // Criar cópia com modificações
  ItemColecao copyWith({
    String? id,
    String? userId,
    String? colecaoId,
    String? nome,
    String? descricao,
    String? categoria,
    String? artista,
    List<String>? fotos,
    List<String>? tags,
    DateTime? dataAdicao,
    bool? adquirido,
  }) {
    return ItemColecao(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      colecaoId: colecaoId ?? this.colecaoId,
      nome: nome ?? this.nome,
      descricao: descricao ?? this.descricao,
      categoria: categoria ?? this.categoria,
      artista: artista ?? this.artista,
      fotos: fotos ?? this.fotos,
      tags: tags ?? this.tags,
      dataAdicao: dataAdicao ?? this.dataAdicao,
      adquirido: adquirido ?? this.adquirido,
    );
  }
}