import 'package:flutter/material.dart';
import 'editor_screen.dart';
import 'generador_flutter_screen.dart';
import 'constructor_screen.dart';
import 'proyectos_screen.dart';
import 'github_screen.dart';
import 'notas_screen.dart';
import 'calculadora_screen.dart';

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
    final List<Map<String, dynamic>> herramientas = [
      {
        'titulo': 'Editor + Vista Previa',
        'icono': Icons.code,
        'color': Colors.blue,
        'accion': () => _abrir(const EditorScreen()),
      },
      {
        'titulo': 'Widgets Flutter',
        'icono': Icons.widgets,
        'color': Colors.indigo,
        'accion': () => _abrir(const GeneradorFlutterScreen()),
      },
      {
        'titulo': 'Constructor Visual',
        'icono': Icons.design_services,
        'color': Colors.orange,
        'accion': () => _abrir(const ConstructorScreen()),
      },
      {
        'titulo': 'Mis Proyectos',
        'icono': Icons.folder_special,
        'color': Colors.amber.shade800,
        'accion': () => _abrir(const ProyectosScreen()),
      },
      {
        'titulo': 'Subir a GitHub',
        'icono': Icons.cloud_upload,
        'color': Colors.green,
        'accion': () => _abrir(const GithubScreen()),
      },
      {
        'titulo': 'Notas y Tareas',
        'icono': Icons.edit_note,
        'color': Colors.teal,
        'accion': () => _abrir(const NotasScreen()),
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
        title: const Text('Flutter Studio Móvil'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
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
                  Text('Flutter Dev Studio', style: TextStyle(color: Colors.white, fontSize: 20)),
                  Text('v2.0.0 - Suite Completa', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.code),
              title: const Text('Editor de Código en Vivo'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const EditorScreen());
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
              leading: const Icon(Icons.folder_special),
              title: const Text('Mis Proyectos Guardados'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const ProyectosScreen());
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
            const Divider(),
            ListTile(
              leading: const Icon(Icons.calculate),
              title: const Text('Calculadora Auxiliar'),
              onTap: () {
                Navigator.pop(context);
                _abrir(const CalculadoraScreen());
              },
            ),
          ],
        ),
      ),
      body: cuerpoActual,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrir(const EditorScreen()),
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
