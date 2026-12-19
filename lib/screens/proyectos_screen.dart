import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProyectosScreen extends StatefulWidget {
  const ProyectosScreen({super.key});

  @override
  State<ProyectosScreen> createState() => _ProyectosScreenState();
}

class _ProyectosScreenState extends State<ProyectosScreen> {
  List<Map<String, String>> _proyectos = [];

  @override
  void initState() {
    super.initState();
    _cargarProyectos();
  }

  Future<void> _cargarProyectos() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('lista_proyectos');
    if (raw != null) {
      final List decoded = jsonDecode(raw);
      setState(() {
        _proyectos = decoded.map((e) => Map<String, String>.from(e)).toList();
      });
    }
  }

  Future<void> _guardarLista() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lista_proyectos', jsonEncode(_proyectos));
  }

  void _nuevoProyectoDialogo() {
    final nombreCtrl = TextEditingController();
    final codigoCtrl = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Guardar Nuevo Archivo'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nombreCtrl,
              decoration: const InputDecoration(labelText: 'Nombre (ej. login_screen.dart)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: codigoCtrl,
              maxLines: 4,
              decoration: const InputDecoration(labelText: 'Pega aquí el código', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              if (nombreCtrl.text.trim().isNotEmpty) {
                setState(() {
                  _proyectos.add({
                    'nombre': nombreCtrl.text.trim(),
                    'codigo': codigoCtrl.text,
                    'fecha': DateTime.now().toString().substring(0, 16),
                  });
                });
                _guardarLista();
                Navigator.pop(context);
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mis Proyectos Guardados')),
      body: _proyectos.isEmpty
          ? const Center(child: Text('No tienes archivos guardados aún.\nToca + para crear uno.', textAlign: TextAlign.center))
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: _proyectos.length,
              itemBuilder: (context, i) {
                final p = _proyectos[i];
                return Card(
                  child: ListTile(
                    leading: const Icon(Icons.description, color: Colors.amber),
                    title: Text(p['nombre']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('Guardado: ${p['fecha']}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.copy, color: Colors.blue),
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: p['codigo']!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Código copiado al portapapeles')),
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () {
                            setState(() => _proyectos.removeAt(i));
                            _guardarLista();
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _nuevoProyectoDialogo,
        child: const Icon(Icons.add),
      ),
    );
  }
}
