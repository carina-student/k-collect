class UserModel {
  final String uid;
  final String email;
  final String nome;
  final DateTime dataCriacao;

  UserModel({
    required this.uid,
    required this.email,
    required this.nome,
    required this.dataCriacao,
  });

  // Converter de Map (Firestore) para UserModel
  factory UserModel.fromMap(Map<String, dynamic> map, String uid) {
    return UserModel(
      uid: uid,
      email: map['email'] ?? '',
      nome: map['nome'] ?? '',
      dataCriacao: map['dataCriacao']?.toDate() ?? DateTime.now(),
    );
  }

  // Converter de UserModel para Map (para salvar no Firestore)
  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'nome': nome,
      'dataCriacao': dataCriacao,
    };
  }

  // Criar cópia com modificações
  UserModel copyWith({
    String? uid,
    String? email,
    String? nome,
    DateTime? dataCriacao,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      nome: nome ?? this.nome,
      dataCriacao: dataCriacao ?? this.dataCriacao,
    );
  }
}