import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GithubScreen extends StatefulWidget {
  const GithubScreen({super.key});

  @override
  State<GithubScreen> createState() => _GithubScreenState();
}

class _GithubScreenState extends State<GithubScreen> {
  final _tokenCtrl = TextEditingController();
  final _repoCtrl = TextEditingController(text: 'javierchungara3/mi-app45');
  final _rutaCtrl = TextEditingController(text: 'lib/nuevo_modulo.dart');
  final _codigoCtrl = TextEditingController();
  String _estado = 'Listo para publicar directo en GitHub';
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _cargarToken();
  }

  Future<void> _cargarToken() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _tokenCtrl.text = prefs.getString('gh_token') ?? '';
    });
  }

  Future<void> _subirArchivo() async {
    if (_tokenCtrl.text.isEmpty || _repoCtrl.text.isEmpty || _rutaCtrl.text.isEmpty) {
      setState(() => _estado = 'Completa Token, Repositorio y Ruta');
      return;
    }

    setState(() {
      _cargando = true;
      _estado = 'Conectando con GitHub...';
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gh_token', _tokenCtrl.text.trim());

    try {
      final client = HttpClient();
      const apiHost = 'https://github.com';
      final uri = Uri.https('https://github.com', '/repos/${_repoCtrl.text.trim()}/contents/${_rutaCtrl.text.trim()}');

      String? sha;
      final getReq = await client.getUrl(uri);
      getReq.headers.set('Authorization', 'token ${_tokenCtrl.text.trim()}');
      getReq.headers.set('User-Agent', 'FlutterDevStudio');
      final getRes = await getReq.close();
      if (getRes.statusCode == 200) {
        final body = await getRes.transform(utf8.decoder).join();
        sha = jsonDecode(body)['sha'];
      }

      final putReq = await client.putUrl(uri);
      putReq.headers.set('Authorization', 'token ${_tokenCtrl.text.trim()}');
      putReq.headers.set('User-Agent', 'FlutterDevStudio');
      putReq.headers.set('Content-Type', 'application/json');

      final payload = <String, dynamic>{
        'message': 'Subido desde Flutter Dev Studio App',
        'content': base64Encode(utf8.encode(_codigoCtrl.text)),
      };
      if (sha != null) payload['sha'] = sha;

      putReq.write(jsonEncode(payload));
      final putRes = await putReq.close();

      if (putRes.statusCode == 200 || putRes.statusCode == 201) {
        setState(() => _estado = '¡Éxito! Archivo subido y compilación iniciada.');
      } else {
        setState(() => _estado = 'Error (${putRes.statusCode}): Revisa el token o ruta.');
      }
    } catch (e) {
      setState(() => _estado = 'Error de conexión: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publicador GitHub API')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _tokenCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Personal Access Token (ghp_...)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _repoCtrl,
              decoration: const InputDecoration(
                labelText: 'Usuario/Repositorio',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _rutaCtrl,
              decoration: const InputDecoration(
                labelText: 'Ruta en el repo (ej. lib/screens/test.dart)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: _codigoCtrl,
              maxLines: 6,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
              decoration: const InputDecoration(
                labelText: 'Código a subir',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 14),
            ElevatedButton.icon(
              onPressed: _cargando ? null : _subirArchivo,
              icon: const Icon(Icons.cloud_upload),
              label: Text(_cargando ? 'Subiendo...' : 'Subir y Compilar APK'),
            ),
            const SizedBox(height: 12),
            Text(_estado, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
