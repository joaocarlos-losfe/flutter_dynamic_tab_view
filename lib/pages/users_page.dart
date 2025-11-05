import 'package:flutter/material.dart';

class UsersPage extends StatefulWidget {
  const UsersPage({super.key});

  @override
  State<UsersPage> createState() => _UsersPageState();
}

class _UsersPageState extends State<UsersPage> {
  final List<String> users = ["Ana", "Bruno", "Carlos", "Daniela"];
  final TextEditingController controller = TextEditingController();

  void _addUser() {
    if (controller.text.trim().isEmpty) return;
    setState(() {
      users.add(controller.text.trim());
      controller.clear();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text("Usuários", style: Theme.of(context).textTheme.headlineSmall),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  decoration: const InputDecoration(labelText: "Novo usuário"),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _addUser,
                child: const Text("Adicionar"),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: ListView.builder(
              itemCount: users.length,
              itemBuilder: (context, i) => ListTile(
                leading: const Icon(Icons.person),
                title: Text(users[i]),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
