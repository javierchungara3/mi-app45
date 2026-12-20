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
      'nombre': 'http',
      'version': '^1.2.2',
      'desc': 'Consumo de APIs REST y peticiones web en Dart.',
      'codigo': "import 'package:http/http.dart' as http;",
    },
    {
      'lenguaje': 'Flutter',
      'nombre': 'sqflite',
      'version': '^2.3.3',
      'desc': 'Base de datos SQLite local para guardar registros offline.',
      'codigo': "import 'package:sqflite/sqflite.dart';",
    },
    {
      'lenguaje': 'Flutter',
      'nombre': 'firebase_auth',
      'version': '^5.3.0',
      'desc': 'Inicio de sesión con Google, correo y teléfono.',
      'codigo': "import 'package:firebase_auth/firebase_auth.dart';",
    },
    {
      'lenguaje': 'Flutter',
      'nombre': 'image_picker',
      'version': '^1.1.2',
      'desc': 'Acceso a la cámara y galería de imágenes de Android.',
      'codigo': "import 'package:image_picker/image_picker.dart';",
    },

    // HTML / CSS / JS (WEB)
    {
      'lenguaje': 'HTML/Web',
      'nombre': 'Estructura HTML5 + PWA',
      'version': 'HTML5',
      'desc': 'Plantilla base responsiva lista para móviles.',
      'codigo': '<!DOCTYPE html>\n<html lang="es">\n<head>\n  <meta charset="UTF-8">\n  <meta name="viewport" content="width=device-width, initial-scale=1.0">\n  <title>Mi Web App</title>\n</head>\n<body>\n  <h1>Hola Mundo</h1>\n</body>\n</html>',
    },
    {
      'lenguaje': 'HTML/Web',
      'nombre': 'Tailwind CSS (CDN)',
      'version': 'v3.4',
      'desc': 'Framework CSS moderno sin instalar nada (pegar en <head>).',
      'codigo': '<script src="https://tailwindcss.com"></script>',
    },
    {
      'lenguaje': 'HTML/Web',
      'nombre': 'Bootstrap 5 (CDN)',
      'version': 'v5.3',
      'desc': 'Botones, tarjetas y cuadrículas responsivas listas.',
      'codigo': '<link href="https://jsdelivr.net" rel="stylesheet">',
    },
    {
      'lenguaje': 'HTML/Web',
      'nombre': 'Fetch API (JavaScript)',
      'version': 'ES6+',
      'desc': 'Conectar una página web con cualquier API JSON.',
      'codigo': "fetch('https://ejemplo.com')\n  .then(res => res.json())\n  .then(data => console.log(data));",
    },

    // JAVA / ANDROID NATIVO
    {
      'lenguaje': 'Java',
      'nombre': 'Clase Principal Java',
      'version': 'Java 17',
      'desc': 'Estructura básica de arranque para programas en Java.',
      'codigo': 'public class Main {\n  public static void main(String[] args) {\n    System.out.println("Hola desde Java");\n  }\n}',
    },
    {
      'lenguaje': 'Java',
      'nombre': 'Retrofit (Android HTTP)',
      'version': '2.11.0',
      'desc': 'Librería estándar en Java/Android para conectar APIs REST.',
      'codigo': "implementation 'com.squareup.retrofit2:retrofit:2.11.0'\nimplementation 'com.squareup.retrofit2:converter-gson:2.11.0'",
    },
    {
      'lenguaje': 'Java',
      'nombre': 'OkHttp Client',
      'version': '4.12.0',
      'desc': 'Cliente de red rápido para peticiones HTTP en Java.',
      'codigo': 'OkHttpClient client = new OkHttpClient();\nRequest request = new Request.Builder().url("https://ejemplo.com").build();',
    },

    // PYTHON (BACKEND / SCRIPTS)
    {
      'lenguaje': 'Python',
      'nombre': 'Flask (Servidor Web)',
      'version': '3.0',
      'desc': 'Crea una API o servidor web en pocas líneas de Python.',
      'codigo': 'from flask import Flask\napp = Flask(__name__)\n\n@app.route("/")\ndef inicio():\n    return {"estado": "activo"}\n\napp.run(port=5000)',
    },
    {
      'lenguaje': 'Python',
      'nombre': 'Requests (HTTP)',
      'version': '2.32',
      'desc': 'Librería más usada en Python para consumir APIs.',
      'codigo': 'import requests\nres = requests.get("https://github.com")\nprint(res.json())',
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
    final categorias = ['Todos', 'Flutter', 'HTML/Web', 'Java', 'Python'];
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
                labelText: 'Buscar librería o lenguaje (ej. HTML, Java, SQLite...)',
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
                                child: Text(
                                  lib['nombre']!,
                                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                ),
                              ),
                              Chip(
                                label: Text('${lib['lenguaje']} • ${lib['version']}', style: const TextStyle(fontSize: 11)),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(lib['desc']!),
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.grey.shade900,
                              borderRadius: BorderRadius.circular(6),
                            ),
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
                              label: const Text('Copiar Código / Librería'),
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
