import 'dart:convert';

class Venda {
  final String id;
  final double valor;
  final DateTime data;
  final String categoria;

  Venda({
    required this.id,
    required this.valor,
    required this.data,
    this.categoria = 'Armação',
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'valor': valor,
      'data': data.toIso8601String(),
      'categoria': categoria,
    };
  }

  factory Venda.fromMap(Map<String, dynamic> map) {
    return Venda(
      id: map['id'] ?? '',
      valor: (map['valor'] as num).toDouble(),
      data: DateTime.parse(map['data']),
      categoria: map['categoria'] ?? 'Geral',
    );
  }

  String toJson() => json.encode(toMap());

  factory Venda.fromJson(String source) => Venda.fromMap(json.decode(source));
}
