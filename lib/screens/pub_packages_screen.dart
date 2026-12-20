import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class PubPackagesScreen extends StatefulWidget {
  const PubPackagesScreen({super.key});

  @override
  State<PubPackagesScreen> createState() => _PubPackagesScreenState();
}

class _PubPackagesScreenState extends State<PubPackagesScreen> {
  String _filtro = '';
  String _lenguajeSeleccionado = 'Todos';

  final List<Map<String, String>> _librerias = [
    // FLUTTER / DART
    {
      'lenguaje': 'Flutter',
      'nombre': 'http & APIs',
      'version': '^1.2.2',
      'desc': 'Consumo de APIs REST y peticiones web en Dart.',
      'codigo': "import 'package:http/http.dart' as http;",
    },
    {
      'lenguaje': 'Flutter',
      'nombre': 'sqflite (SQLite)',
      'version': '^2.3.3',
      'desc': 'Base de datos local completa dentro del celular.',
      'codigo': "import 'package:sqflite/sqflite.dart';",
    },

    // KOTLIN (ANDROID NATIVO)
    {
      'lenguaje': 'Kotlin',
      'nombre': 'MainActivity Jetpack Compose',
      'version': 'Kotlin 2.0',
      'desc': 'Interfaz moderna declarativa en Android con Kotlin.',
      'codigo': 'class MainActivity : ComponentActivity() {\n  override fun onCreate(savedInstanceState: Bundle?) {\n    super.onCreate(savedInstanceState)\n    setContent { Text("Hola desde Kotlin") }\n  }\n}',
    },
    {
      'lenguaje': 'Kotlin',
      'nombre': 'Coroutines (Asíncrono)',
      'version': '1.9.0',
      'desc': 'Ejecutar tareas en segundo plano sin congelar la app.',
      'codigo': 'CoroutineScope(Dispatchers.IO).launch {\n  val datos = descargarDatos()\n  withContext(Dispatchers.Main) { actualizarUI(datos) }\n}',
    },

    // C++
    {
      'lenguaje': 'C++',
      'nombre': 'Estructura Rápida STL',
      'version': 'C++20',
      'desc': 'Plantilla estándar con entrada/salida optimizada y vectores.',
      'codigo': '#include <iostream>\n#include <vector>\nusing namespace std;\n\nint main() {\n    vector<int> nums = {1, 2, 3};\n    cout << "Hola C++" << endl;\n    return 0;\n}',
    },

    // PHP (BACKEND WEB)
    {
      'lenguaje': 'PHP',
      'nombre': 'API REST JSON en PHP',
      'version': 'PHP 8.3',
      'desc': 'Responder datos en formato JSON desde un servidor PHP.',
      'codigo': '<?php\nheader("Content-Type: application/json");\necho json_encode(["status" => "ok", "mensaje" => "API activa"]);\n?>',
    },
    {
      'lenguaje': 'PHP',
      'nombre': 'Conexión MySQL (PDO)',
      'version': 'PDO',
      'desc': 'Conexión segura a base de datos MySQL desde PHP.',
      'codigo': '<?php\n\$pdo = new PDO("mysql:host=localhost;dbname=mi_db", "root", "");\n\$stmt = \$pdo->query("SELECT * FROM usuarios");\n?>',
    },

    // HTML / WEB
    {
      'lenguaje': 'HTML/Web',
      'nombre': 'Plantilla HTML5 Móvil',
      'version': 'HTML5',
      'desc': 'Estructura base responsiva lista para PWA.',
      'codigo': '<!DOCTYPE html>\n<html lang="es">\n<head>\n  <meta charset="UTF-8">\n  <meta name="viewport" content="width=device-width, initial-scale=1.0">\n  <title>Mi App Web</title>\n</head>\n<body>\n  <h1>Hola Web</h1>\n</body>\n</html>',
    },

    // JAVA
    {
      'lenguaje': 'Java',
      'nombre': 'Clase Principal Java',
      'version': 'Java 17',
      'desc': 'Estructura básica de arranque para programas en Java.',
      'codigo': 'public class Main {\n  public static void main(String[] args) {\n    System.out.println("Hola desde Java");\n  }\n}',
    },

    // PYTHON
    {
      'lenguaje': 'Python',
      'nombre': 'Servidor Flask API',
      'version': '3.0',
      'desc': 'Crea una API web ligera en Python.',
      'codigo': 'from flask import Flask\napp = Flask(__name__)\n@app.route("/")\ndef home(): return {"ok": True}\napp.run()',
    },

    // SQL
    {
      'lenguaje': 'SQL',
      'nombre': 'Tabla y Consulta Básica',
      'version': 'SQLite/MySQL',
      'desc': 'Crear tabla de usuarios y consultar registros.',
      'codigo': 'CREATE TABLE usuarios (id INTEGER PRIMARY KEY, nombre TEXT);\nINSERT INTO usuarios (nombre) VALUES ("Javier");\nSELECT * FROM usuarios;',
    },
  ];

  void _copiar(String texto) {
    Clipboard.setData(ClipboardData(text: texto));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('¡Código copiado al portapapeles!'), duration: Duration(seconds: 1)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final categorias = ['Todos', 'Flutter', 'Kotlin', 'C++', 'PHP', 'HTML/Web', 'Java', 'Python', 'SQL'];
    final filtrados = _librerias.where((item) {
      final coincideLang = _lenguajeSeleccionado == 'Todos' || item['lenguaje'] == _lenguajeSeleccionado;
      final coincideTexto = item['nombre']!.toLowerCase().contains(_filtro.toLowerCase()) ||
          item['desc']!.toLowerCase().contains(_filtro.toLowerCase());
      return coincideLang && coincideTexto;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Librerías y Lenguajes')),
      body: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          children: [
            TextField(
              onChanged: (v) => setState(() => _filtro = v),
              decoration: const InputDecoration(
                labelText: 'Buscar (C++, PHP, Kotlin, SQL, HTML...)',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
                isDense: true,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 40,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: categorias.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (context, i) {
                  final cat = categorias[i];
                  return ChoiceChip(
                    label: Text(cat),
                    selected: _lenguajeSeleccionado == cat,
                    onSelected: (_) => setState(() => _lenguajeSeleccionado = cat),
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: filtrados.length,
                itemBuilder: (context, i) {
                  final lib = filtrados[i];
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Text(lib['nombre']!, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                              ),
                              Chip(label: Text('${lib['lenguaje']} • ${lib['version']}', style: const TextStyle(fontSize: 11))),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(lib['desc']!),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(6)),
                            child: Text(
                              lib['codigo']!,
                              style: const TextStyle(color: Colors.lightGreenAccent, fontFamily: 'monospace', fontSize: 11),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: ElevatedButton.icon(
                              onPressed: () => _copiar(lib['codigo']!),
                              icon: const Icon(Icons.copy, size: 16),
                              label: const Text('Copiar Código'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
