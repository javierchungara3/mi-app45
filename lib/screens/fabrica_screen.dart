import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class FabricaScreen extends StatefulWidget {
  const FabricaScreen({super.key});

  @override
  State<FabricaScreen> createState() => _FabricaScreenState();
}

class _FabricaScreenState extends State<FabricaScreen> {
  final _repoCtrl = TextEditingController();
  final _tituloAppCtrl = TextEditingController(text: 'Mi Nueva App');
  String _plantilla = 'App Básica con Botón';
  String _estado = 'Escribe el nombre de un repositorio vacío en tu GitHub';
  bool _creando = false;

  Future<void> _fabricarProyecto() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('gh_token') ?? '';
    final repo = _repoCtrl.text.trim();

    if (token.isEmpty || repo.isEmpty) {
      setState(() => _estado = 'Guarda primero tu Token en "Subir a GitHub" y escribe usuario/repo');
      return;
    }

    setState(() {
      _creando = true;
      _estado = 'Fabricando estructura Flutter en la nube...';
    });

    final codigoMain = _plantilla == 'App Básica con Botón'
        ? '''import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(home: Scaffold(appBar: AppBar(title: Text('${_tituloAppCtrl.text}')), body: Center(child: ElevatedButton(onPressed: () {}, child: Text('¡Hola Mundo!'))))));'''
        : '''import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(theme: ThemeData.dark(), home: Scaffold(appBar: AppBar(title: Text('${_tituloAppCtrl.text}')), body: ListView.builder(itemCount: 10, itemBuilder: (_, i) => ListTile(leading: Icon(Icons.star), title: Text('Elemento \${i + 1}'))))));''';

    final archivos = {
      'pubspec.yaml': '''name: app_generada
description: Creada con Flutter Dev Studio.
publish_to: 'none'
version: 1.0.0+1
environment:
  sdk: '>=3.0.0 <4.0.0'
dependencies:
  flutter:
    sdk: flutter
flutter:
  uses-material-design: true
''',
      'lib/main.dart': codigoMain,
      '.github/workflows/build_apk.yml': '''name: Compilar APK
on: [push]
jobs:
  build:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.27.0'
      - run: flutter create . --platforms=android
      - run: flutter build apk --release
      - uses: actions/upload-artifact@v4
        with:
          name: app-release-apk
          path: build/app/outputs/flutter-apk/app-release.apk
'''
    };

    try {
      final client = HttpClient();
      const host = 'https://github.com';
      for (var entry in archivos.entries) {
        final uri = Uri.https('https://github.com', '/repos/$repo/contents/${entry.key}');
        final req = await client.putUrl(uri);
        req.headers.set('Authorization', 'token $token');
        req.headers.set('User-Agent', 'FlutterDevStudio');
        req.headers.set('Content-Type', 'application/json');
        req.write(jsonEncode({
          'message': 'Generar ${entry.key} desde Flutter Dev Studio',
          'content': base64Encode(utf8.encode(entry.value)),
        }));
        final res = await req.close();
        if (res.statusCode != 201 && res.statusCode != 200) {
          throw Exception('Error en ${entry.key} (${res.statusCode})');
        }
      }
      setState(() => _estado = '¡App fabricada! GitHub ya está compilando el APK en $repo');
    } catch (e) {
      setState(() => _estado = 'Error: Asegúrate de que el repositorio exista y esté vacío. ($e)');
    } finally {
      setState(() => _creando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fábrica de Apps (1-Clic)')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _repoCtrl,
              decoration: const InputDecoration(
                labelText: 'Repo nuevo en GitHub (ej. javierchungara3/app-nueva)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tituloAppCtrl,
              decoration: const InputDecoration(
                labelText: 'Título de la nueva aplicación',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _plantilla,
              decoration: const InputDecoration(labelText: 'Plantilla inicial', border: OutlineInputBorder()),
              items: ['App Básica con Botón', 'App Oscura con Lista']
                  .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                  .toList(),
              onChanged: (v) => setState(() => _plantilla = v!),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _creando ? null : _fabricarProyecto,
              icon: const Icon(Icons.auto_fix_high),
              label: Text(_creando ? 'Fabricando...' : 'Crear Proyecto Completo en GitHub'),
            ),
            const SizedBox(height: 16),
            Text(_estado, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
