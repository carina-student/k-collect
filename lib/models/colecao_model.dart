class Colecao {
  final String? id;
  final String userId;
  final String nomeColecao;
  final String? descricaoColecao;
  final DateTime dataCriacao;

  Colecao({
    this.id,
    required this.userId,
    required this.nomeColecao,
    this.descricaoColecao,
    required this.dataCriacao,
  });

  // Converter de Map (Firestore) para Colecao
  factory Colecao.fromMap(Map<String, dynamic> map, String id) {
    return Colecao(
      id: id,
      userId: map['userId'] ?? '',
      nomeColecao: map['nomeColecao'] ?? '',
      descricaoColecao: map['descricaoColecao'],
      dataCriacao: map['dataCriacao']?.toDate() ?? DateTime.now(),
    );
  }

  // Converter de Colecao para Map (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'nomeColecao': nomeColecao,
      'descricaoColecao': descricaoColecao,
      'dataCriacao': dataCriacao,
    };
  }

  // Criar cópia com modificações
  Colecao copyWith({
    String? id,
    String? userId,
    String? nomeColecao,
    String? descricaoColecao,
    DateTime? dataCriacao,
  }) {
    return Colecao(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      nomeColecao: nomeColecao ?? this.nomeColecao,
      descricaoColecao: descricaoColecao ?? this.descricaoColecao,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }
}