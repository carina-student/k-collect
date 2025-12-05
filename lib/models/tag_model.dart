class Tag {
  final String? id;
  final String userId;
  final String nomeTag;
  final String? cor; // Cor para visualização (opcional, ex: "#FF5733")

  Tag({
    this.id,
    required this.userId,
    required this.nomeTag,
    this.cor,
  });

  // Converter de Map (Firestore) para Tag
  factory Tag.fromMap(Map<String, dynamic> map, String id) {
    return Tag(
      id: id,
      userId: map['userId'] ?? '',
      nomeTag: map['nomeTag'] ?? '',
      cor: map['cor'],
    );
  }

  // Converter de Tag para Map (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'nomeTag': nomeTag,
      'cor': cor,
    };
  }

  // Criar cópia com modificações
  Tag copyWith({
    String? id,
    String? userId,
    String? nomeTag,
    String? cor,
  }) {
    return Tag(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nomeTag: nomeTag ?? this.nomeTag,
      cor: cor ?? this.cor,
    );
  }
}