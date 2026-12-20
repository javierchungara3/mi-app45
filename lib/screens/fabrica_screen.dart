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
  final _tituloAppCtrl = TextEditingController(text: 'Mi Plataforma');
  String _plantilla = 'Red Social Ligera (Feed + Likes)';
  String _estado = 'Escribe el nombre de un repositorio vacío en tu GitHub';
  bool _creando = false;

  String _obtenerCodigoPlantilla(String titulo) {
    if (_plantilla.contains('Red Social')) {
      return '''import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue), home: FeedSocial()));
class FeedSocial extends StatefulWidget { @override State<FeedSocial> createState() => _FeedSocialState(); }
class _FeedSocialState extends State<FeedSocial> {
  final List<Map<String, dynamic>> posts = [{'user': 'Ana Dev', 'txt': '¡Bienvenidos a $titulo! App ultra ligera.', 'likes': 12}, {'user': 'Carlos Tech', 'txt': 'Probando la fluidez sin atascos.', 'likes': 8}];
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$titulo')),
      body: ListView.builder(itemCount: posts.length, itemBuilder: (_, i) => Card(margin: EdgeInsets.all(8), child: ListTile(leading: CircleAvatar(child: Text(posts[i]['user'][0])), title: Text(posts[i]['user'], style: TextStyle(fontWeight: FontWeight.bold)), subtitle: Text(posts[i]['txt']), trailing: IconButton(icon: Icon(Icons.favorite, color: Colors.red), onPressed: () => setState(() => posts[i]['likes']++))))),
    );
  }
}''';
    } else if (_plantilla.contains('Tienda')) {
      return '''import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.green), home: TiendaApp()));
class TiendaApp extends StatelessWidget {
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$titulo - Tienda')),
      body: GridView.builder(padding: EdgeInsets.all(10), gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 2, crossAxisSpacing: 10, mainAxisSpacing: 10), itemCount: 6, itemBuilder: (_, i) => Card(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.shopping_bag, size: 40, color: Colors.green), Text('Artículo \${i+1}'), ElevatedButton(onPressed: () {}, child: Text('Comprar'))]))),
    );
  }
}''';
    } else {
      return '''import 'package:flutter/material.dart';
void main() => runApp(MaterialApp(debugShowCheckedModeBanner: false, theme: ThemeData.dark(useMaterial3: true), home: ChatApp()));
class ChatApp extends StatefulWidget { @override State<ChatApp> createState() => _ChatAppState(); }
class _ChatAppState extends State<ChatApp> {
  final msgs = ['Hola, ¿cómo estás?', '¡Todo súper rápido en $titulo!'];
  final ctrl = TextEditingController();
  @override Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$titulo - Chat')),
      body: Column(children: [
        Expanded(child: ListView.builder(itemCount: msgs.length, itemBuilder: (_, i) => ListTile(title: Card(child: Padding(padding: EdgeInsets.all(10), child: Text(msgs[i])))))),
        Padding(padding: EdgeInsets.all(8), child: Row(children: [Expanded(child: TextField(controller: ctrl, decoration: InputDecoration(hintText: 'Mensaje...'))), IconButton(icon: Icon(Icons.send), onPressed: () { if(ctrl.text.isNotEmpty) setState(() { msgs.add(ctrl.text); ctrl.clear(); }); })]))
      ]),
    );
  }
}''';
    }
  }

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
      _estado = 'Fabricando arquitectura ligera en la nube...';
    });

    final archivos = {
      'pubspec.yaml': '''name: app_ligera
description: Creada con Flutter Studio.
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
      'lib/main.dart': _obtenerCodigoPlantilla(_tituloAppCtrl.text.trim()),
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
      const apiHost = 'api.' 'github.com';
      for (var entry in archivos.entries) {
        final uri = Uri.https(apiHost, '/repos/$repo/contents/${entry.key}');
        final req = await client.putUrl(uri);
        req.headers.set('Authorization', 'token $token');
        req.headers.set('User-Agent', 'FlutterDevStudio');
        req.headers.set('Content-Type', 'application/json');
        req.write(jsonEncode({
          'message': 'Generar ${entry.key} desde Flutter Studio',
          'content': base64Encode(utf8.encode(entry.value)),
        }));
        final res = await req.close();
        if (res.statusCode != 201 && res.statusCode != 200) {
          throw Exception('Error en ${entry.key} (${res.statusCode})');
        }
      }
      setState(() => _estado = '¡Plataforma fabricada! GitHub ya está compilando el APK en $repo');
    } catch (e) {
      setState(() => _estado = 'Error: Verifica que el repositorio exista y esté vacío. ($e)');
    } finally {
      setState(() => _creando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Fábrica de Apps Ligeras')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _repoCtrl,
              decoration: const InputDecoration(
                labelText: 'Repo nuevo en GitHub (ej. javierchungara3/mi-red-social)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _tituloAppCtrl,
              decoration: const InputDecoration(
                labelText: 'Nombre de tu Plataforma / App',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            DropdownButtonFormField<String>(
              value: _plantilla,
              decoration: const InputDecoration(labelText: 'Tipo de Plataforma Ligera', border: OutlineInputBorder()),
              items: [
                'Red Social Ligera (Feed + Likes)',
                'Tienda Online / E-Commerce Ligero',
                'Mensajería / Chat Instantáneo',
              ].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(),
              onChanged: (v) => setState(() => _plantilla = v!),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: _creando ? null : _fabricarProyecto,
              icon: const Icon(Icons.rocket_launch),
              label: Text(_creando ? 'Fabricando Plataforma...' : 'Fabricar App y Compilar APK'),
            ),
            const SizedBox(height: 16),
            Text(_estado, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
      ),
    );
  }
}
