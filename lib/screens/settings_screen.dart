import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/venda.dart';

import '../main.dart';
import 'goals_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _isDarkMode = false;

  @override
  void initState() {
    super.initState();
    _carregarTema();
  }

  Future<void> _carregarTema() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isDarkMode = prefs.getBool('isDarkMode') ?? false;
    });
  }

  Future<void> _alternarTema(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isDarkMode', value);
    setState(() {
      _isDarkMode = value;
    });
    themeNotifier.value = value ? ThemeMode.dark : ThemeMode.light;
  }

  void _abrirOpcoesLimpeza() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Limpar Histórico',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Escolha o período que deseja excluir:',
                  style: TextStyle(color: Colors.grey, fontSize: 13),
                ),
                const SizedBox(height: 12),
                ListTile(
                  leading: const Icon(Icons.today, color: Colors.blue),
                  title: const Text('De um dia específico'),
                  onTap: () {
                    Navigator.pop(context);
                    _limparPorDia();
                  },
                ),
                ListTile(
                  leading: const Icon(
                    Icons.calendar_month,
                    color: Colors.orange,
                  ),
                  title: const Text('De um mês específico'),
                  onTap: () {
                    Navigator.pop(context);
                    _limparPorMes();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.date_range, color: Colors.purple),
                  title: const Text('De um ano específico'),
                  onTap: () {
                    Navigator.pop(context);
                    _limparPorAno();
                  },
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.delete_forever, color: Colors.red),
                  title: const Text(
                    'Apagar Todo o Histórico',
                    style: TextStyle(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _limparTudo();
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _filtrarERemover(
    bool Function(Venda venda) condicaoParaRemover,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> vendasString = prefs.getStringList('vendas') ?? [];

    int totalAntes = vendasString.length;
    List<Venda> lista = vendasString
        .map((item) => Venda.fromJson(item))
        .toList();

    lista.removeWhere(condicaoParaRemover);

    List<String> atualizadas = lista.map((v) => v.toJson()).toList();
    await prefs.setStringList('vendas', atualizadas);

    int removidas = totalAntes - atualizadas.length;

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$removidas venda(s) removida(s).')),
      );
    }
  }

  Future<void> _limparPorDia() async {
    DateTime? dataSelecionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (dataSelecionada != null) {
      await _filtrarERemover(
        (v) =>
            v.data.year == dataSelecionada.year &&
            v.data.month == dataSelecionada.month &&
            v.data.day == dataSelecionada.day,
      );
    }
  }

  Future<void> _limparPorMes() async {
    DateTime? dataSelecionada = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
      helpText: 'Selecione qualquer dia do mês desejado',
    );

    if (dataSelecionada != null) {
      await _filtrarERemover(
        (v) =>
            v.data.year == dataSelecionada.year &&
            v.data.month == dataSelecionada.month,
      );
    }
  }

  Future<void> _limparPorAno() async {
    showDialog(
      context: context,
      builder: (context) {
        int anoSelecionado = DateTime.now().year;
        return AlertDialog(
          title: const Text('Selecionar Ano'),
          content: SizedBox(
            height: 200,
            width: 300,
            child: YearPicker(
              firstDate: DateTime(2020),
              lastDate: DateTime(2100),
              selectedDate: DateTime(anoSelecionado),
              onChanged: (DateTime dateTime) {
                Navigator.pop(context);
                _filtrarERemover((v) => v.data.year == dateTime.year);
              },
            ),
          ),
        );
      },
    );
  }

  Future<void> _limparTudo() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Apagar Tudo?'),
        content: const Text(
          'Esta ação excluirá permanentemente todas as vendas salvas.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir Tudo'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('vendas');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Todo o histórico foi apagado.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configurações'), centerTitle: true),
      body: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Metas',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.flag_outlined),
            title: const Text('Metas e Porcentagens'),
            subtitle: const Text('Ajuste os valores das metas e comissões'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const GoalsScreen()),
              );
            },
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Aparência',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.dark_mode_outlined),
            title: const Text('Modo Escuro'),
            subtitle: const Text('Alternar entre tema claro e escuro'),
            value: _isDarkMode,
            onChanged: _alternarTema,
          ),
          const Divider(),
          const Padding(
            padding: EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(
              'Gerenciamento de Dados',
              style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.delete_outline, color: Colors.red),
            title: const Text(
              'Limpar Histórico de Vendas',
              style: TextStyle(color: Colors.red),
            ),
            subtitle: const Text('Apagar por dia, mês, ano ou tudo'),
            onTap: _abrirOpcoesLimpeza,
          ),
        ],
      ),
    );
  }
}
