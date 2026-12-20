import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class DevToolsScreen extends StatefulWidget {
  const DevToolsScreen({super.key});

  @override
  State<DevToolsScreen> createState() => _DevToolsScreenState();
}

class _DevToolsScreenState extends State<DevToolsScreen> {
  final _entradaCtrl = TextEditingController();
  String _salida = 'El resultado aparecerá aquí...';

  void _codificarBase64() {
    setState(() {
      _salida = base64Encode(utf8.encode(_entradaCtrl.text));
    });
  }

  void _decodificarBase64() {
    try {
      setState(() {
        _salida = utf8.decode(base64Decode(_entradaCtrl.text.trim()));
      });
    } catch (e) {
      setState(() => _salida = 'Error: El texto no es Base64 válido');
    }
  }

  void _generarClaveSegura() {
    const chars = 'ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789_-@#';
    final rnd = Random.secure();
    final clave = List.generate(24, (_) => chars[rnd.nextInt(chars.length)]).join();
    setState(() {
      _salida = 'Clave generada:\n$clave';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Utilidades Dev (Base64 & Claves)')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _entradaCtrl,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Escribe texto o código Base64 aquí',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.center,
              children: [
                ElevatedButton(onPressed: _codificarBase64, child: const Text('A Base64')),
                ElevatedButton(onPressed: _decodificarBase64, child: const Text('De Base64')),
                ElevatedButton.icon(
                  onPressed: _generarClaveSegura,
                  icon: const Icon(Icons.vpn_key, size: 16),
                  label: const Text('Generar Clave'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                child: SingleChildScrollView(
                  child: Text(
                    _salida,
                    style: const TextStyle(color: Colors.amberAccent, fontFamily: 'monospace', fontSize: 13),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: _salida));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Resultado copiado')),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copiar Resultado'),
            ),
          ],
        ),
      ),
    );
  }
}
