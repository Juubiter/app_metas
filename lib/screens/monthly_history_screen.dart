import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import '../models/venda.dart';

class MesHistoricoData {
  final int ano;
  final int mes;
  final double totalVendido;
  final double comissaoGanha;
  final List<Venda> vendas;
  final Map<String, double> vendasPorCategoria;

  MesHistoricoData({
    required this.ano,
    required this.mes,
    required this.totalVendido,
    required this.comissaoGanha,
    required this.vendas,
    required this.vendasPorCategoria,
  });

  String get nomeMes {
    const meses = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return '${meses[mes - 1]} / $ano';
  }
}

class MonthlyHistoryScreen extends StatefulWidget {
  const MonthlyHistoryScreen({super.key});

  @override
  State<MonthlyHistoryScreen> createState() => _MonthlyHistoryScreenState();
}

class _MonthlyHistoryScreenState extends State<MonthlyHistoryScreen> {
  bool _isLoading = true;
  List<MesHistoricoData> _historicoMeses = [];

  final NumberFormat _currencyFormat = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: 'R\$',
  );

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    final prefs = await SharedPreferences.getInstance();

    final bronze = prefs.getDouble('metaBronze') ?? 42500.0;
    final prata = prefs.getDouble('metaPrata') ?? 51000.0;
    final ouro = prefs.getDouble('metaOuro') ?? 55250.0;

    final cBase = (prefs.getDouble('comissaoBase') ?? 3.0) / 100.0;
    final cBronze = (prefs.getDouble('comissaoBronze') ?? 3.5) / 100.0;
    final cPrata = (prefs.getDouble('comissaoPrata') ?? 3.75) / 100.0;
    final cOuro = (prefs.getDouble('comissaoOuro') ?? 4.0) / 100.0;

    final List<String> vendasString = prefs.getStringList('vendas') ?? [];

    Map<String, List<Venda>> agrupadoPorMes = {};

    for (String str in vendasString) {
      try {
        Venda v = Venda.fromJson(str);
        String chave =
            '${v.data.year}-${v.data.month.toString().padLeft(2, '0')}';
        agrupadoPorMes.putIfAbsent(chave, () => []).add(v);
      } catch (_) {}
    }

    List<MesHistoricoData> listaResultado = [];

    agrupadoPorMes.forEach((chave, vendas) {
      List<String> partes = chave.split('-');
      int ano = int.parse(partes[0]);
      int mes = int.parse(partes[1]);

      vendas.sort((a, b) => b.data.compareTo(a.data));

      double totalVendido = vendas.fold(0.0, (sum, v) => sum + v.valor);

      double pct;
      if (totalVendido >= ouro) {
        pct = cOuro;
      } else if (totalVendido >= prata) {
        pct = cPrata;
      } else if (totalVendido >= bronze) {
        pct = cBronze;
      } else {
        pct = cBase;
      }

      double comissao = totalVendido * pct;

      Map<String, double> porCat = {};
      for (var v in vendas) {
        String cat = (v.categoria != null && v.categoria!.trim().isNotEmpty)
            ? v.categoria!
            : 'Geral';
        porCat[cat] = (porCat[cat] ?? 0.0) + v.valor;
      }

      listaResultado.add(
        MesHistoricoData(
          ano: ano,
          mes: mes,
          totalVendido: totalVendido,
          comissaoGanha: comissao,
          vendas: vendas,
          vendasPorCategoria: porCat,
        ),
      );
    });

    listaResultado.sort((a, b) {
      int compAno = b.ano.compareTo(a.ano);
      if (compAno != 0) return compAno;
      return b.mes.compareTo(a.mes);
    });

    if (mounted) {
      setState(() {
        _historicoMeses = listaResultado;
        _isLoading = false;
      });
    }
  }

  Future<void> _excluirVenda(Venda vendaParaExcluir) async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> vendasString = prefs.getStringList('vendas') ?? [];

    vendasString.removeWhere((str) {
      try {
        Venda v = Venda.fromJson(str);
        if (vendaParaExcluir.id != null && v.id != null) {
          return v.id == vendaParaExcluir.id;
        }
        return v.data.isAtSameMomentAs(vendaParaExcluir.data) &&
            v.valor == vendaParaExcluir.valor;
      } catch (_) {
        return false;
      }
    });

    await prefs.setStringList('vendas', vendasString);
    await _carregarDados();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Venda removida com sucesso!'),
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _confirmarExclusao(Venda venda) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir Venda'),
        content: Text(
          'Deseja realmente remover esta venda de ${_currencyFormat.format(venda.valor)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              _excluirVenda(venda);
            },
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  void _exibirResumoCategoria(BuildContext context, MesHistoricoData dadosMes) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Container(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.pie_chart,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Resumo por Categoria',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: isDark ? Colors.white : Colors.black87,
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              Text(
                dadosMes.nomeMes,
                style: TextStyle(
                  fontSize: 13,
                  color: isDark ? Colors.grey[400] : Colors.grey[600],
                ),
              ),
              const Divider(height: 24),
              if (dadosMes.vendasPorCategoria.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Text('Nenhuma categoria registrada.'),
                )
              else
                Flexible(
                  child: ListView(
                    shrinkWrap: true,
                    children: dadosMes.vendasPorCategoria.entries.map((entry) {
                      final pct = dadosMes.totalVendido > 0
                          ? (entry.value / dadosMes.totalVendido)
                          : 0.0;
                      return Padding(
                        padding: const EdgeInsets.symmetric(vertical: 8.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  entry.key,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '${_currencyFormat.format(entry.value)} (${(pct * 100).toStringAsFixed(1)}%)',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: pct,
                                minHeight: 8,
                                backgroundColor: isDark
                                    ? Colors.grey[800]
                                    : Colors.grey[200],
                                color: Theme.of(context).colorScheme.primary,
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      appBar: AppBar(title: const Text('Histórico Mensal')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _historicoMeses.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.history,
                    size: 64,
                    color: isDark ? Colors.grey[600] : Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Nenhuma venda registrada no histórico.',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _historicoMeses.length,
              itemBuilder: (context, index) {
                final dadosMes = _historicoMeses[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 16),
                  clipBehavior: Clip.antiAlias,
                  elevation: 1,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                    side: BorderSide(
                      color: isDark
                          ? Colors.grey.shade800
                          : Colors.grey.shade300,
                      width: 1,
                    ),
                  ),
                  child: Theme(
                    data: Theme.of(
                      context,
                    ).copyWith(dividerColor: Colors.transparent),
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.primary.withValues(alpha: 0.1),
                        child: Icon(
                          Icons.calendar_today,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      title: Text(
                        dadosMes.nomeMes,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Text(
                        'Total: ${_currencyFormat.format(dadosMes.totalVendido)}',
                        style: TextStyle(
                          color: isDark ? Colors.grey[300] : Colors.grey[700],
                        ),
                      ),
                      trailing: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            _currencyFormat.format(dadosMes.comissaoGanha),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                              color: Color(0xFF10B981),
                            ),
                          ),
                          const Text(
                            'Comissão',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                        ],
                      ),
                      children: [
                        Divider(
                          height: 1,
                          color: isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade200,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Vendas (${dadosMes.vendas.length})',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[700],
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    _exibirResumoCategoria(context, dadosMes),
                                icon: const Icon(Icons.pie_chart, size: 16),
                                label: const Text('Resumo'),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  minimumSize: Size.zero,
                                  tapTargetSize:
                                      MaterialTapTargetSize.shrinkWrap,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Divider(
                          height: 1,
                          color: isDark
                              ? Colors.grey.shade800
                              : Colors.grey.shade200,
                        ),
                        ListView.separated(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: dadosMes.vendas.length,
                          separatorBuilder: (context, i) => Divider(
                            height: 1,
                            indent: 16,
                            endIndent: 16,
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade200,
                          ),
                          itemBuilder: (context, vIndex) {
                            final venda = dadosMes.vendas[vIndex];
                            final String titulo =
                                (venda.descricao != null &&
                                    venda.descricao!.trim().isNotEmpty)
                                ? venda.descricao!
                                : (venda.categoria != null &&
                                      venda.categoria!.trim().isNotEmpty)
                                ? venda.categoria!
                                : 'Venda #${dadosMes.vendas.length - vIndex}';

                            // Tratamento da sequência para exibir no subtítulo
                            final String infoSequencia =
                                (venda.sequencia != null &&
                                    venda.sequencia!.trim().isNotEmpty)
                                ? 'Seq: ${venda.sequencia} • '
                                : '';

                            final String itemKey =
                                venda.id ??
                                '${venda.data.millisecondsSinceEpoch}_$vIndex';

                            return Dismissible(
                              key: Key(itemKey),
                              direction: DismissDirection.endToStart,
                              confirmDismiss: (direction) async {
                                _confirmarExclusao(venda);
                                return false;
                              },
                              background: Container(
                                color: Colors.red.shade400,
                                alignment: Alignment.centerRight,
                                padding: const EdgeInsets.only(right: 16),
                                child: const Icon(
                                  Icons.delete,
                                  color: Colors.white,
                                ),
                              ),
                              child: ListTile(
                                dense: true,
                                title: Text(
                                  titulo,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                                subtitle: Text(
                                  '$infoSequencia${venda.categoria ?? "Geral"} • ${DateFormat('dd/MM/yyyy').format(venda.data)}',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      _currencyFormat.format(venda.valor),
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 14,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    IconButton(
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        color: Colors.redAccent,
                                        size: 20,
                                      ),
                                      onPressed: () =>
                                          _confirmarExclusao(venda),
                                      tooltip: 'Excluir Venda',
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
