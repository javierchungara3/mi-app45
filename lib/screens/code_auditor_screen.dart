import 'package:flutter/material.dart';

class CodeAuditorScreen extends StatefulWidget {
  const CodeAuditorScreen({super.key});

  @override
  State<CodeAuditorScreen> createState() => _CodeAuditorScreenState();
}

class _CodeAuditorScreenState extends State<CodeAuditorScreen> {
  final _codigoCtrl = TextEditingController();
  List<Map<String, String>> _diagnosticos = [];
  int _puntajeFluidez = 100;

  void _auditarCodigo() {
    final code = _codigoCtrl.text;
    if (code.trim().isEmpty) return;

    final List<Map<String, String>> hallazgos = [];
    int puntos = 100;

    // 1. Verificar balance de llaves y paréntesis
    final llavesAbiertas = '{'.allMatches(code).length;
    final llavesCerradas = '}'.allMatches(code).length;
    if (llavesAbiertas != llavesCerradas) {
      hallazgos.add({
        'tipo': 'ERROR',
        'msg': 'Llaves desbalanceadas: $llavesAbiertas abiertas vs $llavesCerradas cerradas.',
      });
      puntos -= 35;
    }

    // 2. Detectar listas pesadas que atascan la UI
    if (code.contains('Column(') && code.contains('SingleChildScrollView') && code.contains('for (')) {
      hallazgos.add({
        'tipo': 'RENDIMIENTO',
        'msg': 'Usa ListView.builder en lugar de Column + SingleChildScrollView para evitar atascos en listas largas.',
      });
      puntos -= 20;
    }

    // 3. Verificar uso de const para ahorrar memoria RAM
    if (!code.contains('const ')) {
      hallazgos.add({
        'tipo': 'MEMORIA',
        'msg': 'Agrega "const" en widgets estáticos (Text, Icon, SizedBox) para reducir el consumo de RAM.',
      });
      puntos -= 15;
    }

    // 4. Verificar controladores sin dispose
    if (code.contains('TextEditingController') && !code.contains('dispose()')) {
      hallazgos.add({
        'tipo': 'FUGA RAM',
        'msg': 'Detectado TextEditingController sin método dispose(). Libera memoria al cerrar la pantalla.',
      });
      puntos -= 15;
    }

    if (hallazgos.isEmpty) {
      hallazgos.add({
        'tipo': 'ÓPTIMO',
        'msg': '¡Código limpio, ligero y libre de cuellos de botella!',
      });
    }

    setState(() {
      _diagnosticos = hallazgos;
      _puntajeFluidez = puntos.clamp(0, 100);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Auditor de Fluidez y Código')),
      body: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _codigoCtrl,
              maxLines: 6,
              style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              decoration: const InputDecoration(
                labelText: 'Pega tu código Dart/Flutter para analizar rendimiento',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: _auditarCodigo,
              icon: const Icon(Icons.speed),
              label: const Text('Analizar Rendimiento y Sintaxis'),
            ),
            const SizedBox(height: 12),
            if (_diagnosticos.isNotEmpty) ...[
              Card(
                color: _puntajeFluidez >= 80 ? Colors.green.shade900 : Colors.orange.shade900,
                child: Padding(
                  padding: const EdgeInsets.all(12.0),
                  child: Text(
                    'Índice de Fluidez: $_puntajeFluidez / 100',
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.builder(
                  itemCount: _diagnosticos.length,
                  itemBuilder: (context, i) {
                    final d = _diagnosticos[i];
                    final esError = d['tipo'] == 'ERROR' || d['tipo'] == 'FUGA RAM';
                    return Card(
                      child: ListTile(
                        leading: Icon(
                          esError ? Icons.error : Icons.check_circle,
                          color: esError ? Colors.redAccent : Colors.greenAccent,
                        ),
                        title: Text(d['tipo']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                        subtitle: Text(d['msg']!),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
