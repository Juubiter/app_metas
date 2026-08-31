import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/venda.dart';

class MonthlyHistoryScreen extends StatefulWidget {
  const MonthlyHistoryScreen({super.key});

  @override
  State<MonthlyHistoryScreen> createState() => _MonthlyHistoryScreenState();
}

class _MonthlyHistoryScreenState extends State<MonthlyHistoryScreen> {
  DateTime _dataSelecionada = DateTime.now();
  List<Venda> _vendasDoMes = [];
  Map<String, double> _totaisPorCategoria = {};
  double _faturamentoTotal = 0.0;

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
  );
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy - HH:mm');

  @override
  void initState() {
    super.initState();
    _carregarVendas();
  }

  Future<void> _carregarVendas() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> vendasString = prefs.getStringList('vendas') ?? [];

    List<Venda> todasVendas = vendasString
        .map((item) => Venda.fromJson(item))
        .toList();

    List<Venda> doMes = todasVendas.where((v) {
      return v.data.year == _dataSelecionada.year &&
          v.data.month == _dataSelecionada.month;
    }).toList();

    doMes.sort((a, b) => b.data.compareTo(a.data));

    double soma = 0.0;
    Map<String, double> totaisCat = {};

    for (var v in doMes) {
      soma += v.valor;
      totaisCat[v.categoria] = (totaisCat[v.categoria] ?? 0.0) + v.valor;
    }

    setState(() {
      _vendasDoMes = doMes;
      _faturamentoTotal = soma;
      _totaisPorCategoria = totaisCat;
    });
  }

  Future<void> _deletarVenda(Venda vendaParaDeletar) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> vendasString = prefs.getStringList('vendas') ?? [];

    int indexParaRemover = -1;
    for (int i = 0; i < vendasString.length; i++) {
      Venda v = Venda.fromJson(vendasString[i]);
      if (v.valor == vendaParaDeletar.valor &&
          v.categoria == vendaParaDeletar.categoria &&
          v.data.millisecondsSinceEpoch ==
              vendaParaDeletar.data.millisecondsSinceEpoch) {
        indexParaRemover = i;
        break;
      }
    }

    if (indexParaRemover != -1) {
      vendasString.removeAt(indexParaRemover);
      await prefs.setStringList('vendas', vendasString);
      _carregarVendas();
    }
  }

  void _confirmarExclusao(Venda venda) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          contentPadding: const EdgeInsets.fromLTRB(24, 20, 24, 24),
          title: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.delete_forever_rounded,
                  color: Colors.red.shade600,
                  size: 32,
                ),
              ),
              const SizedBox(height: 16),
              const Text(
                'Excluir Venda?',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          content: Text.rich(
            TextSpan(
              text: 'Tem certeza que deseja apagar a venda de ',
              style: TextStyle(color: Colors.grey.shade700, fontSize: 15),
              children: [
                TextSpan(
                  text: _currencyFormat.format(venda.valor),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
                const TextSpan(text: '? Esta ação não poderá ser desfeita.'),
              ],
            ),
            textAlign: TextAlign.center,
          ),
          actionsAlignment: MainAxisAlignment.center,
          actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          actions: [
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      side: BorderSide(color: Colors.grey.shade300),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: Text(
                      'Cancelar',
                      style: TextStyle(
                        color: Colors.grey.shade800,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red.shade600,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                      _deletarVenda(venda);
                    },
                    child: const Text(
                      'Excluir',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  void _mudarMes(int incremento) {
    setState(() {
      _dataSelecionada = DateTime(
        _dataSelecionada.year,
        _dataSelecionada.month + incremento,
        1,
      );
    });
    _carregarVendas();
  }

  void _exibirTotaisPorCategoria() {
    final categoriasOrdenadas = _totaisPorCategoria.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Resumo por Categoria',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(),
              if (categoriasOrdenadas.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 20.0),
                  child: Center(
                    child: Text(
                      'Nenhuma venda registrada neste mês.',
                      style: TextStyle(color: Colors.grey),
                    ),
                  ),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: categoriasOrdenadas.map((entry) {
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              entry.key,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            Text(
                              _currencyFormat.format(entry.value),
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.green,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    String mes = DateFormat('MMMM', 'pt_BR').format(_dataSelecionada);
    mes = mes[0].toUpperCase() + mes.substring(1);
    String ano = DateFormat('yyyy', 'pt_BR').format(_dataSelecionada);
    String dataFormatada = '$mes - $ano';

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico'), centerTitle: true),
      body: Column(
        children: [
          // Seletor de Mês
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
            color: Theme.of(context).primaryColor.withOpacity(0.08),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.chevron_left),
                  onPressed: () => _mudarMes(-1),
                ),
                Text(
                  dataFormatada,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.chevron_right),
                  onPressed: () => _mudarMes(1),
                ),
              ],
            ),
          ),

          // Card de Resumo do Mês
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              elevation: 2,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Faturamento Total',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _currencyFormat.format(_faturamentoTotal),
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      height: 35,
                      width: 1,
                      color: Colors.grey.shade300,
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          const Text(
                            'Vendas Realizadas',
                            style: TextStyle(color: Colors.grey, fontSize: 13),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${_vendasDoMes.length}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.pie_chart_outline,
                        color: Colors.black54,
                      ),
                      tooltip: 'Categorias',
                      onPressed: _exibirTotaisPorCategoria,
                    ),
                  ],
                ),
              ),
            ),
          ),

          const Divider(height: 1),

          // Lista de Vendas
          Expanded(
            child: _vendasDoMes.isEmpty
                ? const Center(
                    child: Text(
                      'Nenhuma venda neste mês.',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _vendasDoMes.length,
                    itemBuilder: (context, index) {
                      final venda = _vendasDoMes[index];
                      return ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Theme.of(
                            context,
                          ).primaryColor.withOpacity(0.1),
                          child: Icon(
                            Icons.receipt_long_outlined,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                        title: Text(
                          _currencyFormat.format(venda.valor),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        subtitle: Text(
                          '${venda.categoria} • ${_dateFormat.format(venda.data)}',
                          style: const TextStyle(
                            color: Colors.grey,
                            fontSize: 13,
                          ),
                        ),
                        trailing: IconButton(
                          icon: const Icon(
                            Icons.delete_outline,
                            color: Colors.redAccent,
                          ),
                          tooltip: 'Excluir Venda',
                          onPressed: () => _confirmarExclusao(venda),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
