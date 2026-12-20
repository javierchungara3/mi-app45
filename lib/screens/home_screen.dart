import 'package:flutter/material.dart';
import '../main.dart';
import 'editor_screen.dart';
import 'ide_studio_screen.dart';
import 'generador_flutter_screen.dart';
import 'constructor_screen.dart';
import 'proyectos_screen.dart';
import 'github_screen.dart';
import 'recursos_screen.dart';
import 'actions_screen.dart';
import 'fabrica_screen.dart';
import 'api_tester_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceActual = 0;

  void _abrir(Widget pantalla) {
    Navigator.push(context, MaterialPageRoute(builder: (context) => pantalla));
  }

  @override
  Widget build(BuildContext context) {
    final esOscuro = Theme.of(context).brightness == Brightness.dark;

    final List<Map<String, dynamic>> herramientas = [
      {
        'titulo': 'IDE Pro (Simulador)',
        'icono': Icons.code,
        'color': Colors.blue,
        'accion': () => _abrir(const IdeStudioScreen()),
      },
      {
        'titulo': 'Constructor Visual',
        'icono': Icons.design_services,
        'color': Colors.orange,
        'accion': () => _abrir(const ConstructorScreen()),
      },
      {
        'titulo': 'Fábrica de Apps',
        'icono': Icons.auto_fix_high,
        'color': Colors.deepPurple,
        'accion': () => _abrir(const FabricaScreen()),
      },
      {
        'titulo': 'Subir a GitHub',
        'icono': Icons.cloud_upload,
        'color': Colors.green,
        'accion': () => _abrir(const GithubScreen()),
      },
      {
        'titulo': 'Monitor de APKs',
        'icono': Icons.build_circle,
        'color': Colors.purple,
        'accion': () => _abrir(const ActionsScreen()),
      },
      {
        'titulo': 'Probador APIs / JSON',
        'icono': Icons.http,
        'color': Colors.teal,
        'accion': () => _abrir(const ApiTesterScreen()),
      },
    ];

    Widget cuerpoActual;
    if (_indiceActual == 0) {
      cuerpoActual = Padding(
        padding: const EdgeInsets.all(16.0),
        child: GridView.builder(
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
          ),
          itemCount: herramientas.length,
          itemBuilder: (context, index) {
            final item = herramientas[index];
            return Card(
              elevation: 3,
              child: InkWell(
                onTap: item['accion'],
                borderRadius: BorderRadius.circular(12),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(item['icono'], size: 44, color: item['color']),
                    const SizedBox(height: 10),
                    Text(
                      item['titulo'],
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    } else if (_indiceActual == 1) {
      cuerpoActual = const GeneradorFlutterScreen();
    } else {
      cuerpoActual = const ProyectosScreen();
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Flutter Studio'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(esOscuro ? Icons.light_mode : Icons.dark_mode),
            tooltip: 'Cambiar Tema Claro/Oscuro',
            onPressed: () => MiSuperApp.of(context)?.cambiarTema(),
          ),
        ],
      ),
      drawer: Drawer(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              decoration: BoxDecoration(color: Colors.blue.shade800),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.developer_mode, color: Colors.white, size: 48),
                  SizedBox(height: 8),
                  Text('Flutter Studio', style: TextStyle(color: Colors.white, fontSize: 20)),
                  Text('v3.5.0 - Suite Completa', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.auto_fix_high),
              title: const Text('Fábrica de Apps (1-Clic)'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const FabricaScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Editor de Código en Vivo'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const IdeStudioScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.design_services),
              title: const Text('Constructor Visual UI'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const ConstructorScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.http),
              title: const Text('Probador de APIs / JSON'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const ApiTesterScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.palette),
              title: const Text('Íconos y Colores Material'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const RecursosScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.cloud_upload),
              title: const Text('Publicar en GitHub'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const GithubScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.build_circle),
              title: const Text('Monitor de Compilaciones'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const ActionsScreen());
              },
            ),
          ],
        ),
      ),
      body: cuerpoActual,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(const IdeStudioScreen()),
        icon: const Icon(Icons.add),
        label: const Text('Nuevo Código'),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (int index) => setState(() => _indiceActual = index),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.developer_board), label: 'Estudio'),
          NavigationDestination(icon: Icon(Icons.extension), label: 'Widgets'),
          NavigationDestination(icon: Icon(Icons.folder), label: 'Archivos'),
        ],
      ),
    );
  }
}
