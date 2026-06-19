import 'package:flutter/material.dart';

import '../models/cheap_shark_deal.dart';
import '../services/cheap_shark_service.dart';
import '../services/mongo_database.dart';

class ApiExplorerPage extends StatefulWidget {
  const ApiExplorerPage({super.key});

  static const routeName = '/api';

  @override
  State<ApiExplorerPage> createState() => _ApiExplorerPageState();
}

class _ApiExplorerPageState extends State<ApiExplorerPage> {
  final _scrollController = ScrollController();
  final _deals = <CheapSharkDeal>[];
  int _page = 0;
  final int _limit = 10;
  bool _loading = false;
  bool _hasMore = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 220) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final newDeals = await CheapSharkService.getDeals(
        page: _page,
        limit: _limit,
      );
      if (!mounted) return;
      setState(() {
        _page++;
        _deals.addAll(newDeals);
        _hasMore = newDeals.length == _limit;
      });
    } catch (_) {
      if (!mounted) return;
      setState(
        () => _error =
            'No se pudieron cargar las ofertas. Revisa tu conexion e intenta de nuevo.',
      );
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _deals.clear();
      _page = 0;
      _hasMore = true;
      _error = null;
    });
    await _loadMore();
  }

  Future<void> _saveDeal(CheapSharkDeal deal) async {
    final exists = await MongoDatabase.existsByTitle(deal.title);
    if (!mounted) return;
    if (exists) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ese juego ya esta en tu coleccion')),
      );
      return;
    }

    await MongoDatabase.insertItem(deal.toItemColeccion());
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Guardado en mi coleccion')));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ofertas de juegos')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.all(16),
          itemCount: _deals.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      'Explora ofertas de videojuegos y guarda las que te interesen.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                ),
              );
            }

            final dealIndex = index - 1;
            if (dealIndex >= _deals.length) {
              if (_loading) {
                return const Padding(
                  padding: EdgeInsets.all(18),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (_error != null) {
                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 8),
                        FilledButton.icon(
                          onPressed: _loadMore,
                          icon: const Icon(Icons.refresh),
                          label: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  ),
                );
              }
              return const SizedBox.shrink();
            }

            final deal = _deals[dealIndex];
            return _DealCard(deal: deal, onSave: () => _saveDeal(deal));
          },
        ),
      ),
    );
  }
}

class _DealCard extends StatelessWidget {
  const _DealCard({required this.deal, required this.onSave});

  final CheapSharkDeal deal;
  final VoidCallback onSave;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                deal.thumb,
                width: 76,
                height: 76,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  width: 76,
                  height: 76,
                  color: Colors.black12,
                  child: const Icon(Icons.videogame_asset),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    deal.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Oferta: \$${deal.salePrice.toStringAsFixed(2)} | Normal: \$${deal.normalPrice.toStringAsFixed(2)}',
                  ),
                  Text(
                    'Steam: ${deal.steamRatingText} | MC: ${deal.metacriticScore}',
                  ),
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: FilledButton.icon(
                      onPressed: onSave,
                      icon: const Icon(Icons.bookmark_add_outlined),
                      label: const Text('Guardar'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
