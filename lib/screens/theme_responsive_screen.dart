import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class ThemeResponsiveScreen extends StatefulWidget {
  const ThemeResponsiveScreen({super.key});

  @override
  State<ThemeResponsiveScreen> createState() => _ThemeResponsiveScreenState();
}

class _ThemeResponsiveScreenState extends State<ThemeResponsiveScreen> {
  String _colorNombre = 'Colors.indigo';
  Color _colorSemilla = Colors.indigo;
  bool _esOscuro = true;
  double _anchoSimulado = 360;

  String _generarThemeData() {
    return '''ThemeData(
  useMaterial3: true,
  colorScheme: ColorScheme.fromSeed(
    seedColor: $_colorNombre,
    brightness: ${_esOscuro ? 'Brightness.dark' : 'Brightness.light'},
  ),
  appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
)''';
  }

  String _generarCodigoResponsivo() {
    return '''LayoutBuilder(
  builder: (context, constraints) {
    if (constraints.maxWidth < 600) {
      return const MobileView(); // Celular (< 600px)
    } else if (constraints.maxWidth < 1024) {
      return const TabletView(); // Tablet (600px - 1024px)
    } else {
      return const DesktopView(); // Web / PC (> 1024px)
    }
  },
)''';
  }

  @override
  Widget build(BuildContext context) {
    final colores = [
      {'nombre': 'Colors.indigo', 'color': Colors.indigo},
      {'nombre': 'Colors.teal', 'color': Colors.teal},
      {'nombre': 'Colors.deepOrange', 'color': Colors.deepOrange},
      {'nombre': 'Colors.purple', 'color': Colors.purple},
      {'nombre': 'Colors.green', 'color': Colors.green},
    ];

    String tipoDispositivo = _anchoSimulado < 600
        ? '📱 Celular (1 Columna)'
        : _anchoSimulado < 1024
            ? '📟 Tablet (2 Columnas)'
            : '💻 Web / Escritorio (4 Columnas)';

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Temas M3 & Responsivo'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.color_lens), text: 'Temas Material 3'),
              Tab(icon: Icon(Icons.devices), text: 'Pantallas Responsivas'),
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
                  const Text('1. Elige el Color Principal:', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: colores.map((c) {
                      return ChoiceChip(
                        label: Text(c['nombre'].toString().replaceFirst('Colors.', '')),
                        selected: _colorNombre == c['nombre'],
                        selectedColor: (c['color'] as Color).withOpacity(0.4),
                        onSelected: (_) => setState(() {
                          _colorNombre = c['nombre'] as String;
                          _colorSemilla = c['color'] as Color;
                        }),
                      );
                    }).toList(),
                  ),
                  SwitchListTile(
                    title: const Text('Modo Oscuro (Dark Mode)'),
                    value: _esOscuro,
                    onChanged: (v) => setState(() => _esOscuro = v),
                  ),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _esOscuro ? Colors.grey.shade900 : Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: _colorSemilla, width: 2),
                    ),
                    child: Column(
                      children: [
                        Text('Vista Previa del Tema', style: TextStyle(color: _colorSemilla, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        ElevatedButton(
                          style: ElevatedButton.styleFrom(backgroundColor: _colorSemilla, foregroundColor: Colors.white),
                          onPressed: () {},
                          child: const Text('Botón Principal'),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.black87, borderRadius: BorderRadius.circular(8)),
                    child: SelectableText(
                      _generarThemeData(),
                      style: const TextStyle(color: Colors.greenAccent, fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _generarThemeData()));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('ThemeData copiado')));
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar ThemeData Completo'),
                  ),
                ],
              ),
            ),
            SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text('Ancho Simulado: ${_anchoSimulado.toInt()} px', style: const TextStyle(fontWeight: FontWeight.bold)),
                  Slider(
                    value: _anchoSimulado,
                    min: 320,
                    max: 1280,
                    onChanged: (v) => setState(() => _anchoSimulado = v),
                  ),
                  Card(
                    color: Colors.blue.shade900,
                    child: Padding(
                      padding: const EdgeInsets.all(14.0),
                      child: Text(
                        'Modo Detectado: $tipoDispositivo',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(color: Colors.grey.shade900, borderRadius: BorderRadius.circular(8)),
                    child: SelectableText(
                      _generarCodigoResponsivo(),
                      style: const TextStyle(color: Colors.amberAccent, fontFamily: 'monospace', fontSize: 12),
                    ),
                  ),
                  const SizedBox(height: 10),
                  ElevatedButton.icon(
                    onPressed: () {
                      Clipboard.setData(ClipboardData(text: _generarCodigoResponsivo()));
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Código Responsivo copiado')));
                    },
                    icon: const Icon(Icons.copy),
                    label: const Text('Copiar LayoutBuilder Responsivo'),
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
