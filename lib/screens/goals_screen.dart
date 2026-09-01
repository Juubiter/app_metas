import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

class GoalsScreen extends StatefulWidget {
  const GoalsScreen({super.key});

  @override
  State<GoalsScreen> createState() => _GoalsScreenState();
}

class _GoalsScreenState extends State<GoalsScreen> {
  final _formKey = GlobalKey<FormState>();

  final _baseController = TextEditingController();
  final _bronzeMetaController = TextEditingController();
  final _bronzePctController = TextEditingController();

  final _prataMetaController = TextEditingController();
  final _prataPctController = TextEditingController();

  final _ouroMetaController = TextEditingController();
  final _ouroPctController = TextEditingController();

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: '',
    decimalDigits: 2,
  );

  @override
  void initState() {
    super.initState();
    _carregarConfiguracoes();
  }

  String _formatarMoeda(double valor) {
    return _currencyFormat.format(valor).trim();
  }

  String _formatarPorcentagem(double valor) {
    return valor.toString().replaceAll('.', ',');
  }

  double _parseValor(String text) {
    String limpo = text
        .replaceAll('R\$', '')
        .replaceAll(' ', '')
        .replaceAll('.', '')
        .replaceAll(',', '.');
    return double.tryParse(limpo) ?? 0.0;
  }

  double _parsePorcentagem(String text) {
    String limpo = text
        .replaceAll('%', '')
        .replaceAll(' ', '')
        .replaceAll(',', '.');
    return double.tryParse(limpo) ?? 0.0;
  }

  Future<void> _carregarConfiguracoes() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _baseController.text = _formatarPorcentagem(
        prefs.getDouble('comissaoBase') ?? 3.0,
      );

      _bronzeMetaController.text = _formatarMoeda(
        prefs.getDouble('metaBronze') ?? 42500.0,
      );
      _bronzePctController.text = _formatarPorcentagem(
        prefs.getDouble('comissaoBronze') ?? 3.5,
      );

      _prataMetaController.text = _formatarMoeda(
        prefs.getDouble('metaPrata') ?? 51000.0,
      );
      _prataPctController.text = _formatarPorcentagem(
        prefs.getDouble('comissaoPrata') ?? 3.75,
      );

      _ouroMetaController.text = _formatarMoeda(
        prefs.getDouble('metaOuro') ?? 55250.0,
      );
      _ouroPctController.text = _formatarPorcentagem(
        prefs.getDouble('comissaoOuro') ?? 4.0,
      );
    });
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final prefs = await SharedPreferences.getInstance();

    await prefs.setDouble(
      'comissaoBase',
      _parsePorcentagem(_baseController.text),
    );

    await prefs.setDouble(
      'metaBronze',
      _parseValor(_bronzeMetaController.text),
    );
    await prefs.setDouble(
      'comissaoBronze',
      _parsePorcentagem(_bronzePctController.text),
    );

    await prefs.setDouble('metaPrata', _parseValor(_prataMetaController.text));
    await prefs.setDouble(
      'comissaoPrata',
      _parsePorcentagem(_prataPctController.text),
    );

    await prefs.setDouble('metaOuro', _parseValor(_ouroMetaController.text));
    await prefs.setDouble(
      'comissaoOuro',
      _parsePorcentagem(_ouroPctController.text),
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Metas e comissões salvas com sucesso!')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Metas e Comissões'), centerTitle: true),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16.0),
            children: [
              Text(
                'Comissão Inicial',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black87,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _baseController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Porcentagem Base',
                  suffixText: '%',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.percent),
                ),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Informe o valor' : null,
              ),

              const SizedBox(height: 20),

              const Text(
                'Nível Bronze',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFCD7F32),
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _bronzeMetaController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Meta Bronze',
                        prefixText: 'R\$ ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Informe' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _bronzePctController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Comissão',
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Informe' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              Text(
                'Nível Prata',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.grey.shade300 : Colors.grey.shade700,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _prataMetaController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Meta Prata',
                        prefixText: 'R\$ ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Informe' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _prataPctController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Comissão',
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Informe' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              const Text(
                'Nível Ouro',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.amber,
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    flex: 3,
                    child: TextFormField(
                      controller: _ouroMetaController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Meta Ouro',
                        prefixText: 'R\$ ',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Informe' : null,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: TextFormField(
                      controller: _ouroPctController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Comissão',
                        suffixText: '%',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) =>
                          value == null || value.isEmpty ? 'Informe' : null,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.save),
                label: const Text('Salvar Alterações'),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
