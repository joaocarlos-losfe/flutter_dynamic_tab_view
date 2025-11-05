import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tab_view/widgets/tab_view_widget.dart';

class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});

  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  int _selectedMonth = 1;

  final months = const [
    "Janeiro",
    "Fevereiro",
    "Março",
    "Abril",
    "Maio",
    "Junho",
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Relatórios", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 20),
          DropdownButton<int>(
            value: _selectedMonth,
            onChanged: (v) => setState(() => _selectedMonth = v ?? 1),
            items: List.generate(
              months.length,
              (i) => DropdownMenuItem(value: i + 1, child: Text(months[i])),
            ),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: 10,
              itemBuilder: (context, i) => ListTile(
                leading: const Icon(Icons.insert_drive_file),
                title: Text("Relatório $_selectedMonth-${i + 1}"),
                subtitle: Text("Resumo do relatório ${i + 1}"),
                trailing: IconButton(
                  icon: const Icon(Icons.open_in_new),
                  onPressed: () {
                    context.read<TabViewWidgetProvider>().openNewTab(
                      "Detalhe Relatório ${i + 1}",
                      Icons.description,
                    );
                  },
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
