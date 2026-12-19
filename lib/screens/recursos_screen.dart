import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RecursosScreen extends StatelessWidget {
  const RecursosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, dynamic>> iconos = [
      {'nombre': 'Icons.home', 'icono': Icons.home},
      {'nombre': 'Icons.code', 'icono': Icons.code},
      {'nombre': 'Icons.rocket_launch', 'icono': Icons.rocket_launch},
      {'nombre': 'Icons.shopping_cart', 'icono': Icons.shopping_cart},
      {'nombre': 'Icons.favorite', 'icono': Icons.favorite},
      {'nombre': 'Icons.settings', 'icono': Icons.settings},
      {'nombre': 'Icons.cloud_upload', 'icono': Icons.cloud_upload},
      {'nombre': 'Icons.qr_code', 'icono': Icons.qr_code},
      {'nombre': 'Icons.camera_alt', 'icono': Icons.camera_alt},
      {'nombre': 'Icons.person', 'icono': Icons.person},
      {'nombre': 'Icons.search', 'icono': Icons.search},
      {'nombre': 'Icons.notifications', 'icono': Icons.notifications},
    ];

    final List<Map<String, dynamic>> colores = [
      {'nombre': 'Colors.blue', 'color': Colors.blue},
      {'nombre': 'Colors.indigo', 'color': Colors.indigo},
      {'nombre': 'Colors.teal', 'color': Colors.teal},
      {'nombre': 'Colors.green', 'color': Colors.green},
      {'nombre': 'Colors.orange', 'color': Colors.orange},
      {'nombre': 'Colors.deepPurple', 'color': Colors.deepPurple},
      {'nombre': 'Colors.redAccent', 'color': Colors.redAccent},
      {'nombre': 'Colors.blueGrey', 'color': Colors.blueGrey},
    ];

    void copiar(String texto) {
      Clipboard.setData(ClipboardData(text: texto));
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Copiado: $texto'), duration: const Duration(seconds: 1)),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Íconos y Colores Flutter'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.emoji_symbols), text: 'Íconos'),
              Tab(icon: Icon(Icons.palette), text: 'Colores'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            GridView.builder(
              padding: const EdgeInsets.all(12),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
              ),
              itemCount: iconos.length,
              itemBuilder: (context, i) {
                return Card(
                  child: InkWell(
                    onTap: () => copiar(iconos[i]['nombre']),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(iconos[i]['icono'], size: 32, color: Colors.blue),
                        const SizedBox(height: 6),
                        Text(
                          iconos[i]['nombre'].toString().replaceFirst('Icons.', ''),
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
            ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: colores.length,
              itemBuilder: (context, i) {
                return Card(
                  child: ListTile(
                    leading: CircleAvatar(backgroundColor: colores[i]['color']),
                    title: Text(colores[i]['nombre'], style: const TextStyle(fontFamily: 'monospace')),
                    trailing: const Icon(Icons.copy),
                    onTap: () => copiar(colores[i]['nombre']),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
