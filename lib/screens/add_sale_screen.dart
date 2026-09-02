import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/venda.dart';

class AddSaleScreen extends StatefulWidget {
  const AddSaleScreen({super.key});

  @override
  State<AddSaleScreen> createState() => _AddSaleScreenState();
}

class _AddSaleScreenState extends State<AddSaleScreen> {
  final _valorController = TextEditingController();
  final _sequenciaController = TextEditingController();
  String _categoriaSelecionada = 'Óculos Completo';
  DateTime _dataSelecionada = DateTime.now();

  final List<String> _categorias = [
    'Óculos Completo',
    'Armação',
    'Lente',
    'Óculos de Sol',
    'Lente de Contato',
    'Outros',
  ];

  Future<void> _selecionarData(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (picked != null && picked != _dataSelecionada) {
      setState(() {
        _dataSelecionada = DateTime(
          picked.year,
          picked.month,
          picked.day,
          DateTime.now().hour,
          DateTime.now().minute,
        );
      });
    }
  }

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
      data: _dataSelecionada, // Utiliza a data escolhida pelo usuário
      categoria: _categoriaSelecionada,
      sequencia: _sequenciaController.text.trim().isNotEmpty
          ? _sequenciaController.text.trim()
          : null, // Salva o número da sequência se preenchido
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
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Campo de Valor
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

            // Novo Campo: Número de Sequência
            TextField(
              controller: _sequenciaController,
              keyboardType: TextInputType.text,
              decoration: const InputDecoration(
                labelText: 'Nº Sequência (Sistema Externo)',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.confirmation_number_outlined),
              ),
            ),
            const SizedBox(height: 20),

            // Novo Campo: Seletor de Data
            InkWell(
              onTap: () => _selecionarData(context),
              child: InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Data da Venda',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.calendar_today),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      DateFormat('dd/MM/yyyy').format(_dataSelecionada),
                      style: const TextStyle(fontSize: 16),
                    ),
                    const Icon(Icons.arrow_drop_down),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),

            const Text(
              'Categoria do Produto:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 10),
            DropdownButtonFormField<String>(
              value: _categoriaSelecionada,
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
