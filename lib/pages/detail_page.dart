import 'package:flutter/material.dart';

import '../models/item_coleccion.dart';
import '../services/mongo_database.dart';
import 'form_page.dart';

class DetailPage extends StatefulWidget {
  const DetailPage({super.key, required this.item});

  static const routeName = '/detail';

  final ItemColeccion item;

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  late ItemColeccion _item;

  @override
  void initState() {
    super.initState();
    _item = widget.item;
  }

  Future<void> _edit() async {
    final saved = await Navigator.pushNamed(
      context,
      FormPage.routeName,
      arguments: _item,
    );
    if (saved == true && mounted) Navigator.pop(context, true);
  }

  Future<void> _delete() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar registro'),
        content: Text('Deseas eliminar "${_item.titulo}"?'),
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

    if (confirmed != true) return;
    await MongoDatabase.deleteItem(_item.id);
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Registro eliminado')));
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle'),
        actions: [
          IconButton(
            tooltip: 'Editar',
            onPressed: _edit,
            icon: const Icon(Icons.edit_outlined),
          ),
          IconButton(
            tooltip: 'Eliminar',
            onPressed: _delete,
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (_item.imagen.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                _item.imagen,
                height: 190,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => Container(
                  height: 120,
                  alignment: Alignment.center,
                  color: Colors.black12,
                  child: const Icon(Icons.broken_image_outlined),
                ),
              ),
            ),
          const SizedBox(height: 16),
          Text(_item.titulo, style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(label: Text(_item.categoria)),
              Chip(label: Text(_item.plataforma)),
              Chip(label: Text(_item.fuente)),
            ],
          ),
          const SizedBox(height: 16),
          _DetailRow(
            icon: Icons.attach_money,
            label: 'Precio',
            value: '\$${_item.precio.toStringAsFixed(2)}',
          ),
          _DetailRow(
            icon: Icons.inventory_outlined,
            label: 'Stock',
            value: '${_item.stock}',
          ),
          _DetailRow(icon: Icons.badge_outlined, label: 'ID', value: _item.id),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(_item.descripcion),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        leading: Icon(icon),
        title: Text(label),
        subtitle: Text(value),
      ),
    );
  }
}
