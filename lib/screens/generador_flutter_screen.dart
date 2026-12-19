import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class GeneradorFlutterScreen extends StatefulWidget {
  const GeneradorFlutterScreen({super.key});

  @override
  State<GeneradorFlutterScreen> createState() => _GeneradorFlutterScreenState();
}

class _GeneradorFlutterScreenState extends State<GeneradorFlutterScreen> {
  String _widgetSeleccionado = 'Botón Elevado';

  final Map<String, String> _plantillas = {
    'Botón Elevado': '''ElevatedButton.icon(
  onPressed: () {
    // Acción del botón
  },
  icon: const Icon(Icons.send),
  label: const Text('Presionar'),
)''',
    'Tarjeta (Card)': '''Card(
  elevation: 4,
  child: ListTile(
    leading: const Icon(Icons.star, color: Colors.amber),
    title: const Text('Título de Tarjeta'),
    subtitle: const Text('Descripción del elemento'),
  ),
)''',
    'Campo de Texto': '''TextField(
  decoration: InputDecoration(
    labelText: 'Escribe aquí',
    border: OutlineInputBorder(),
  ),
)''',
    'Pantalla Completa': '''Scaffold(
  appBar: AppBar(title: const Text('Nueva Pantalla')),
  body: const Center(child: Text('Contenido aquí')),
)''',
  };

  @override
  Widget build(BuildContext context) {
    final codigoActual = _plantillas[_widgetSeleccionado] ?? '';

    return Scaffold(
      appBar: AppBar(title: const Text('Generador Widgets Flutter')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: _widgetSeleccionado,
              decoration: const InputDecoration(
                labelText: 'Elige un componente de Flutter',
                border: OutlineInputBorder(),
              ),
              items: _plantillas.keys.map((String key) {
                return DropdownMenuItem<String>(value: key, child: Text(key));
              }).toList(),
              onChanged: (nuevo) {
                if (nuevo != null) setState(() => _widgetSeleccionado = nuevo);
              },
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.grey.shade900,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: SingleChildScrollView(
                  child: Text(
                    codigoActual,
                    style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace'),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: codigoActual));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('¡Código Dart copiado al portapapeles!')),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copiar Código Flutter'),
            ),
          ],
        ),
      ),
    );
  }
}
