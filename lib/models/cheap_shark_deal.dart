import 'item_coleccion.dart';

class CheapSharkDeal {
  const CheapSharkDeal({
    required this.dealId,
    required this.title,
    required this.salePrice,
    required this.normalPrice,
    required this.thumb,
    required this.steamRatingText,
    required this.metacriticScore,
  });

  final String dealId;
  final String title;
  final double salePrice;
  final double normalPrice;
  final String thumb;
  final String steamRatingText;
  final String metacriticScore;

  factory CheapSharkDeal.fromJson(Map<String, dynamic> json) {
    return CheapSharkDeal(
      dealId: json['dealID']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Sin titulo',
      salePrice: double.tryParse(json['salePrice']?.toString() ?? '') ?? 0,
      normalPrice: double.tryParse(json['normalPrice']?.toString() ?? '') ?? 0,
      thumb: json['thumb']?.toString() ?? '',
      steamRatingText: json['steamRatingText']?.toString() ?? 'Sin rating',
      metacriticScore: json['metacriticScore']?.toString() ?? '0',
    );
  }

  ItemColeccion toItemColeccion() {
    return ItemColeccion(
      id: '',
      titulo: title,
      categoria: 'Videojuego',
      plataforma: 'PC',
      precio: salePrice,
      stock: 1,
      imagen: thumb,
      descripcion:
          'Precio normal: \$${normalPrice.toStringAsFixed(2)}. Rating Steam: $steamRatingText. Metacritic: $metacriticScore.',
      fuente: 'CheapShark API',
    );
  }
}
