import 'package:flutter/material.dart';
import 'package:tab_view/pages/dashboard_page.dart';
import 'package:tab_view/pages/home_page.dart';
import 'package:tab_view/pages/reports_page.dart';
import 'package:tab_view/pages/settings_page.dart';
import 'package:tab_view/pages/users_page.dart';
import 'package:tab_view/widgets/tab_view_widget.dart';

///  Exemplo completo de uso do componente CustomTabView
///  Autor: João Carlos de Sousa Fé
///  Data: 05/nov/2025
///
///  Demonstração prática de um layout com abas dinâmicas:
///  - A aba inicial (HomePage)
///  - Abertura de novas abas dinamicamente (Dashboard, Configurações, etc.)
///  - Preservação de estado entre as abas (usando AutomaticKeepAliveClientMixin)
///  - Criação automática de páginas com base no título recebido

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Custom TabView',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        scaffoldBackgroundColor: Colors.grey.shade100,
      ),
      home: TabViewWidget(
        initialPage: const HomePage(),
        initialPageIcon: Icons.draw_outlined,
        initialPageTitle: "Pagina principal",
        maxTotalTabs: 4, // numero maximo de tabs permitido
        /// Define qual página abrir quando uma nova aba é solicitada
        onNewTab: (title, icon) {
          switch (title) {
            case "Dashboard":
              return const DashboardPage();
            case "Configurações":
              return const SettingsPage();
            case "Relatórios":
              return const ReportsPage();
            case "Usuários":
              return const UsersPage();
            default:
              return const Center(child: Text("Default"));
          }
        },
        backgroundColor: Colors.grey.shade100,
        tabColor: Colors.blue,
      ),
    );
  }
}
