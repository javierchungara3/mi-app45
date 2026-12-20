import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DocsCheatsheetScreen extends StatelessWidget {
  const DocsCheatsheetScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final List<Map<String, String>> comandos = [
      {
        'cat': 'Git',
        'titulo': 'Subir cambios rápidos a GitHub',
        'cmd': 'git add . && git commit -m "actualizacion" && git push origin main',
      },
      {
        'cat': 'Git',
        'titulo': 'Guardar credenciales para no repetir token',
        'cmd': 'git config credential.helper store',
      },
      {
        'cat': 'Git',
        'titulo': 'Descargar cambios remotos (Pull)',
        'cmd': 'git pull origin main',
      },
      {
        'cat': 'Termux',
        'titulo': 'Limpiar caché y liberar memoria',
        'cmd': 'apt clean && pkg autoclean',
      },
      {
        'cat': 'Termux',
        'titulo': 'Dar permiso de almacenamiento a Termux',
        'cmd': 'termux-setup-storage',
      },
      {
        'cat': 'Flutter',
        'titulo': 'Compilar APK de lanzamiento (Release)',
        'cmd': 'flutter build apk --release',
      },
      {
        'cat': 'Flutter',
        'titulo': 'Limpiar archivos temporales de compilación',
        'cmd': 'flutter clean && flutter pub get',
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Guía Rápida (Git / Termux / CLI)')),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: comandos.length,
        itemBuilder: (context, i) {
          final item = comandos[i];
          return Card(
            child: ListTile(
              leading: CircleAvatar(
                backgroundColor: Colors.blue.shade800,
                child: Text(item['cat']![0], style: const TextStyle(color: Colors.white)),
              ),
              title: Text(item['titulo']!, style: const TextStyle(fontWeight: FontWeight.bold)),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Text(
                  item['cmd']!,
                  style: const TextStyle(fontFamily: 'monospace', color: Colors.lightBlueAccent, fontSize: 12),
                ),
              ),
              trailing: IconButton(
                icon: const Icon(Icons.copy),
                onPressed: () {
                  Clipboard.setData(ClipboardData(text: item['cmd']!));
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Comando copiado'), duration: Duration(seconds: 1)),
                  );
                },
              ),
            ),
          );
        },
      ),
    );
  }
}
