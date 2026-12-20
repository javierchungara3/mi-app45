import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ReleaseManagerScreen extends StatefulWidget {
  const ReleaseManagerScreen({super.key});

  @override
  State<ReleaseManagerScreen> createState() => _ReleaseManagerScreenState();
}

class _ReleaseManagerScreenState extends State<ReleaseManagerScreen> {
  final _nombreAppCtrl = TextEditingController(text: 'Mi App Creada en Flutter Studio');
  final _descAppCtrl = TextEditingController(text: 'Aplicación móvil ligera y rápida desarrollada desde Android.');
  String _estadoExportacion = 'Exporta el último código de tu Editor a un archivo real en tu celular';

  Future<void> _exportarArchivoLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final codigo = prefs.getString('ultimo_codigo') ?? '<h1>Hola Mundo desde Flutter Studio</h1>';
      final dir = Directory('/storage/emulated/0/Download');

      if (await dir.exists()) {
        final nombreLimpio = _nombreAppCtrl.text.trim().replaceAll(' ', '_').toLowerCase();
        final archivo = File('${dir.path}/$nombreLimpio.html');
        await archivo.writeAsString(codigo);
        setState(() => _estadoExportacion = '✅ Guardado en Descargas:\n${archivo.path}');
      } else {
        Clipboard.setData(ClipboardData(text: codigo));
        setState(() => _estadoExportacion = '📋 Código completo copiado al portapapeles listo para compartir.');
      }
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();
      final codigo = prefs.getString('ultimo_codigo') ?? '';
      Clipboard.setData(ClipboardData(text: codigo));
      setState(() => _estadoExportacion = '📋 Código copiado al portapapeles (Android restringió acceso directo a Descargas).');
    }
  }

  String _generarReadme() {
    return '''# 📱 ${_nombreAppCtrl.text.trim()}

${_descAppCtrl.text.trim()}

## 🚀 Características
- Interfaz fluida y ligera (Material Design 3).
- Optimizada para dispositivos móviles Android.
- Compilación automatizada en la nube.

## 📥 Instalación
1. Ve a la pestaña **Actions** o **Releases** de este repositorio.
2. Descarga el archivo `app-release.apk`.
3. Instala en tu dispositivo Android y disfruta.

---
*Creado con Flutter Studio Móvil*''';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Exportar & Publicar App'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.outbox), text: 'Exportar Archivo'),
              Tab(icon: Icon(Icons.description), text: 'Ficha / README'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nombreAppCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre del archivo / proyecto',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _exportarArchivoLocal,
                    icon: const Icon(Icons.save_alt),
                    label: const Text('Exportar Proyecto al Exterior'),
                    style: ElevatedButton.styleFrom(padding: const EdgeInsets.all(14)),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Text(_estadoExportacion, textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _nombreAppCtrl,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Título de la App', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _descAppCtrl,
                    maxLines: 2,
                    onChanged: (_) => setState(() {}),
                    decoration: const InputDecoration(labelText: 'Descripción corta', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                    child: SelectableText(
                      _generarReadme(),
                      style: const TextStyle(color: Colors.white, fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _generarReadme()));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('README.md copiado al portapapeles')),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar README.md para GitHub'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
