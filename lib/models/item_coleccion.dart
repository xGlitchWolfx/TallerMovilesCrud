import 'package:mongo_dart/mongo_dart.dart';

class ItemColeccion {
  const ItemColeccion({
    required this.id,
    required this.titulo,
    required this.categoria,
    required this.plataforma,
    required this.precio,
    required this.stock,
    required this.imagen,
    required this.descripcion,
    required this.fuente,
  });

  final String id;
  final String titulo;
  final String categoria;
  final String plataforma;
  final double precio;
  final int stock;
  final String imagen;
  final String descripcion;
  final String fuente;

  ItemColeccion copyWith({
    String? id,
    String? titulo,
    String? categoria,
    String? plataforma,
    double? precio,
    int? stock,
    String? imagen,
    String? descripcion,
    String? fuente,
  }) {
    return ItemColeccion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      categoria: categoria ?? this.categoria,
      plataforma: plataforma ?? this.plataforma,
      precio: precio ?? this.precio,
      stock: stock ?? this.stock,
      imagen: imagen ?? this.imagen,
      descripcion: descripcion ?? this.descripcion,
      fuente: fuente ?? this.fuente,
    );
  }

  factory ItemColeccion.fromMap(Map<String, dynamic> map) {
    final rawId = map['_id'] ?? map['id'];
    return ItemColeccion(
      id: rawId is ObjectId ? rawId.oid : rawId.toString(),
      titulo: map['titulo']?.toString() ?? '',
      categoria: map['categoria']?.toString() ?? '',
      plataforma: map['plataforma']?.toString() ?? '',
      precio: _toDouble(map['precio']),
      stock: _toInt(map['stock']),
      imagen: map['imagen']?.toString() ?? '',
      descripcion: map['descripcion']?.toString() ?? '',
      fuente: map['fuente']?.toString() ?? 'manual',
    );
  }

  Map<String, dynamic> toMap({bool includeId = true}) {
    return {
      if (includeId) '_id': ObjectId.fromHexString(id),
      'titulo': titulo,
      'categoria': categoria,
      'plataforma': plataforma,
      'precio': precio,
      'stock': stock,
      'imagen': imagen,
      'descripcion': descripcion,
      'fuente': fuente,
    };
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse(value?.toString() ?? '') ?? 0;
  }

  static int _toInt(dynamic value) {
    if (value is num) return value.toInt();
    return int.tryParse(value?.toString() ?? '') ?? 0;
  }
}
