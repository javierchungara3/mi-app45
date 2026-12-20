import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ActionsScreen extends StatefulWidget {
  const ActionsScreen({super.key});

  @override
  State<ActionsScreen> createState() => _ActionsScreenState();
}

class _ActionsScreenState extends State<ActionsScreen> {
  final _repoCtrl = TextEditingController(text: 'javierchungara3/mi-app45');
  List<dynamic> _ejecuciones = [];
  bool _cargando = false;
  String _mensaje = 'Toca actualizar para revisar tus APKs en la nube';

  @override
  void initState() {
    super.initState();
    _consultarCompilaciones();
  }

  Future<void> _consultarCompilaciones() async {
    setState(() {
      _cargando = true;
      _mensaje = 'Consultando servidores de GitHub...';
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final token = prefs.getString('gh_token') ?? '';
      const host = 'https://github.com';
      final uri = Uri.https('https://github.com', '/repos/${_repoCtrl.text.trim()}/actions/runs', {'per_page': '8'});

      final client = HttpClient();
      final req = await client.getUrl(uri);
      req.headers.set('User-Agent', 'FlutterDevStudio');
      if (token.isNotEmpty) {
        req.headers.set('Authorization', 'token $token');
      }

      final res = await req.close();
      if (res.statusCode == 200) {
        final body = await res.transform(utf8.decoder).join();
        final data = jsonDecode(body);
        setState(() {
          _ejecuciones = data['workflow_runs'] ?? [];
          _mensaje = _ejecuciones.isEmpty ? 'No hay compilaciones aún' : '';
        });
      } else {
        setState(() => _mensaje = 'Error (${res.statusCode}): Verifica el nombre del repositorio');
      }
    } catch (e) {
      setState(() => _mensaje = 'Error de red: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Monitor de Compilaciones'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _cargando ? null : _consultarCompilaciones,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _repoCtrl,
              decoration: InputDecoration(
                labelText: 'Repositorio (usuario/repo)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: _consultarCompilaciones,
                ),
              ),
            ),
            const SizedBox(height: 12),
            if (_cargando) const LinearProgressIndicator(),
            if (_mensaje.isNotEmpty)
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(_mensaje, textAlign: TextAlign.center),
              ),
            Expanded(
              child: ListView.builder(
                itemCount: _ejecuciones.length,
                itemBuilder: (context, i) {
                  final run = _ejecuciones[i];
                  final estado = run['status'];
                  final conclusion = run['conclusion'];

                  IconData icono = Icons.hourglass_top;
                  Color color = Colors.orange;
                  String textoEstado = 'Compilando...';

                  if (estado == 'completed') {
                    if (conclusion == 'success') {
                      icono = Icons.check_circle;
                      color = Colors.green;
                      textoEstado = 'APK Listo (Éxito)';
                    } else {
                      icono = Icons.cancel;
                      color = Colors.red;
                      textoEstado = 'Falló ($conclusion)';
                    }
                  }

                  return Card(
                    child: ListTile(
                      leading: Icon(icono, color: color, size: 32),
                      title: Text(run['display_title'] ?? 'Compilación'),
                      subtitle: Text('$textoEstado • ${run['created_at'].toString().substring(0, 16)}'),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
