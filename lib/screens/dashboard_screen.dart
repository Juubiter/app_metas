import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_gauges/gauges.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'dart:math' as math;
import '../models/venda.dart';
import 'settings_screen.dart';
import 'add_sale_screen.dart';
import 'monthly_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  double totalVendido = 0.0;
  int vendasDoMes = 0; // NOVO: Variável para contar as vendas do mês

  double metaBronze = 42500.0;
  double metaPrata = 51000.0;
  double metaOuro = 55250.0;

  double comissaoBase = 0.0300;
  double comissaoBronze = 0.0350;
  double comissaoPrata = 0.0375;
  double comissaoOuro = 0.0400;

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

    List<String> vendasString = prefs.getStringList('vendas') ?? [];
    DateTime agora = DateTime.now();
    double somaDoMes = 0.0;
    int contadorVendas = 0; // NOVO: Contador local

    for (String item in vendasString) {
      Venda v = Venda.fromJson(item);
      if (v.data.year == agora.year && v.data.month == agora.month) {
        somaDoMes += v.valor;
        contadorVendas++; // NOVO: Incrementa a cada venda no mês
      }
    }

    setState(() {
      metaBronze = bronze;
      metaPrata = prata;
      metaOuro = ouro;

      comissaoBase = cBase;
      comissaoBronze = cBronze;
      comissaoPrata = cPrata;
      comissaoOuro = cOuro;

      totalVendido = somaDoMes;
      vendasDoMes = contadorVendas; // NOVO: Atualiza o estado
    });
  }

  // NOVO: Cálculo do Ticket Médio
  double get ticketMedio {
    if (vendasDoMes > 0) {
      return totalVendido / vendasDoMes;
    }
    return 0.0;
  }

  Color get corDoProgresso {
    if (totalVendido >= metaOuro) return Colors.amber;
    if (totalVendido >= metaPrata) return const Color(0xFFC0C0C0);
    if (totalVendido >= metaBronze) return const Color(0xFFCD7F32);
    return Colors.blue;
  }

  double get proximaMeta {
    if (totalVendido < metaBronze) return metaBronze;
    if (totalVendido < metaPrata) return metaPrata;
    return metaOuro;
  }

  String get nomeProximaMeta {
    if (totalVendido < metaBronze) return 'Bronze';
    if (totalVendido < metaPrata) return 'Prata';
    if (totalVendido < metaOuro) return 'Ouro';
    return 'Concluído!';
  }

  double get quantoFalta {
    double restante = proximaMeta - totalVendido;
    return restante > 0 ? restante : 0.0;
  }

  int get diaAtual => DateTime.now().day;

  int get totalDiasNoMes {
    DateTime agora = DateTime.now();
    return DateTime(agora.year, agora.month + 1, 0).day;
  }

  int get diasRestantesNoMes {
    int dias = (totalDiasNoMes - diaAtual) + 1;
    return dias > 0 ? dias : 1;
  }

  double get valorPorDiaNecessario {
    return quantoFalta / diasRestantesNoMes;
  }

  double get porcentagemComissao {
    if (totalVendido >= metaOuro) return comissaoOuro;
    if (totalVendido >= metaPrata) return comissaoPrata;
    if (totalVendido >= metaBronze) return comissaoBronze;
    return comissaoBase;
  }

  double get valorComissao {
    return totalVendido * porcentagemComissao;
  }

  String get textoPorcentagemComissao {
    return '${(porcentagemComissao * 100).toStringAsFixed(2).replaceAll('.', ',')}%';
  }

  // --- CÁLCULOS DA PROJEÇÃO REALISTA & RITMO ---

  double get mediaDiariaAtual {
    return totalVendido / (diaAtual > 0 ? diaAtual : 1);
  }

  double get projecaoFinal {
    return mediaDiariaAtual * totalDiasNoMes;
  }

  String get nivelProjetado {
    if (projecaoFinal >= metaOuro) return 'Ouro 🏆';
    if (projecaoFinal >= metaPrata) return 'Prata 🥈';
    if (projecaoFinal >= metaBronze) return 'Bronze 🥉';
    return 'Abaixo do Bronze';
  }

  Color get corNivelProjetado {
    if (projecaoFinal >= metaOuro) return Colors.amber;
    if (projecaoFinal >= metaPrata) return const Color(0xFFC0C0C0);
    if (projecaoFinal >= metaBronze) return const Color(0xFFCD7F32);
    return Colors.grey;
  }

  // Lógica do Indicador de Ritmo
  String get textoStatusRitmo {
    if (totalVendido >= metaOuro) return 'Meta Máxima Batida!';

    double pctTempoDecorrido = diaAtual / totalDiasNoMes;
    double pctMetaAtingida = proximaMeta > 0
        ? (totalVendido / proximaMeta)
        : 1.0;

    if (pctMetaAtingida >= pctTempoDecorrido + 0.05) {
      return 'Acima do Ritmo 🚀';
    } else if (pctMetaAtingida >= pctTempoDecorrido) {
      return 'No Ritmo 🎯';
    } else {
      return 'Abaixo do Ritmo ⚠️';
    }
  }

  Color get corStatusRitmo {
    if (totalVendido >= metaOuro) return Colors.amber.shade700;

    double pctTempoDecorrido = diaAtual / totalDiasNoMes;
    double pctMetaAtingida = proximaMeta > 0
        ? (totalVendido / proximaMeta)
        : 1.0;

    if (pctMetaAtingida >= pctTempoDecorrido) {
      return Colors.green;
    } else {
      return Colors.orange.shade800;
    }
  }

  IconData get iconeStatusRitmo {
    if (totalVendido >= metaOuro) return Icons.emoji_events;

    double pctTempoDecorrido = diaAtual / totalDiasNoMes;
    double pctMetaAtingida = proximaMeta > 0
        ? (totalVendido / proximaMeta)
        : 1.0;

    if (pctMetaAtingida >= pctTempoDecorrido) {
      return Icons.trending_up;
    } else {
      return Icons.trending_down;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bool metaMaximaConcluida = totalVendido >= metaOuro;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metas e Comissões'),
        centerTitle: true,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (opcao) async {
              if (opcao == 'historico_mensal') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const MonthlyHistoryScreen(),
                  ),
                );
                _carregarDados();
              } else if (opcao == 'configuracoes') {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SettingsScreen(),
                  ),
                );
                _carregarDados();
              }
            },
            itemBuilder: (BuildContext context) => <PopupMenuEntry<String>>[
              PopupMenuItem<String>(
                value: 'historico_mensal',
                child: Row(
                  children: [
                    Icon(
                      Icons.calendar_month,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    const SizedBox(width: 12),
                    const Text('Histórico'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              PopupMenuItem<String>(
                value: 'configuracoes',
                child: Row(
                  children: [
                    Icon(
                      Icons.settings,
                      color: isDark ? Colors.white70 : Colors.black54,
                    ),
                    const SizedBox(width: 12),
                    const Text('Configurações'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20.0),
          child: Column(
            children: [
              const SizedBox(height: 10),

              // Gauge
              SizedBox(
                height: 270,
                child: SfRadialGauge(
                  axes: <RadialAxis>[
                    RadialAxis(
                      minimum: 0,
                      maximum: metaOuro,
                      startAngle: 270,
                      endAngle: 270,
                      showLabels: false,
                      showTicks: false,
                      axisLineStyle: AxisLineStyle(
                        thickness: 0.14,
                        thicknessUnit: GaugeSizeUnit.factor,
                        color: isDark
                            ? Colors.grey.shade800
                            : Colors.grey.shade200,
                      ),
                      pointers: <GaugePointer>[
                        RangePointer(
                          value: math.min(totalVendido, metaOuro),
                          width: 0.14,
                          sizeUnit: GaugeSizeUnit.factor,
                          color: corDoProgresso,
                          cornerStyle: CornerStyle.bothFlat,
                        ),
                      ],
                      annotations: <GaugeAnnotation>[
                        GaugeAnnotation(
                          positionFactor: 0.0,
                          widget: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                _currencyFormat.format(totalVendido),
                                style: TextStyle(
                                  fontSize: 26,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : Colors.black87,
                                ),
                              ),
                              Text(
                                'Total Vendido',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // NOVO: Linha de Cards para Vendas e Ticket Médio
              Row(
                children: [
                  Expanded(
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            Text(
                              'Vendas no Mês',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              vendasDoMes.toString(),
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Card(
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          children: [
                            Text(
                              'Ticket Médio',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.grey.shade400
                                    : Colors.grey,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _currencyFormat.format(ticketMedio),
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                                color: isDark
                                    ? Colors.orangeAccent
                                    : Colors.orange.shade700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              // Card da Comissão Atual
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 12.0,
                    horizontal: 16.0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Comissão Atual ($textoPorcentagemComissao)',
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.grey.shade400
                                  : Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _currencyFormat.format(valorComissao),
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: totalVendido >= metaBronze
                                  ? Colors.green
                                  : (isDark
                                        ? Colors.lightGreenAccent
                                        : Colors.green.shade700),
                            ),
                          ),
                        ],
                      ),
                      Icon(
                        Icons.payments_outlined,
                        color: totalVendido >= metaBronze
                            ? Colors.green
                            : (isDark
                                  ? Colors.lightGreenAccent
                                  : Colors.green.shade700),
                        size: 28,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Card de Metas / Comemoração
              if (metaMaximaConcluida)
                Card(
                  elevation: 2,
                  color: isDark
                      ? const Color(0xFF2D2300)
                      : const Color(0xFFFFF8E1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                    side: BorderSide(
                      color: isDark
                          ? Colors.amber.shade700
                          : Colors.amber.shade300,
                    ),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14.0,
                      horizontal: 16.0,
                    ),
                    child: Row(
                      children: [
                        const Text('🏆', style: TextStyle(fontSize: 32)),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Todas as Metas Batidas!',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.amber.shade300
                                      : const Color(0xFF8D6E00),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                'Parabéns! Você alcançou o nível Ouro e garantiu a comissão máxima de $textoPorcentagemComissao.',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey.shade300
                                      : Colors.black87,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                Row(
                  children: [
                    Expanded(
                      child: Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            children: [
                              Text(
                                'Falta para Meta ($nomeProximaMeta)',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currencyFormat.format(quantoFalta),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            children: [
                              Text(
                                'Meta Diária ($diasRestantesNoMes ${diasRestantesNoMes == 1 ? 'dia' : 'dias'})',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.grey.shade400
                                      : Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currencyFormat.format(valorPorDiaNecessario),
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.lightBlueAccent
                                      : Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

              const SizedBox(height: 10),

              // NOVO CARD: PROJEÇÃO & RITMO DO MÊS (Sem a linha da comissão projetada)
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            children: [
                              Icon(
                                Icons.auto_graph,
                                color: isDark
                                    ? Colors.lightBlueAccent
                                    : Colors.blue,
                              ),
                              const SizedBox(width: 8),
                              const Text(
                                'Projeção do Mês',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: corStatusRitmo.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: corStatusRitmo.withValues(alpha: 0.5),
                                width: 1,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  iconeStatusRitmo,
                                  size: 14,
                                  color: corStatusRitmo,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  textoStatusRitmo,
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                    color: corStatusRitmo,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Média Diária',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _currencyFormat.format(mediaDiariaAtual),
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  '($diaAtualº de $totalDiasNoMes dias)',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? Colors.grey.shade500
                                        : Colors.grey.shade500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            height: 38,
                            width: 1,
                            color: isDark
                                ? Colors.grey.shade800
                                : Colors.grey.shade300,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Estimativa Final',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: isDark
                                        ? Colors.grey.shade400
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  _currencyFormat.format(projecaoFinal),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                    color: isDark
                                        ? Colors.white
                                        : Colors.black87,
                                  ),
                                ),
                                Text(
                                  'Previsto: $nivelProjetado',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: corNivelProjetado,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final resultado = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddSaleScreen()),
          );
          if (resultado == true) {
            _carregarDados();
          }
        },
        icon: const Icon(Icons.add),
        label: const Text('Nova Venda'),
      ),
    );
  }
}
