
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../settings_cubit.dart';
import '../settings_state.dart';

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: BlocBuilder<SettingsCubit, SettingsState>(
        builder: (context, settings) {
          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Text(
                'Appearance',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.palette_outlined),
                  title: const Text('Theme'),
                  subtitle: const Text('Choose your app appearance'),
                  trailing: DropdownButton<ThemeMode>(
                    value: settings.themeMode,
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('System'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Light'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Dark'),
                      ),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        context.read<SettingsCubit>().changeTheme(value);
                      }
                    },
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Text(
                'Reading Goal',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),

              Card(
                child: ListTile(
                  leading: const Icon(Icons.flag_outlined),
                  title: const Text('Annual reading goal'),
                  subtitle: Text(
                    'Your target: ${settings.annualGoal} books per year',
                  ),
                  trailing: IconButton(
                    tooltip: 'Change reading goal',
                    icon: const Icon(Icons.edit),
                    onPressed: () => _editGoal(
                      context,
                      settings.annualGoal,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              const Center(
                child: Text(
                  'BiblioPoche 📚',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const Center(
                child: Text('Customize your reading experience'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _editGoal(
    BuildContext context,
    int currentGoal,
  ) async {
    final goal = await showDialog<int>(
      context: context,
      builder: (_) => GoalDialog(currentGoal: currentGoal),
    );

    if (goal != null && context.mounted) {
      await context.read<SettingsCubit>().changeAnnualGoal(goal);
    }
  }
}

class GoalDialog extends StatefulWidget {
  final int currentGoal;

  const GoalDialog({
    super.key,
    required this.currentGoal,
  });

  @override
  State<GoalDialog> createState() => _GoalDialogState();
}

class _GoalDialogState extends State<GoalDialog> {
  late final TextEditingController controller;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    controller = TextEditingController(
      text: widget.currentGoal.toString(),
    );
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  void saveGoal() {
    final value = int.tryParse(controller.text);

    if (value == null || value < 1 || value > 365) {
      setState(() {
        errorMessage = 'Enter a number between 1 and 365.';
      });
      return;
    }

    Navigator.of(context).pop(value);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Annual reading goal'),
      content: TextField(
        controller: controller,
        autofocus: true,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: 'Number of books',
          hintText: 'Example: 12',
          errorText: errorMessage,
        ),
        onChanged: (_) {
          if (errorMessage != null) {
            setState(() {
              errorMessage = null;
            });
          }
        },
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: saveGoal,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
