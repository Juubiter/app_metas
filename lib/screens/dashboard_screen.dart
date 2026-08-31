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

  double metaBronze = 42500.0;
  double metaPrata = 51000.0;
  double metaOuro = 55250.0;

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

    List<String> vendasString = prefs.getStringList('vendas') ?? [];
    DateTime agora = DateTime.now();
    double somaDoMes = 0.0;

    for (String item in vendasString) {
      Venda v = Venda.fromJson(item);
      if (v.data.year == agora.year && v.data.month == agora.month) {
        somaDoMes += v.valor;
      }
    }

    setState(() {
      metaBronze = bronze;
      metaPrata = prata;
      metaOuro = ouro;
      totalVendido = somaDoMes;
    });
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

  int get diasRestantesNoMes {
    DateTime agora = DateTime.now();
    int ultimoDiaDoMes = DateTime(agora.year, agora.month + 1, 0).day;
    int dias = (ultimoDiaDoMes - agora.day) + 1;
    return dias > 0 ? dias : 1;
  }

  double get valorPorDiaNecessario {
    return quantoFalta / diasRestantesNoMes;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Visão Geral'),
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
              const PopupMenuItem<String>(
                value: 'historico_mensal',
                child: Row(
                  children: [
                    Icon(Icons.calendar_month, color: Colors.black54),
                    SizedBox(width: 12),
                    Text('Histórico'),
                  ],
                ),
              ),
              const PopupMenuDivider(),
              const PopupMenuItem<String>(
                value: 'configuracoes',
                child: Row(
                  children: [
                    Icon(Icons.settings, color: Colors.black54),
                    SizedBox(width: 12),
                    Text('Configurações'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Expanded(
            child: SfRadialGauge(
              axes: <RadialAxis>[
                RadialAxis(
                  minimum: 0,
                  maximum: metaOuro,
                  startAngle: 270,
                  endAngle: 270,
                  showLabels: false,
                  showTicks: false,
                  axisLineStyle: const AxisLineStyle(
                    thickness: 0.15,
                    thicknessUnit: GaugeSizeUnit.factor,
                    color: Colors.black12,
                  ),
                  pointers: <GaugePointer>[
                    RangePointer(
                      value: math.min(totalVendido, metaOuro),
                      width: 0.15,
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
                            style: const TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Text(
                            'Total Vendido no Mês',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20.0,
              vertical: 10.0,
            ),
            child: Column(
              children: [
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
                                'Falta p/ Meta ($nomeProximaMeta)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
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
                                'Necessário / dia (${diasRestantesNoMes}d)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _currencyFormat.format(valorPorDiaNecessario),
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 70), // Espaço reservado para o FAB
              ],
            ),
          ),
        ],
      ),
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
