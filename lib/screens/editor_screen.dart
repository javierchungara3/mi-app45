import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class EditorScreen extends StatefulWidget {
  const EditorScreen({super.key});

  @override
  State<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends State<EditorScreen> {
  final TextEditingController _codigoCtrl = TextEditingController(
    text: '''<!DOCTYPE html>
<html>
<body style="font-family:sans-serif; text-align:center; padding:30px; background:#f0f4f8;">
  <h2 style="color:#1565c0;">¡Hola Desarrollador!</h2>
  <p>Edita este código y presiona Ejecutar.</p>
  <button onclick="alert('¡App funcionando!')" style="padding:12px 24px; background:#1565c0; color:white; border:none; border-radius:8px;">
    Probar Botón
  </button>
</body>
</html>''',
  );

  late final WebViewController _webController;
  bool _verVistaPrevia = false;

  @override
  void initState() {
    super.initState();
    _webController = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..loadHtmlString(_codigoCtrl.text);
    _cargarCodigoGuardado();
  }

  Future<void> _cargarCodigoGuardado() async {
    final prefs = await SharedPreferences.getInstance();
    final guardado = prefs.getString('ultimo_codigo');
    if (guardado != null && guardado.isNotEmpty) {
      setState(() {
        _codigoCtrl.text = guardado;
        _webController.loadHtmlString(guardado);
      });
    }
  }

  Future<void> _guardarYEjecutar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('ultimo_codigo', _codigoCtrl.text);
    _webController.loadHtmlString(_codigoCtrl.text);
    setState(() {
      _verVistaPrevia = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_verVistaPrevia ? 'Vista Previa App' : 'Editor de Código'),
        actions: [
          IconButton(
            icon: Icon(_verVistaPrevia ? Icons.code : Icons.play_arrow),
            tooltip: _verVistaPrevia ? 'Volver al Código' : 'Ejecutar App',
            onPressed: () {
              if (_verVistaPrevia) {
                setState(() => _verVistaPrevia = false);
              } else {
                _guardarYEjecutar();
              }
            },
          ),
        ],
      ),
      body: _verVistaPrevia
          ? WebViewWidget(controller: _webController)
          : Padding(
              padding: const EdgeInsets.all(12.0),
              child: TextField(
                controller: _codigoCtrl,
                maxLines: null,
                expands: true,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                decoration: const InputDecoration(
                  border: OutlineInputBorder(),
                  hintText: 'Escribe tu código aquí...',
                ),
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _guardarYEjecutar,
        icon: const Icon(Icons.play_circle_fill),
        label: Text(_verVistaPrevia ? 'Actualizar' : 'Guardar y Ejecutar'),
      ),
    );
  }
}
