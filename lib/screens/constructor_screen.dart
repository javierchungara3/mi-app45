import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ConstructorScreen extends StatefulWidget {
  const ConstructorScreen({super.key});

  @override
  State<ConstructorScreen> createState() => _ConstructorScreenState();
}

class _ConstructorScreenState extends State<ConstructorScreen> {
  final List<Map<String, String>> _elementos = [];
  final TextEditingController _textoCtrl = TextEditingController();

  void _agregarElemento(String tipo) {
    final etiqueta = _textoCtrl.text.trim().isEmpty ? 'Elemento $tipo' : _textoCtrl.text.trim();
    setState(() {
      _elementos.add({'tipo': tipo, 'texto': etiqueta});
      _textoCtrl.clear();
    });
  }

  String _generarCodigoDart() {
    final buffer = StringBuffer();
    buffer.writeln('Column(');
    buffer.writeln('  children: [');
    for (var el in _elementos) {
      if (el['tipo'] == 'titulo') {
        buffer.writeln("    Text('${el['texto']}', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),");
      } else if (el['tipo'] == 'boton') {
        buffer.writeln("    ElevatedButton(onPressed: () {}, child: Text('${el['texto']}')),");
      } else if (el['tipo'] == 'input') {
        buffer.writeln("    TextField(decoration: InputDecoration(labelText: '${el['texto']}', border: OutlineInputBorder())),");
      }
      buffer.writeln('    SizedBox(height: 12),');
    }
    buffer.writeln('  ],');
    buffer.writeln(')');
    return buffer.toString();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Constructor Visual UI'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_sweep),
            tooltip: 'Limpiar lienzo',
            onPressed: () => setState(() => _elementos.clear()),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              controller: _textoCtrl,
              decoration: const InputDecoration(
                labelText: 'Texto del nuevo elemento (ej. Enviar)',
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton.icon(
                  onPressed: () => _agregarElemento('titulo'),
                  icon: const Icon(Icons.title, size: 18),
                  label: const Text('Título'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _agregarElemento('boton'),
                  icon: const Icon(Icons.smart_button, size: 18),
                  label: const Text('Botón'),
                ),
                ElevatedButton.icon(
                  onPressed: () => _agregarElemento('input'),
                  icon: const Icon(Icons.input, size: 18),
                  label: const Text('Campo'),
                ),
              ],
            ),
            const Divider(height: 20),
            const Text('Vista Previa Real:', style: TextStyle(fontWeight: FontWeight.bold)),
            Expanded(
              flex: 2,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.blue.shade200),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: _elementos.isEmpty
                    ? const Center(child: Text('Agrega componentes arriba para diseñar tu pantalla'))
                    : ListView.separated(
                        itemCount: _elementos.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 10),
                        itemBuilder: (context, i) {
                          final el = _elementos[i];
                          if (el['tipo'] == 'titulo') {
                            return Text(el['texto']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold));
                          } else if (el['tipo'] == 'boton') {
                            return ElevatedButton(onPressed: () {}, child: Text(el['texto']!));
                          } else {
                            return TextField(
                              decoration: InputDecoration(labelText: el['texto'], border: const OutlineInputBorder()),
                            );
                          }
                        },
                      ),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Código Flutter generado:', style: TextStyle(fontWeight: FontWeight.bold)),
                TextButton.icon(
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: _generarCodigoDart()));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Código UI copiado')),
                    );
                  },
                  icon: const Icon(Icons.copy, size: 16),
                  label: const Text('Copiar'),
                ),
              ],
            ),
            Expanded(
              flex: 1,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                child: SingleChildScrollView(
                  child: Text(
                    _generarCodigoDart(),
                    style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 12),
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
