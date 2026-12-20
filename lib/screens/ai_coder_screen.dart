import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AiCoderScreen extends StatefulWidget {
  const AiCoderScreen({super.key});

  @override
  State<AiCoderScreen> createState() => _AiCoderScreenState();
}

class _AiCoderScreenState extends State<AiCoderScreen> {
  final _apiKeyCtrl = TextEditingController();
  final _promptCtrl = TextEditingController();
  String _codigoGenerado = '// Aquí aparecerá el código Dart/Flutter generado por la IA...';
  bool _cargando = false;

  @override
  void initState() {
    super.initState();
    _cargarKey();
  }

  Future<void> _cargarKey() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _apiKeyCtrl.text = prefs.getString('gemini_api_key') ?? '';
    });
  }

  Future<void> _generarCodigo() async {
    final key = _apiKeyCtrl.text.trim();
    final prompt = _promptCtrl.text.trim();
    if (key.isEmpty || prompt.isEmpty) {
      setState(() => _codigoGenerado = '// Ingresa tu Gemini API Key y describe qué pantalla quieres crear.');
      return;
    }

    setState(() {
      _cargando = true;
      _codigoGenerado = '// Generando código Flutter...';
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('gemini_api_key', key);

    try {
      final client = HttpClient();
      final uri = Uri.https(
        'https://googleapis.com',
        '/v1beta/models/gemini-2.0-flash:generateContent',
        {'key': key},
      );

      final req = await client.postUrl(uri);
      req.headers.set('Content-Type', 'application/json');
      req.write(jsonEncode({
        'contents': [
          {
            'parts': [
              {
                'text': 'Actúa como un experto en Flutter. Responde ÚNICAMENTE con código Dart limpio y funcional sin bloques markdown ni explicaciones para: $prompt'
              }
            ]
          }
        ]
      }));

      final res = await req.close();
      final body = await res.transform(utf8.decoder).join();

      if (res.statusCode == 200) {
        final data = jsonDecode(body);
        String texto = data['candidates'][0]['content']['parts'][0]['text'] ?? '';
        texto = texto.replaceAll('```dart', '').replaceAll('```', '').trim();
        setState(() => _codigoGenerado = texto);
      } else {
        setState(() => _codigoGenerado = '// Error (${res.statusCode}): Verifica tu API Key.');
      }
    } catch (e) {
      setState(() => _codigoGenerado = '// Error de red: $e');
    } finally {
      setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente IA Flutter'),
        actions: [
          IconButton(
            icon: const Icon(Icons.copy),
            tooltip: 'Copiar código',
            onPressed: () {
              Clipboard.setData(ClipboardData(text: _codigoGenerado));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Código IA copiado al portapapeles')),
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
            TextField(
              controller: _apiKeyCtrl,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Gemini API Key (AIza...)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _promptCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Describe tu pantalla o widget (ej. Calculadora moderna)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 8),
            ElevatedButton.icon(
              onPressed: _cargando ? null : _generarCodigo,
              icon: const Icon(Icons.auto_awesome),
              label: Text(_cargando ? 'Programando...' : 'Generar Código con IA'),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    _codigoGenerado,
                    style: const TextStyle(color: Colors.cyanAccent, fontFamily: 'monospace', fontSize: 12),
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
