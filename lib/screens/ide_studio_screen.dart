import 'package:flutter/material.dart';

class IdeStudioScreen extends StatefulWidget {
  const IdeStudioScreen({super.key});

  @override
  State<IdeStudioScreen> createState() => _IdeStudioScreenState();
}

class _IdeStudioScreenState extends State<IdeStudioScreen> {
  String _archivoActual = 'main.dart';
  bool _mostrarSimulador = false;
  final List<String> _logs = [
    '> Flutter Studio IDE listo.',
    '> Dispositivo virtual: Android Phone (API 34)',
  ];

  final TextEditingController _codigoDartCtrl = TextEditingController(
    text: '''import 'package:flutter/material.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: 'Mi Proyecto'),
      body: Center(
        child: Container(
          width: 120,
          height: 120,
          color: Colors.amber,
          text: 'Hola Flutter',
        ),
      ),
    );
  }
}''',
  );

  String _appBarTitle = 'Mi Proyecto';
  Color _boxColor = Colors.amber;
  double _boxSize = 120;
  String _boxText = 'Hola Flutter';

  void _ejecutarHotRestart() {
    final codigo = _codigoDartCtrl.text;

    final titleMatch = RegExp(r"title:\s*'([^']*)'").firstMatch(codigo);
    if (titleMatch != null) _appBarTitle = titleMatch.group(1)!;

    final textMatch = RegExp(r"text:\s*'([^']*)'").firstMatch(codigo);
    if (textMatch != null) _boxText = textMatch.group(1)!;

    final widthMatch = RegExp(r"width:\s*(\d+)").firstMatch(codigo);
    if (widthMatch != null) {
      _boxSize = (double.tryParse(widthMatch.group(1)!) ?? 120).clamp(40.0, 240.0);
    }

    if (codigo.contains('Colors.blue')) {
      _boxColor = Colors.blue;
    } else if (codigo.contains('Colors.red')) {
      _boxColor = Colors.red;
    } else if (codigo.contains('Colors.green')) {
      _boxColor = Colors.green;
    } else if (codigo.contains('Colors.purple')) {
      _boxColor = Colors.purple;
    } else {
      _boxColor = Colors.amber;
    }

    setState(() {
      _logs.add('Performing hot restart...');
      _logs.add('Syncing files to Android Phone...');
      _logs.add('Restarted application in 312ms.');
      _mostrarSimulador = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final archivos = ['main.dart', 'widgets.dart', 'pubspec.yaml'];

    return Scaffold(
      backgroundColor: const Color(0xFF1E1E1E),
      appBar: AppBar(
        backgroundColor: const Color(0xFF2D2D30),
        foregroundColor: Colors.white,
        title: const Text('IDE Pro', style: TextStyle(fontSize: 16)),
        actions: [
          IconButton(
            icon: const Icon(Icons.play_arrow, color: Colors.greenAccent),
            tooltip: 'Run App',
            onPressed: _ejecutarHotRestart,
          ),
          IconButton(
            icon: const Icon(Icons.bolt, color: Colors.amber),
            tooltip: 'Hot Restart',
            onPressed: _ejecutarHotRestart,
          ),
          TextButton.icon(
            onPressed: () => setState(() => _mostrarSimulador = !_mostrarSimulador),
            icon: Icon(_mostrarSimulador ? Icons.code : Icons.phone_android, color: Colors.lightBlueAccent, size: 18),
            label: Text(
              _mostrarSimulador ? 'Código' : 'Vista',
              style: const TextStyle(color: Colors.lightBlueAccent),
            ),
          ),
        ],
      ),
      drawer: Drawer(
        backgroundColor: const Color(0xFF252526),
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(color: Color(0xFF1E1E1E)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  Icon(Icons.folder_open, color: Colors.amber, size: 40),
                  SizedBox(height: 8),
                  Text('flutter_sandbox_app', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  Text('~/workspaces/flutter', style: TextStyle(color: Colors.grey, fontSize: 12)),
                ],
              ),
            ),
            ...archivos.map((arch) => ListTile(
                  leading: Icon(
                    arch.endsWith('.dart') ? Icons.flutter_dash : Icons.settings,
                    color: arch == _archivoActual ? Colors.lightBlueAccent : Colors.grey,
                  ),
                  title: Text(arch, style: const TextStyle(color: Colors.white)),
                  selected: arch == _archivoActual,
                  onTap: () {
                    setState(() => _archivoActual = arch);
                    Navigator.pop(context);
                  },
                )),
          ],
        ),
      ),
      body: Column(
        children: [
          Container(
            color: const Color(0xFF252526),
            height: 36,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: archivos.map((arch) {
                final activo = arch == _archivoActual && !_mostrarSimulador;
                return GestureDetector(
                  onTap: () => setState(() {
                    _archivoActual = arch;
                    _mostrarSimulador = false;
                  }),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                    decoration: BoxDecoration(
                      color: activo ? const Color(0xFF1E1E1E) : Colors.transparent,
                      border: Border(
                        top: BorderSide(color: activo ? Colors.blueAccent : Colors.transparent, width: 2),
                      ),
                    ),
                    child: Text(
                      arch,
                      style: TextStyle(color: activo ? Colors.white : Colors.grey, fontSize: 12),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          Expanded(
            flex: 3,
            child: _mostrarSimulador
                ? Center(
                    child: Container(
                      width: 260,
                      margin: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: Colors.grey.shade700, width: 6),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(18),
                        child: Scaffold(
                          appBar: AppBar(
                            backgroundColor: Colors.blue,
                            foregroundColor: Colors.white,
                            automaticallyImplyLeading: false,
                            title: Text(_appBarTitle, style: const TextStyle(fontSize: 15)),
                          ),
                          body: Center(
                            child: Container(
                              width: _boxSize,
                              height: _boxSize,
                              color: _boxColor,
                              alignment: Alignment.center,
                              child: Text(
                                _boxText,
                                textAlign: TextAlign.center,
                                style: const TextStyle(color: Colors.black87, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  )
                : Padding(
                    padding: const EdgeInsets.all(10.0),
                    child: TextField(
                      controller: _codigoDartCtrl,
                      maxLines: null,
                      expands: true,
                      style: const TextStyle(
                        color: Color(0xFFD4D4D4),
                        fontFamily: 'monospace',
                        fontSize: 13,
                      ),
                      decoration: const InputDecoration(border: InputBorder.none),
                    ),
                  ),
          ),
          Container(
            height: 110,
            width: double.infinity,
            color: const Color(0xFF181818),
            padding: const EdgeInsets.all(8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Run: main.dart (Console)', style: TextStyle(color: Colors.grey, fontSize: 11)),
                    GestureDetector(
                      onTap: () => setState(() => _logs.clear()),
                      child: const Icon(Icons.delete_outline, color: Colors.grey, size: 15),
                    ),
                  ],
                ),
                const Divider(color: Colors.white12, height: 8),
                Expanded(
                  child: ListView.builder(
                    itemCount: _logs.length,
                    itemBuilder: (context, i) => Text(
                      _logs[i],
                      style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 11),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
