import 'package:flutter/material.dart';

class CalculadoraScreen extends StatefulWidget {
  const CalculadoraScreen({super.key});

  @override
  State<CalculadoraScreen> createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> {
  final TextEditingController _num1 = TextEditingController();
  final TextEditingController _num2 = TextEditingController();
  double _resultado = 0;

  void _calcular(String operacion) {
    final a = double.tryParse(_num1.text) ?? 0;
    final b = double.tryParse(_num2.text) ?? 0;
    setState(() {
      if (operacion == '+') _resultado = a + b;
      if (operacion == '-') _resultado = a - b;
      if (operacion == '*') _resultado = a * b;
      if (operacion == '/') _resultado = b != 0 ? a / b : 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Calculadora Rápida')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            TextField(
              controller: _num1,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Primer valor (ej. Precio)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _num2,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Segundo valor (ej. Cantidad)', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(onPressed: () => _calcular('+'), child: const Text('Sumar (+)')),
                ElevatedButton(onPressed: () => _calcular('-'), child: const Text('Restar (-)')),
                ElevatedButton(onPressed: () => _calcular('*'), child: const Text('Multi (×)')),
                ElevatedButton(onPressed: () => _calcular('/'), child: const Text('Div (÷)')),
              ],
            ),
            const SizedBox(height: 30),
            Container(
              padding: const EdgeInsets.all(20),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                'Resultado: ${_resultado.toStringAsFixed(2)}',
                style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.blue),
                textAlign: TextAlign.center,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
