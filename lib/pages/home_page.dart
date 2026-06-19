import 'package:flutter/material.dart';

import '../services/mongo_database.dart';
import 'about_page.dart';
import 'api_explorer_page.dart';
import 'collection_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  static const routeName = '/';

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<Map<String, num>> _statsFuture;

  @override
  void initState() {
    super.initState();
    _statsFuture = MongoDatabase.getStats();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('MediaExplorer App')),
      body: RefreshIndicator(
        onRefresh: () async {
          setState(() => _statsFuture = MongoDatabase.getStats());
          await _statsFuture;
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Tu coleccion de videojuegos',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      MongoDatabase.usingFallback
                          ? 'Agrega, organiza y consulta tus juegos favoritos.'
                          : 'Tus datos se guardan en la nube.',
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            FutureBuilder<Map<String, num>>(
              future: _statsFuture,
              builder: (context, snapshot) {
                final stats = snapshot.data ?? const {};
                return Row(
                  children: [
                    _StatCard(
                      title: 'Registros',
                      value: '${stats['total'] ?? 0}',
                      icon: Icons.inventory_2_outlined,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      title: 'Stock',
                      value: '${stats['stock'] ?? 0}',
                      icon: Icons.storage_outlined,
                    ),
                    const SizedBox(width: 10),
                    _StatCard(
                      title: 'Promedio',
                      value:
                          '\$${(stats['promedio'] ?? 0).toDouble().toStringAsFixed(2)}',
                      icon: Icons.attach_money,
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 18),
            _HomeAction(
              icon: Icons.collections_bookmark_outlined,
              title: 'Mi coleccion',
              subtitle: 'Listar, editar, eliminar y ver detalle.',
              onTap: () =>
                  Navigator.pushNamed(context, CollectionPage.routeName).then(
                    (_) => setState(() {
                      _statsFuture = MongoDatabase.getStats();
                    }),
                  ),
            ),
            _HomeAction(
              icon: Icons.travel_explore,
              title: 'Explorar ofertas',
              subtitle: 'Encuentra juegos y guardalos en tu coleccion.',
              onTap: () =>
                  Navigator.pushNamed(context, ApiExplorerPage.routeName).then(
                    (_) => setState(() {
                      _statsFuture = MongoDatabase.getStats();
                    }),
                  ),
            ),
            _HomeAction(
              icon: Icons.info_outline,
              title: 'Acerca de',
              subtitle: 'Informacion general de la aplicacion.',
              onTap: () => Navigator.pushNamed(context, AboutPage.routeName),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.title,
    required this.value,
    required this.icon,
  });

  final String title;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: Theme.of(context).colorScheme.primary),
              const SizedBox(height: 10),
              Text(value, style: Theme.of(context).textTheme.titleLarge),
              Text(title),
            ],
          ),
        ),
      ),
    );
  }
}

class _HomeAction extends StatelessWidget {
  const _HomeAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}
