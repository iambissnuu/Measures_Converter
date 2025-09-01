import 'package:flutter/material.dart';

void main() {
  runApp(const MeasuresConverterApp());
}

class MeasuresConverterApp extends StatelessWidget {
  const MeasuresConverterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Measures Converter',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
      ),
      home: const ConverterPage(),
    );
  }
}

enum Dimension { length, weight, temperature }

extension on Dimension {
  String get label {
    switch (this) {
      case Dimension.length:
        return 'Length';
      case Dimension.weight:
        return 'Weight';
      case Dimension.temperature:
        return 'Temperature';
    }
  }
}

class Unit {
  final String id;
  final String label;
  final Dimension dimension;
  final double Function(double v) toBase;    // to base unit
  final double Function(double v) fromBase;  // from base unit

  const Unit({
    required this.id,
    required this.label,
    required this.dimension,
    required this.toBase,
    required this.fromBase,
  });

  @override
  String toString() => label;
}

// ---------- Units ----------
// Length base: meter
final List<Unit> lengthUnits = [
  Unit(id: 'meters', label: 'meters', dimension: Dimension.length, toBase: (v) => v, fromBase: (v) => v),
  Unit(id: 'kilometers', label: 'kilometers', dimension: Dimension.length, toBase: (v) => v * 1000.0, fromBase: (v) => v / 1000.0),
  Unit(id: 'feet', label: 'feet', dimension: Dimension.length, toBase: (v) => v * 0.3048, fromBase: (v) => v / 0.3048),
  Unit(id: 'miles', label: 'miles', dimension: Dimension.length, toBase: (v) => v * 1609.344, fromBase: (v) => v / 1609.344),
  Unit(id: 'centimeters', label: 'centimeters', dimension: Dimension.length, toBase: (v) => v / 100.0, fromBase: (v) => v * 100.0),
];

// Weight base: kilogram
final List<Unit> weightUnits = [
  Unit(id: 'kilograms', label: 'kilograms', dimension: Dimension.weight, toBase: (v) => v, fromBase: (v) => v),
  Unit(id: 'grams', label: 'grams', dimension: Dimension.weight, toBase: (v) => v / 1000.0, fromBase: (v) => v * 1000.0),
  Unit(id: 'pounds', label: 'pounds', dimension: Dimension.weight, toBase: (v) => v * 0.45359237, fromBase: (v) => v / 0.45359237),
  Unit(id: 'ounces', label: 'ounces', dimension: Dimension.weight, toBase: (v) => v * 0.028349523125, fromBase: (v) => v / 0.028349523125),
];

// Temperature base: celsius
final List<Unit> temperatureUnits = [
  Unit(id: 'celsius', label: '°C (celsius)', dimension: Dimension.temperature, toBase: (v) => v, fromBase: (v) => v),
  Unit(id: 'fahrenheit', label: '°F (fahrenheit)', dimension: Dimension.temperature, toBase: (v) => (v - 32.0) * 5.0 / 9.0, fromBase: (v) => (v * 9.0 / 5.0) + 32.0),
  Unit(id: 'kelvin', label: 'K (kelvin)', dimension: Dimension.temperature, toBase: (v) => v - 273.15, fromBase: (v) => v + 273.15),
];

List<Unit> unitsFor(Dimension d) {
  switch (d) {
    case Dimension.length:
      return lengthUnits;
    case Dimension.weight:
      return weightUnits;
    case Dimension.temperature:
      return temperatureUnits;
  }
}

class ConverterPage extends StatefulWidget {
  const ConverterPage({super.key});

  @override
  State<ConverterPage> createState() => _ConverterPageState();
}

class _ConverterPageState extends State<ConverterPage> {
  Dimension _dimension = Dimension.length;
  late List<Unit> _currentUnits;

  late Unit _fromUnit;
  late Unit _toUnit;

  final TextEditingController _valueController = TextEditingController(text: '100');
  String? _result;

  @override
  void initState() {
    super.initState();
    _currentUnits = unitsFor(_dimension);
    _fromUnit = _currentUnits.first;
    _toUnit = _currentUnits.length > 2 ? _currentUnits[2] : _currentUnits.first; // default different unit
  }

  @override
  void dispose() {
    _valueController.dispose();
    super.dispose();
  }

  void _onDimensionChanged(Dimension newDim) {
    setState(() {
      _dimension = newDim;
      _currentUnits = unitsFor(newDim);
      _fromUnit = _currentUnits.first;
      _toUnit = _currentUnits.length > 1 ? _currentUnits[1] : _currentUnits.first;
      _result = null;
    });
  }

  void _convert() {
    final raw = _valueController.text.trim();
    if (raw.isEmpty) {
      setState(() => _result = 'Please enter a value.');
      return;
    }
    final value = double.tryParse(raw);
    if (value == null) {
      setState(() => _result = 'Invalid number format.');
      return;
    }
    if (_fromUnit.dimension != _dimension || _toUnit.dimension != _dimension) {
      setState(() => _result = 'Pick units from the "${_dimension.label}" category.');
      return;
    }

    final base = _fromUnit.toBase(value);
    final converted = _toUnit.fromBase(base);
    setState(() {
      _result =
          '${value.toStringAsFixed(1)} ${_fromUnit.label} are ${_formatNumber(converted)} ${_toUnit.label}';
    });
  }

  String _formatNumber(double v) {
    final s = v.toStringAsFixed(3);
    if (s.contains('.')) {
      return s.replaceAll(RegExp(r'0+$'), '').replaceAll(RegExp(r'\.$'), '');
    }
    return s;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(
    backgroundColor: Colors.blue, // 🔹 force blue bar
    title: const Text(
      'Measures Converter',
      style: TextStyle(color: Colors.white), // 🔹 white title
    ),
  ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text('Value', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            TextField(
              controller: _valueController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                border: UnderlineInputBorder(),
                hintText: 'Enter a number (e.g., 100)',
              ),
              onSubmitted: (_) => _convert(),
            ),
            const SizedBox(height: 24),

            const Text('Measure', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButton<Dimension>(
              isExpanded: true,
              value: _dimension,
              items: Dimension.values
                  .map((d) => DropdownMenuItem(value: d, child: Text(d.label)))
                  .toList(),
              onChanged: (d) => d != null ? _onDimensionChanged(d) : null,
            ),

            const SizedBox(height: 24),
            const Text('From', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButton<Unit>(
              isExpanded: true,
              value: _fromUnit,
              items: _currentUnits.map((u) => DropdownMenuItem(value: u, child: Text(u.label))).toList(),
              onChanged: (u) => setState(() => _fromUnit = u!),
            ),
            const SizedBox(height: 24),
            const Text('To', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
            const SizedBox(height: 8),
            DropdownButton<Unit>(
              isExpanded: true,
              value: _toUnit,
              items: _currentUnits.map((u) => DropdownMenuItem(value: u, child: Text(u.label))).toList(),
              onChanged: (u) => setState(() => _toUnit = u!),
            ),

            const SizedBox(height: 24),
            Center(child: ElevatedButton(onPressed: _convert, child: const Text('Convert'))),
            const SizedBox(height: 24),
            if (_result != null) Center(child: Text(_result!, style: const TextStyle(fontSize: 16))),
          ],
        ),
      ),
    );
  }
}
