import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class LabStudioScreen extends StatefulWidget {
  const LabStudioScreen({super.key});

  @override
  State<LabStudioScreen> createState() => _LabStudioScreenState();
}

class _LabStudioScreenState extends State<LabStudioScreen> {
  double _borderRadius = 12.0;
  double _padding = 16.0;
  Color _accentColor = Colors.blue;
  String _selectedNode = 'Container';

  final TextEditingController _cmdCtrl = TextEditingController();
  final List<String> _terminalOutput = [
    'Flutter Studio Terminal v4.0',
    'Escribe "help" para ver los comandos disponibles.',
  ];

  void _ejecutarComando(String cmd) {
    final limpio = cmd.trim().toLowerCase();
    if (limpio.isEmpty) return;

    setState(() {
      _terminalOutput.add('\$ $cmd');
      if (limpio == 'help') {
        _terminalOutput.add('Comandos: flutter doctor | flutter pub get | flutter analyze | clear');
      } else if (limpio == 'flutter doctor') {
        _terminalOutput.add('[✓] Flutter (Channel stable, 3.27.0)');
        _terminalOutput.add('[✓] Android toolchain - develop for Android devices');
        _terminalOutput.add('[✓] Cloud Build Engine (GitHub Actions Ready)');
      } else if (limpio == 'flutter pub get') {
        _terminalOutput.add('Resolving dependencies... Got dependencies in 0.8s!');
      } else if (limpio == 'flutter analyze') {
        _terminalOutput.add('Analyzing lib/... No issues found! (ran in 1.2s)');
      } else if (limpio == 'clear') {
        _terminalOutput.clear();
      } else {
        _terminalOutput.add('Comando no reconocido. Escribe "help".');
      }
      _cmdCtrl.clear();
    });
  }

  String _codigoInspeccionado() {
    final colorStr = _accentColor == Colors.blue
        ? 'Colors.blue'
        : _accentColor == Colors.purple
            ? 'Colors.purple'
            : 'Colors.teal';
    return '''Container(
  padding: const EdgeInsets.all(${_padding.toInt()}),
  decoration: BoxDecoration(
    color: $colorStr,
    borderRadius: BorderRadius.circular(${_borderRadius.toInt()}),
  ),
  child: const Text('Widget Inspeccionado'),
)''';
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laboratorio Pro'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.account_tree), text: 'Inspector'),
              Tab(icon: Icon(Icons.terminal), text: 'Terminal'),
              Tab(icon: Icon(Icons.auto_awesome_mosaic), text: 'Pantallas'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('Árbol de Widgets Activo:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: ['Scaffold', 'Center', 'Container', 'Text'].map((node) {
                      return ChoiceChip(
                        label: Text(node),
                        selected: _selectedNode == node,
                        onSelected: (_) => setState(() => _selectedNode = node),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 140,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey.shade600),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Container(
                      padding: EdgeInsets.all(_padding),
                      decoration: BoxDecoration(
                        color: _accentColor,
                        borderRadius: BorderRadius.circular(_borderRadius),
                      ),
                      child: Text(
                        'Nodo: $_selectedNode',
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text('Border Radius: ${_borderRadius.toInt()} px'),
                  Slider(value: _borderRadius, min: 0, max: 40, onChanged: (v) => setState(() => _borderRadius = v)),
                  Text('Padding Interno: ${_padding.toInt()} px'),
                  Slider(value: _padding, min: 4, max: 36, onChanged: (v) => setState(() => _padding = v)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                        onPressed: () => setState(() => _accentColor = Colors.blue),
                        child: const Text('Azul', style: TextStyle(color: Colors.white)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                        onPressed: () => setState(() => _accentColor = Colors.purple),
                        child: const Text('Morado', style: TextStyle(color: Colors.white)),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(backgroundColor: Colors.teal),
                        onPressed: () => setState(() => _accentColor = Colors.teal),
                        child: const Text('Verde', style: TextStyle(color: Colors.white)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _codigoInspeccionado()));
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Código del Inspector copiado')),
                      );
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar Código Resultante'),
                  ),
                ],
              ),
            ),
            Column(
              children: [
                Expanded(
                  child: Container(
                    width: double.infinity,
                    color: Colors.black,
                    padding: const EdgeInsets.all(12),
                    child: ListView.builder(
                      itemCount: _terminalOutput.length,
                      itemBuilder: (context, i) => Padding(
                        padding: const EdgeInsets.only(bottom: 4),
                        child: Text(
                          _terminalOutput[i],
                          style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cmdCtrl,
                          onSubmitted: _ejecutarComando,
                          decoration: const InputDecoration(
                            hintText: 'Ej: flutter doctor',
                            border: OutlineInputBorder(),
                            isDense: true,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      IconButton.filled(
                        onPressed: () => _ejecutarComando(_cmdCtrl.text),
                        icon: const Icon(Icons.send),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            ListView(
              padding: const EdgeInsets.all(12),
              children: [
                _tarjetaPlantilla(context, 'Pantalla de Login', Icons.lock_person,
                    'Scaffold(appBar: AppBar(title: Text("Login")), body: Center(child: ElevatedButton(onPressed: () {}, child: Text("Entrar"))))'),
                _tarjetaPlantilla(context, 'Pantalla de Perfil', Icons.account_circle,
                    'Scaffold(appBar: AppBar(title: Text("Perfil")), body: Center(child: CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50))))'),
                _tarjetaPlantilla(context, 'Lista de Tienda', Icons.storefront,
                    'ListView.builder(itemCount: 10, itemBuilder: (_, i) => ListTile(title: Text("Producto \${i + 1}")))'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _tarjetaPlantilla(BuildContext context, String titulo, IconData icono, String codigo) {
    return Card(
      child: ListTile(
        leading: Icon(icono, color: Colors.blue, size: 32),
        title: Text(titulo, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: const Text('Toca para copiar código'),
        trailing: const Icon(Icons.copy),
        onTap: () {
          Clipboard.setData(ClipboardData(text: codigo));
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Plantilla "$titulo" copiada')),
          );
        },
      ),
    );
  }
}
