import 'package:flutter/material.dart';

class GeneradorScreen extends StatefulWidget {
  const GeneradorScreen({super.key});

  @override
  State<GeneradorScreen> createState() => _GeneradorScreenState();
}

class _GeneradorScreenState extends State<GeneradorScreen> {
  final TextEditingController _texto = TextEditingController();
  String _tarjetaGenerada = '';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Creador de Fichas')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _texto,
              decoration: const InputDecoration(
                labelText: 'Ingresa título, código o descripción',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  _tarjetaGenerada = _texto.text.trim();
                });
              },
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Generar Ficha'),
            ),
            const SizedBox(height: 24),
            if (_tarjetaGenerada.isNotEmpty)
              Card(
                color: Colors.teal.shade50,
                elevation: 4,
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    children: [
                      const Icon(Icons.qr_code_2, size: 80, color: Colors.teal),
                      const SizedBox(height: 10),
                      Text(
                        _tarjetaGenerada,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
