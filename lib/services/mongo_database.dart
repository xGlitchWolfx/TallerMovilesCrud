import 'package:mongo_dart/mongo_dart.dart';

import '../models/item_coleccion.dart';

class MongoDatabase {
  static const mongoUri = String.fromEnvironment('MONGO_URI', defaultValue: '');
  static const collectionName = String.fromEnvironment(
    'MONGO_COLLECTION',
    defaultValue: 'items_coleccion',
  );

  static Db? _db;
  static DbCollection? _collection;
  static final List<ItemColeccion> _fallbackItems = [
    ItemColeccion(
      id: ObjectId().oid,
      titulo: 'Hollow Knight',
      categoria: 'Videojuego',
      plataforma: 'PC',
      precio: 7.49,
      stock: 2,
      imagen:
          'https://cdn.cloudflare.steamstatic.com/steam/apps/367520/capsule_sm_120.jpg',
      descripcion: 'Registro de ejemplo para probar el CRUD local.',
      fuente: 'manual',
    ),
  ];

  static bool get usingFallback => _collection == null;

  static Future<void> connect() async {
    if (mongoUri.isEmpty) return;

    try {
      _db = await Db.create(mongoUri);
      await _db!.open();
      _collection = _db!.collection(collectionName);
    } catch (_) {
      _collection = null;
    }
  }

  static Future<List<ItemColeccion>> getItems({
    int page = 0,
    int limit = 20,
  }) async {
    if (_collection == null) {
      final start = page * limit;
      if (start >= _fallbackItems.length) return [];
      final end = (start + limit).clamp(0, _fallbackItems.length).toInt();
      return _fallbackItems.sublist(start, end);
    }

    final docs = await _collection!
        .find(where.sortBy('titulo').skip(page * limit).limit(limit))
        .toList();

    return docs.map(ItemColeccion.fromMap).toList();
  }

  static Future<void> insertItem(ItemColeccion item) async {
    final itemWithId = item.id.isEmpty
        ? item.copyWith(id: ObjectId().oid)
        : item;

    if (_collection == null) {
      _fallbackItems.insert(0, itemWithId);
      return;
    }

    await _collection!.insertOne(itemWithId.toMap());
  }

  static Future<void> updateItem(ItemColeccion item) async {
    if (_collection == null) {
      final index = _fallbackItems.indexWhere((stored) => stored.id == item.id);
      if (index != -1) _fallbackItems[index] = item;
      return;
    }

    await _collection!.updateOne(
      where.id(ObjectId.fromHexString(item.id)),
      modify
          .set('titulo', item.titulo)
          .set('categoria', item.categoria)
          .set('plataforma', item.plataforma)
          .set('precio', item.precio)
          .set('stock', item.stock)
          .set('imagen', item.imagen)
          .set('descripcion', item.descripcion)
          .set('fuente', item.fuente),
    );
  }

  static Future<void> deleteItem(String id) async {
    if (_collection == null) {
      _fallbackItems.removeWhere((item) => item.id == id);
      return;
    }

    await _collection!.deleteOne(where.id(ObjectId.fromHexString(id)));
  }

  static Future<bool> existsByTitle(String title) async {
    final normalized = title.trim().toLowerCase();
    if (_collection == null) {
      return _fallbackItems.any(
        (item) => item.titulo.trim().toLowerCase() == normalized,
      );
    }

    final item = await _collection!.findOne(where.eq('titulo', title));
    return item != null;
  }

  static Future<Map<String, num>> getStats() async {
    final items = await getItems(limit: 1000);
    final total = items.length;
    final stock = items.fold<int>(0, (sum, item) => sum + item.stock);
    final prices = items.fold<double>(0, (sum, item) => sum + item.precio);
    return {
      'total': total,
      'stock': stock,
      'promedio': total == 0 ? 0 : prices / total,
    };
  }
}
