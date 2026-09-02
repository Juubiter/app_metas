import 'dart:convert';

class Venda {
  final String? id;
  final double valor;
  final DateTime data;
  final String? categoria;
  final String? descricao;
  final String? sequencia;

  Venda({
    this.id,
    required this.valor,
    required this.data,
    this.categoria,
    this.descricao,
    this.sequencia,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'valor': valor,
      'data': data.toIso8601String(),
      'categoria': categoria,
      'descricao': descricao,
      'sequencia': sequencia,
    };
  }

  factory Venda.fromMap(Map<String, dynamic> map) {
    return Venda(
      id: map['id'] as String?,
      valor: (map['valor'] as num).toDouble(),
      data: DateTime.parse(map['data'] as String),
      categoria: map['categoria'] as String?,
      descricao: map['descricao'] as String?,
      sequencia:
          map['sequencia']
              as String?, // <-- Adicionado aqui para ler a sequência corretamente
    );
  }

  String toJson() => json.encode(toMap());

  factory Venda.fromJson(String source) => Venda.fromMap(json.decode(source));
}
