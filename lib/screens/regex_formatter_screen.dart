import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class RegexFormatterScreen extends StatefulWidget {
  const RegexFormatterScreen({super.key});

  @override
  State<RegexFormatterScreen> createState() => _RegexFormatterScreenState();
}

class _RegexFormatterScreenState extends State<RegexFormatterScreen> {
  final _patronCtrl = TextEditingController(text: r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
  final _pruebaCtrl = TextEditingController(text: 'desarrollador@flutterstudio.com');
  String _resultadoRegex = 'Toca "Probar Patrón" para validar el texto';

  final _codigoSucioCtrl = TextEditingController();

  void _probarRegex() {
    try {
      final reg = RegExp(_patronCtrl.text);
      final coincide = reg.hasMatch(_pruebaCtrl.text);
      setState(() {
        _resultadoRegex = coincide
            ? '✅ COINCIDE: El texto cumple con el patrón.'
            : '❌ NO COINCIDE: El texto no cumple con la regla.';
      });
    } catch (e) {
      setState(() => _resultadoRegex = '⚠️ Error en la expresión regular: $e');
    }
  }

  void _formatearCodigo() {
    final limpio = _codigoSucioCtrl.text
        .replaceAll(';', ';\n')
        .replaceAll('{', ' {\n  ')
        .replaceAll('}', '\n}\n')
        .replaceAll(RegExp(r'\n\s*\n'), '\n');
    setState(() {
      _codigoSucioCtrl.text = limpio.trim();
    });
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Regex & Formateador'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.rule), text: 'Probador Regex'),
              Tab(icon: Icon(Icons.format_align_left), text: 'Formateador'),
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
                  Wrap(
                    spacing: 6,
                    children: [
                      ActionChip(
                        label: const Text('Email'),
                        onPressed: () => setState(() => _patronCtrl.text = r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$'),
                      ),
                      ActionChip(
                        label: const Text('Solo Números'),
                        onPressed: () => setState(() => _patronCtrl.text = r'^[0-9]+$'),
                      ),
                      ActionChip(
                        label: const Text('URL Web'),
                        onPressed: () => setState(() => _patronCtrl.text = r'^https?:\/\/[\w\-]+(\.[\w\-]+)+[/#?]?.*$'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _patronCtrl,
                    style: const TextStyle(fontFamily: 'monospace'),
                    decoration: const InputDecoration(labelText: 'Expresión Regular (Regex)', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _pruebaCtrl,
                    decoration: const InputDecoration(labelText: 'Texto a validar', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: _probarRegex,
                    icon: const Icon(Icons.check_circle),
                    label: const Text('Probar Patrón'),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                    child: Text(_resultadoRegex, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _codigoSucioCtrl,
                      maxLines: null,
                      expands: true,
                      style: const TextStyle(fontFamily: 'monospace', fontSize: 13),
                      decoration: const InputDecoration(
                        hintText: 'Pega aquí código en una sola línea para ordenarlo...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: _formatearCodigo,
                          icon: const Icon(Icons.auto_fix_normal),
                          label: const Text('Ordenar Código'),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _codigoSucioCtrl.text));
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Código ordenado copiado')),
                          );
                        },
                        icon: const Icon(Icons.copy),
                      ),
                    ],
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
