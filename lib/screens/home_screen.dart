import 'package:flutter/material.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceActual = 0;

  // Lista de herramientas para la cuadrícula principal
  final List<Map<String, dynamic>> _herramientas = [
    {'titulo': 'Herramienta 1', 'icono': Icons.build, 'color': Colors.blue},
    {'titulo': 'Herramienta 2', 'icono': Icons.folder, 'color': Colors.orange},
    {'titulo': 'Herramienta 3', 'icono': Icons.analytics, 'color': Colors.green},
    {'titulo': 'Herramienta 4', 'icono': Icons.qr_code_scanner, 'color': Colors.purple},
    {'titulo': 'Herramienta 5', 'icono': Icons.cloud_upload, 'color': Colors.teal},
    {'titulo': 'Herramienta 6', 'icono': Icons.settings, 'color': Colors.redAccent},
  ];

  void _mostrarMensaje(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Abriste: $texto'), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Principal'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => _mostrarMensaje('Buscador'),
          ),
          IconButton(
            icon: const Icon(Icons.notifications),
            onPressed: () => _mostrarMensaje('Notificaciones'),
          ),
        ],
      ),
      // MENÚ LATERAL (DRAWER) PARA ESCALAR EL PROYECTO
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue.shade700),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.apps, color: Colors.white, size: 48),
                  SizedBox(height: 8),
                  Text('Mi Proyecto Amplio', style: TextStyle(color: Colors.white, fontSize: 20)),
                  Text('v1.0.0', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dashboard),
              title: const Text('Inicio / Panel'),
              onTap: () => Navigator.pop(context),
            ),
            ListTile(
              leading: const Icon(Icons.storage),
              title: const Text('Base de Datos'),
              onTap: () {
                Navigator.pop(context);
                _mostrarMensaje('Base de Datos');
              },
            ),
            ListTile(
              leading: const Icon(Icons.tune),
              title: const Text('Configuración Avanzada'),
              onTap: () {
                Navigator.pop(context);
                _mostrarMensaje('Configuración');
              },
            ),
          ],
        ),
      ),
      // CUERPO PRINCIPAL SEGÚN LA PESTAÑA INFERIOR
      body: _indiceActual == 0
          ? Padding(
              padding: const EdgeInsets.all(16.0),
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: _herramientas.length,
                itemBuilder: (context, index) {
                  final item = _herramientas[index];
                  return Card(
                    elevation: 3,
                    child: InkWell(
                      onTap: () => _mostrarMensaje(item['titulo']),
                      borderRadius: BorderRadius.circular(12),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(item['icono'], size: 42, color: item['color']),
                          const SizedBox(height: 10),
                          Text(item['titulo'], style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            )
          : Center(
              child: Text(
                'Sección ${_indiceActual + 1} lista para programar',
                style: const TextStyle(fontSize: 18),
              ),
            ),
      // BOTÓN FLOTANTE DE ACCIÓN RÁPIDA
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarMensaje('Botón de Acción Principal'),
        child: const Icon(Icons.add),
      ),
      // BARRA DE NAVEGACIÓN INFERIOR
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (int index) {
          setState(() {
            _indiceActual = index;
          });
        },
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.explore), label: 'Explorar'),
          NavigationDestination(icon: Icon(Icons.person), label: 'Perfil'),
        ],
      ),
    );
  }
}
