import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/venda.dart';

class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({super.key});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final _valorController = TextEditingController();
  String _categoriaSelecionada = 'Óculos Completo';

  final List<String> _categorias = [
    'Óculos Completo',
    'Armação',
    'Lente',
    'Óculos de Sol',
    'Lente de Contato',
    'Outros',
  ];

  Future<void> _salvarVenda() async {
    final texto = _valorController.text.replaceAll(',', '.');
    final valor = double.tryParse(texto);

    if (valor == null || valor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor, informe um valor válido.')),
      );
      return;
    }

    final novaVenda = Venda(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      valor: valor,
      data: DateTime.now(),
      categoria: _categoriaSelecionada,
    );

    final prefs = await SharedPreferences.getInstance();
    List<String> vendasString = prefs.getStringList('vendas') ?? [];
    vendasString.add(novaVenda.toJson());
    await prefs.setStringList('vendas', vendasString);

    if (mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar Nova Venda')),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _valorController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              autofocus: true,
              decoration: const InputDecoration(
                labelText: 'Valor da Venda (R\$)',
                border: OutlineInputBorder(),
                prefixText: 'R\$ ',
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Categoria do Produto:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              initialValue: _categoriaSelecionada,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 15,
                ),
              ),
              items: _categorias.map((cat) {
                return DropdownMenuItem(value: cat, child: Text(cat));
              }).toList(),
              onChanged: (novoValor) {
                if (novoValor != null) {
                  setState(() {
                    _categoriaSelecionada = novoValor;
                  });
                }
              },
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _salvarVenda,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Salvar Venda', style: TextStyle(fontSize: 18)),
            ),
          ],
        ),
      ),
    );
  }
}
