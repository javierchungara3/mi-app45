import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AuthNavBuilderScreen extends StatefulWidget {
  const AuthNavBuilderScreen({super.key});

  @override
  State<AuthNavBuilderScreen> createState() => _AuthNavBuilderScreenState();
}

class _AuthNavBuilderScreenState extends State<AuthNavBuilderScreen> {
  String _modulo = 'Sistema de Rutas (Multi-Pantalla)';

  final Map<String, String> _plantillasArquitectura = {
    'Sistema de Rutas (Multi-Pantalla)': '''MaterialApp(
  initialRoute: '/',
  routes: {
    '/': (context) => const HomeScreen(),
    '/login': (context) => const LoginScreen(),
    '/perfil': (context) => const ProfileScreen(),
  },
)
// Para navegar sin atascos:
// Navigator.pushNamed(context, '/perfil');''',
    'Formulario Validado (Login Seguro)': '''final _formKey = GlobalKey<FormState>();

Form(
  key: _formKey,
  child: Column(
    children: [
      TextFormField(
        decoration: const InputDecoration(labelText: 'Correo'),
        validator: (v) => (v == null || !v.contains('@')) ? 'Correo inválido' : null,
      ),
      ElevatedButton(
        onPressed: () {
          if (_formKey.currentState!.validate()) {
            // Procesar acceso seguro
          }
        },
        child: const Text('Ingresar'),
      ),
    ],
  ),
)''',
    'Gestor de Estado Ligero (ValueNotifier)': '''// Sin librerías pesadas, nativo en Flutter:
final ValueNotifier<int> contador = ValueNotifier<int>(0);

ValueListenableBuilder<int>(
  valueListenable: contador,
  builder: (context, valor, _) => Text('Total: \$valor'),
)
// Para actualizar solo ese texto: contador.value++;''',
  };

  @override
  Widget build(BuildContext context) {
    final codigo = _plantillasArquitectura[_modulo]!;
    return Scaffold(
      appBar: AppBar(title: const Text('Arquitectura & Rutas')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DropdownButtonFormField<String>(
              value: _modulo,
              decoration: const InputDecoration(labelText: 'Patrón de Arquitectura', border: OutlineInputBorder()),
              items: _plantillasArquitectura.keys
                  .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                  .toList(),
              onChanged: (v) => setState(() => _modulo = v!),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                child: SingleChildScrollView(
                  child: SelectableText(
                    codigo,
                    style: const TextStyle(color: Colors.lightGreenAccent, fontFamily: 'monospace', fontSize: 12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Clipboard.setData(ClipboardData(text: codigo));
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Arquitectura copiada al portapapeles')),
                );
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copiar Arquitectura Dart'),
            ),
          ],
        ),
      ),
    );
  }
}
