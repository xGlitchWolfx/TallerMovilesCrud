import 'package:flutter/material.dart';

import '../services/mongo_database.dart';

class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  static const routeName = '/about';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Acerca de')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'MediaExplorer App',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Aplicacion para administrar una coleccion personal de videojuegos y encontrar ofertas.',
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          const _InfoTile(
            icon: Icons.public,
            title: 'Fuente de ofertas',
            value: 'CheapShark',
          ),
          _InfoTile(
            icon: Icons.storage_outlined,
            title: 'Datos',
            value: MongoDatabase.usingFallback
                ? 'Los registros se guardan durante esta sesion.'
                : 'Los registros se guardan en la nube.',
          ),
          const _InfoTile(
            icon: Icons.checklist_outlined,
            title: 'Opciones',
            value:
                'Crear, editar, eliminar, ver detalles, buscar ofertas y guardar juegos.',
          ),
          const _InfoTile(
            icon: Icons.group_outlined,
            title: 'Integrantes',
            value: 'Kevin Chacon',
          ),
        ],
      ),
    );
  }
}

class _InfoTile extends StatelessWidget {
  const _InfoTile({
    required this.icon,
    required this.title,
    required this.value,
  });

  final IconData icon;
  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(value),
      ),
    );
  }
}
