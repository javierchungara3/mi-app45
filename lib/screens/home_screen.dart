import 'package:flutter/material.dart';
import 'notas_screen.dart';
import 'calculadora_screen.dart';
import 'generador_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceActual = 0;

  void _abrirPantalla(Widget pantalla) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => pantalla),
    );
  }

  void _mostrarAviso(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('$texto: Listo para conectar'), duration: const Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> herramientas = [
      {
        'titulo': 'Notas y Tareas',
        'icono': Icons.edit_note,
        'color': Colors.blue,
        'accion': () => _abrirPantalla(const NotasScreen()),
      },
      {
        'titulo': 'Calculadora',
        'icono': Icons.calculate,
        'color': Colors.orange,
        'accion': () => _abrirPantalla(const CalculadoraScreen()),
      },
      {
        'titulo': 'Creador Fichas',
        'icono': Icons.qr_code_2,
        'color': Colors.teal,
        'accion': () => _abrirPantalla(const GeneradorScreen()),
      },
      {
        'titulo': 'Estadísticas',
        'icono': Icons.bar_chart,
        'color': Colors.green,
        'accion': () => _mostrarAviso('Módulo Estadísticas'),
      },
      {
        'titulo': 'Base de Datos',
        'icono': Icons.storage,
        'color': Colors.purple,
        'accion': () => _mostrarAviso('Módulo Base de Datos'),
      },
      {
        'titulo': 'Ajustes',
        'icono': Icons.settings,
        'color': Colors.redAccent,
        'accion': () => _mostrarAviso('Módulo Ajustes'),
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Panel Principal'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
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
                  Text('v1.1.0 - Con Herramientas', style: TextStyle(color: Colors.white70)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit_note),
              title: const Text('Notas y Tareas'),
              onTap: () {
                Navigator.pop(context);
                _abrirPantalla(const NotasScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.calculate),
              title: const Text('Calculadora Rápida'),
              onTap: () {
                Navigator.pop(context);
                _abrirPantalla(const CalculadoraScreen());
              },
            ),
            ListTile(
              leading: const Icon(Icons.qr_code_2),
              title: const Text('Creador de Fichas'),
              onTap: () {
                Navigator.pop(context);
                _abrirPantalla(const GeneradorScreen());
              },
            ),
          ],
        ),
      ),
      body: _indiceActual == 0
          ? Padding(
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
                _indiceActual == 1 ? 'Explorar Herramientas' : 'Perfil de Usuario',
                style: const TextStyle(fontSize: 18),
              ),
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirPantalla(const NotasScreen()),
        tooltip: 'Nueva Nota Rápida',
        child: const Icon(Icons.add),
      ),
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
