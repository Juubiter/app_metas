import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _bronzeController = TextEditingController();
  final _prataController = TextEditingController();
  final _ouroController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _carregarMetas();
  }

  // Busca as metas salvas ou carrega os valores padrão
  Future<void> _carregarMetas() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _bronzeController.text = (prefs.getDouble('metaBronze') ?? 42500.0)
          .toString();
      _prataController.text = (prefs.getDouble('metaPrata') ?? 51000.0)
          .toString();
      _ouroController.text = (prefs.getDouble('metaOuro') ?? 55250.0)
          .toString();
    });
  }

  // Salva os novos valores no celular
  Future<void> _salvarMetas() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(
      'metaBronze',
      double.tryParse(_bronzeController.text) ?? 42500.0,
    );
    await prefs.setDouble(
      'metaPrata',
      double.tryParse(_prataController.text) ?? 51000.0,
    );
    await prefs.setDouble(
      'metaOuro',
      double.tryParse(_ouroController.text) ?? 55250.0,
    );

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Metas atualizadas com sucesso!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuração de Metas')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: ListView(
          children: [
            TextField(
              controller: _bronzeController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Meta Bronze (R\$)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _prataController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Meta Prata (R\$)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _ouroController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Meta Ouro (R\$)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: _salvarMetas,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text(
                'Salvar Novas Metas',
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
