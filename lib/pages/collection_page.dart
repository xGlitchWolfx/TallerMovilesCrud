import 'package:flutter/material.dart';

import '../models/item_coleccion.dart';
import '../services/mongo_database.dart';
import 'detail_page.dart';
import 'form_page.dart';

class CollectionPage extends StatefulWidget {
  const CollectionPage({super.key});

  static const routeName = '/collection';

  @override
  State<CollectionPage> createState() => _CollectionPageState();
}

class _CollectionPageState extends State<CollectionPage> {
  final _scrollController = ScrollController();
  final _items = <ItemColeccion>[];
  final _searchController = TextEditingController();
  int _page = 0;
  final int _limit = 10;
  bool _loading = false;
  bool _hasMore = true;
  String _query = '';

  List<ItemColeccion> get _filteredItems {
    if (_query.trim().isEmpty) return _items;
    final query = _query.toLowerCase();
    return _items
        .where((item) => item.titulo.toLowerCase().contains(query))
        .toList();
  }

  @override
  void initState() {
    super.initState();
    _loadMore();
    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 180) {
        _loadMore();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadMore() async {
    if (_loading || !_hasMore) return;
    setState(() => _loading = true);

    try {
      final newItems = await MongoDatabase.getItems(page: _page, limit: _limit);
      if (!mounted) return;
      setState(() {
        _page++;
        _items.addAll(newItems);
        _hasMore = newItems.length == _limit;
      });
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _items.clear();
      _page = 0;
      _hasMore = true;
    });
    await _loadMore();
  }

  Future<void> _openForm([ItemColeccion? item]) async {
    final saved = await Navigator.pushNamed(
      context,
      FormPage.routeName,
      arguments: item,
    );
    if (saved == true) await _refresh();
  }

  Future<void> _openDetail(ItemColeccion item) async {
    final changed = await Navigator.pushNamed(
      context,
      DetailPage.routeName,
      arguments: item,
    );
    if (changed == true) await _refresh();
  }

  @override
  Widget build(BuildContext context) {
    final visibleItems = _filteredItems;

    return Scaffold(
      appBar: AppBar(title: const Text('Mi coleccion')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo'),
      ),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: ListView.builder(
          controller: _scrollController,
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 88),
          itemCount: visibleItems.length + 2,
          itemBuilder: (context, index) {
            if (index == 0) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    labelText: 'Buscar por titulo',
                  ),
                  onChanged: (value) => setState(() => _query = value),
                ),
              );
            }

            final itemIndex = index - 1;
            if (itemIndex >= visibleItems.length) {
              if (_loading) {
                return const Padding(
                  padding: EdgeInsets.all(18),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              if (visibleItems.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: Text('No hay registros guardados.')),
                );
              }
              return const SizedBox.shrink();
            }

            final item = visibleItems[itemIndex];
            return _CollectionCard(
              item: item,
              onTap: () => _openDetail(item),
              onEdit: () => _openForm(item),
              onDelete: () => _deleteItem(item),
            );
          },
        ),
      ),
    );
  }

  Future<void> _deleteItem(ItemColeccion item) async {
    final confirmed = await _confirmDelete(item);
    if (!confirmed) return;

    await MongoDatabase.deleteItem(item.id);
    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Registro eliminado')));
    await _refresh();
  }

  Future<bool> _confirmDelete(ItemColeccion item) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: Text('Deseas eliminar "${item.titulo}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    return result ?? false;
  }
}

class _CollectionCard extends StatelessWidget {
  const _CollectionCard({
    required this.item,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
  });

  final ItemColeccion item;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: _ItemImage(url: item.imagen),
        title: Text(item.titulo, maxLines: 1, overflow: TextOverflow.ellipsis),
        subtitle: Text(
          '${item.categoria} - ${item.plataforma}\n\$${item.precio.toStringAsFixed(2)} - Stock: ${item.stock}',
        ),
        isThreeLine: true,
        onTap: onTap,
        trailing: PopupMenuButton<String>(
          onSelected: (value) {
            if (value == 'edit') onEdit();
            if (value == 'delete') onDelete();
          },
          itemBuilder: (context) => const [
            PopupMenuItem(value: 'edit', child: Text('Editar')),
            PopupMenuItem(value: 'delete', child: Text('Eliminar')),
          ],
        ),
      ),
    );
  }
}

class _ItemImage extends StatelessWidget {
  const _ItemImage({required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    if (url.trim().isEmpty) {
      return const CircleAvatar(child: Icon(Icons.videogame_asset));
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: 56,
        height: 56,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) =>
            const CircleAvatar(child: Icon(Icons.broken_image_outlined)),
      ),
    );
  }
}
