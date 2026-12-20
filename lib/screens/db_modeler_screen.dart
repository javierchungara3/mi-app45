import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DbModelerScreen extends StatefulWidget {
  const DbModelerScreen({super.key});

  @override
  State<DbModelerScreen> createState() => _DbModelerScreenState();
}

class _DbModelerScreenState extends State<DbModelerScreen> {
  final _claseCtrl = TextEditingController(text: 'Producto');
  final _jsonCtrl = TextEditingController(
    text: '{\n  "id": 1,\n  "nombre": "Laptop Pro",\n  "precio": 1250.50,\n  "disponible": true\n}',
  );
  String _claseDartGenerada = '// Toca "Generar Clase Dart" para convertir tu JSON';

  // Estado para Diseñador SQL
  final _tablaCtrl = TextEditingController(text: 'productos');
  final _columnaCtrl = TextEditingController();
  String _tipoColumna = 'TEXT';
  final List<Map<String, String>> _columnas = [
    {'nombre': 'id', 'tipo': 'INTEGER PRIMARY KEY AUTOINCREMENT'},
  ];

  void _generarClaseDart() {
    try {
      final Map<String, dynamic> mapa = jsonDecode(_jsonCtrl.text);
      final nombreClase = _claseCtrl.text.trim().isEmpty ? 'Modelo' : _claseCtrl.text.trim();
      final sb = StringBuffer();

      sb.writeln('class $nombreClase {');
      mapa.forEach((key, val) {
        String tipo = 'dynamic';
        if (val is int) tipo = 'int';
        if (val is double) tipo = 'double';
        if (val is bool) tipo = 'bool';
        if (val is String) tipo = 'String';
        sb.writeln('  final $tipo? $key;');
      });

      sb.writeln('\n  $nombreClase({');
      mapa.forEach((key, _) => sb.writeln('    this.$key,'));
      sb.writeln('  });\n');

      sb.writeln('  factory $nombreClase.fromJson(Map<String, dynamic> json) {');
      sb.writeln('    return $nombreClase(');
      mapa.forEach((key, _) => sb.writeln("      $key: json['$key'],"));
      sb.writeln('    );');
      sb.writeln('  }');
      sb.writeln('}');

      setState(() => _claseDartGenerada = sb.toString());
    } catch (e) {
      setState(() => _claseDartGenerada = '// Error: El texto ingresado no es un JSON válido.\n// Detalle: $e');
    }
  }

  String _generarSql() {
    final tabla = _tablaCtrl.text.trim().isEmpty ? 'mi_tabla' : _tablaCtrl.text.trim();
    final defs = _columnas.map((c) => '  ${c['nombre']} ${c['tipo']}').join(',\n');
    return 'CREATE TABLE IF NOT EXISTS $tabla (\n$defs\n);';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Modelador Datos & SQL'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.data_object), text: 'JSON a Dart'),
              Tab(icon: Icon(Icons.table_chart), text: 'Tabla SQL'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _claseCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre de la Clase Dart', border: OutlineInputBorder(), isDense: true),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _jsonCtrl,
                    maxLines: 5,
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                    decoration: const InputDecoration(labelText: 'Pega aquí tu JSON', border: OutlineInputBorder()),
                  ),
                  const SizedBox(height: 8),
                  ElevatedButton.icon(
                    onPressed: _generarClaseDart,
                    icon: const Icon(Icons.transform),
                    label: const Text('Generar Clase Dart'),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                    child: SelectableText(
                      _claseDartGenerada,
                      style: const TextStyle(color: Colors.cyanAccent, fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _claseDartGenerada));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Clase Dart copiada')));
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar Clase Dart'),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _tablaCtrl,
                    decoration: const InputDecoration(labelText: 'Nombre de la Tabla SQL', border: OutlineInputBorder(), isDense: true),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _columnaCtrl,
                          decoration: const InputDecoration(labelText: 'Columna (ej. correo)', border: OutlineInputBorder(), isDense: true),
                        ),
                      ),
                      const SizedBox(width: 8),
                      DropdownButton<String>(
                        value: _tipoColumna,
                        items: ['TEXT', 'INTEGER', 'REAL', 'BLOB']
                            .map((t) => DropdownMenuItem(value: t, child: Text(t)))
                            .toList(),
                        onChanged: (v) => setState(() => _tipoColumna = v!),
                      ),
                      IconButton.filled(
                        onPressed: () {
                          if (_columnaCtrl.text.trim().isNotEmpty) {
                            setState(() {
                              _columnas.add({'nombre': _columnaCtrl.text.trim(), 'tipo': _tipoColumna});
                              _columnaCtrl.clear();
                            });
                          }
                        },
                        icon: const Icon(Icons.add),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                    child: SelectableText(
                      _generarSql(),
                      style: const TextStyle(color: Colors.amberAccent, fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _generarSql()));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Script SQL copiado')));
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar Script SQL'),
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
