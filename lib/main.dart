import 'package:flutter/material.dart';
import 'package:intl/date_symbol_data_local.dart'; // Importação necessária
import 'screens/dashboard_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting(
    'pt_BR',
    null,
  ); // Inicializa a tradução de datas em pt_BR

  runApp(const MeuAppDeMetas());
}

class MeuAppDeMetas extends StatelessWidget {
  const MeuAppDeMetas({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Metas de Vendas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue, useMaterial3: true),
      home: const DashboardScreen(),
    );
  }
}
