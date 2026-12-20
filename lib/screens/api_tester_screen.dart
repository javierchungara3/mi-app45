import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ApiTesterScreen extends StatefulWidget {
  const ApiTesterScreen({super.key});

  @override
  State<ApiTesterScreen> createState() => _ApiTesterScreenState();
}

class _ApiTesterScreenState extends State<ApiTesterScreen> {
  final _urlCtrl = TextEditingController(text: 'https://typicode.com');
  final _bodyCtrl = TextEditingController();
  String _metodo = 'GET';
  String _respuesta = 'Toca "Enviar Petición" para probar una API o URL';
  int? _statusCode;
  bool _cargando = false;

  Future<void> _enviarPeticion() async {
    final urlTexto = _urlCtrl.text.trim();
    if (urlTexto.isEmpty) return;

    setState(() {
      _cargando = true;
      _respuesta = 'Conectando...';
      _statusCode = null;
    });

    try {
      final client = HttpClient();
      final uri = Uri.parse(urlTexto);
      final req = _metodo == 'POST' ? await client.postUrl(uri) : await client.getUrl(uri);
      req.headers.set('User-Agent', 'FlutterStudio-APITester');
      req.headers.set('Content-Type', 'application/json');

      if (_metodo == 'POST' && _bodyCtrl.text.trim().isNotEmpty) {
        req.write(_bodyCtrl.text);
      }

      final res = await req.close();
      final rawBody = await res.transform(utf8.decoder).join();

      String formateado = rawBody;
      try {
        final jsonObj = jsonDecode(rawBody);
        formateado = const JsonEncoder.withIndent('  ').convert(jsonObj);
      } catch (_) {}

      setState(() {
        _statusCode = res.statusCode;
        _respuesta = formateado;
      });
    } catch (e) {
      setState(() => _respuesta = 'Error: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Probador de APIs / JSON'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Copiar respuesta',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _respuesta));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Respuesta copiada')),
              );
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                DropdownButton<String>(
                  value: _metodo,
                  items: ['GET', 'POST'].map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
                  onChanged: (v) => setState(() => _metodo = v!),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _urlCtrl,
                    decoration: const InputDecoration(
                      labelText: 'URL de la API',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                ),
              ],
            ),
            if (_metodo == 'POST') ...[
              const SizedBox(height: 8),
              TextField(
                controller: _bodyCtrl,
                maxLines: 3,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                decoration: const InputDecoration(
                  labelText: 'Cuerpo JSON (opcional)',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _cargando ? null : _enviarPeticion,
              icon: const Icon(Icons.send),
              label: Text(_cargando ? 'Enviando...' : 'Enviar Petición'),
            ),
            const SizedBox(height: 10),
            if (_statusCode != null)
              Text(
                'Estado HTTP: $_statusCode',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: _statusCode! >= 200 && _statusCode! < 300 ? Colors.green : Colors.red,
                ),
              ),
            const SizedBox(height: 6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _respuesta,
                    style: const TextStyle(color: Colors.lightGreenAccent, fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
