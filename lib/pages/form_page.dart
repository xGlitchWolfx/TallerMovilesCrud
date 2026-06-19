import 'package:flutter/material.dart';

import '../models/item_coleccion.dart';
import '../services/mongo_database.dart';

class FormPage extends StatefulWidget {
  const FormPage({super.key, this.item});

  static const routeName = '/form';

  final ItemColeccion? item;

  @override
  State<FormPage> createState() => _FormPageState();
}

class _FormPageState extends State<FormPage> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _tituloController;
  late final TextEditingController _categoriaController;
  late final TextEditingController _plataformaController;
  late final TextEditingController _precioController;
  late final TextEditingController _stockController;
  late final TextEditingController _imagenController;
  late final TextEditingController _descripcionController;
  bool _saving = false;

  bool get _isEditing => widget.item != null;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _tituloController = TextEditingController(text: item?.titulo ?? '');
    _categoriaController = TextEditingController(
      text: item?.categoria ?? 'Videojuego',
    );
    _plataformaController = TextEditingController(
      text: item?.plataforma ?? 'PC',
    );
    _precioController = TextEditingController(
      text: item?.precio.toStringAsFixed(2) ?? '',
    );
    _stockController = TextEditingController(text: '${item?.stock ?? 1}');
    _imagenController = TextEditingController(text: item?.imagen ?? '');
    _descripcionController = TextEditingController(
      text: item?.descripcion ?? '',
    );
  }

  @override
  void dispose() {
    _tituloController.dispose();
    _categoriaController.dispose();
    _plataformaController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    _imagenController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);

    final item = ItemColeccion(
      id: widget.item?.id ?? '',
      titulo: _tituloController.text.trim(),
      categoria: _categoriaController.text.trim(),
      plataforma: _plataformaController.text.trim(),
      precio: double.parse(_precioController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      imagen: _imagenController.text.trim(),
      descripcion: _descripcionController.text.trim(),
      fuente: widget.item?.fuente ?? 'manual',
    );

    try {
      if (_isEditing) {
        await MongoDatabase.updateItem(item);
      } else {
        await MongoDatabase.insertItem(item);
      }
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isEditing ? 'Registro actualizado' : 'Registro creado',
          ),
        ),
      );
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar registro' : 'Nuevo registro'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _TextField(
              controller: _tituloController,
              label: 'Titulo',
              icon: Icons.title,
            ),
            _TextField(
              controller: _categoriaController,
              label: 'Categoria',
              icon: Icons.category_outlined,
            ),
            _TextField(
              controller: _plataformaController,
              label: 'Plataforma',
              icon: Icons.computer,
            ),
            _TextField(
              controller: _precioController,
              label: 'Precio',
              icon: Icons.attach_money,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              validator: _validateDouble,
            ),
            _TextField(
              controller: _stockController,
              label: 'Stock',
              icon: Icons.inventory_outlined,
              keyboardType: TextInputType.number,
              validator: _validateInt,
            ),
            _TextField(
              controller: _imagenController,
              label: 'URL de imagen',
              icon: Icons.image_outlined,
              requiredField: false,
            ),
            _TextField(
              controller: _descripcionController,
              label: 'Descripcion',
              icon: Icons.description_outlined,
              maxLines: 4,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Guardando...' : 'Guardar'),
            ),
          ],
        ),
      ),
    );
  }

  String? _validateDouble(String? value) {
    final parsed = double.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0) return 'Ingresa un numero valido';
    return null;
  }

  String? _validateInt(String? value) {
    final parsed = int.tryParse(value?.trim() ?? '');
    if (parsed == null || parsed < 0) return 'Ingresa un entero valido';
    return null;
  }
}

class _TextField extends StatelessWidget {
  const _TextField({
    required this.controller,
    required this.label,
    required this.icon,
    this.keyboardType,
    this.validator,
    this.maxLines = 1,
    this.requiredField = true,
  });

  final TextEditingController controller;
  final String label;
  final IconData icon;
  final TextInputType? keyboardType;
  final String? Function(String?)? validator;
  final int maxLines;
  final bool requiredField;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        maxLines: maxLines,
        decoration: InputDecoration(prefixIcon: Icon(icon), labelText: label),
        validator:
            validator ??
            (value) {
              if (requiredField && (value == null || value.trim().isEmpty)) {
                return 'Campo obligatorio';
              }
              return null;
            },
      ),
    );
  }
}
