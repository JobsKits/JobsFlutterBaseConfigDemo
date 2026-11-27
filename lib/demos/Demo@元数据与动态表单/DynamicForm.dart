import 'package:jobs_flutter_base_config/demo_hub/legacy_launch.dart';
import 'package:material_ui/material_ui.dart';

import 'dart:convert';

import 'package:jobs_demo_foundation/jobs_demo_foundation.dart';

class DynamicForm extends StatefulWidget {
  final String jsonString;
  final ValueChanged<Map<String, String>>? onSubmit;

  const DynamicForm({super.key, required this.jsonString, this.onSubmit});

  @override
  State<DynamicForm> createState() => _DynamicFormState();
}

class _DynamicFormState extends State<DynamicForm> {
  final Map<String, TextEditingController> controllers = {};

  @override
  void initState() {
    super.initState();
    _syncFields();
  }

  @override
  void didUpdateWidget(covariant DynamicForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.jsonString != widget.jsonString) _syncFields();
  }

  void _syncFields() {
    final fields = jsonDecode(widget.jsonString) as Map<String, dynamic>;
    final previous = Map.of(controllers);
    controllers
      ..clear()
      ..addEntries(
        fields.keys.map(
          (name) =>
              MapEntry(name, previous.remove(name) ?? TextEditingController()),
        ),
      );
    for (final controller in previous.values) {
      controller.dispose();
    }
  }

  @override
  void dispose() {
    for (final controller in controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return Scaffold(
      appBar: JobsDemoAppBar(title: const LegacyText('Dynamic Form')),
      body: ListView(
        padding: EdgeInsets.all(demoScale.radius(16.0)),
        children: [
          for (final field in controllers.entries)
            Padding(
              key: ValueKey(field.key),
              padding: EdgeInsets.symmetric(vertical: demoScale.height(8)),
              child: TextField(
                controller: field.value,
                style: TextStyle(fontSize: demoScale.font(16)),
                decoration: legacyInputDecoration(
                  context,
                  InputDecoration(labelText: field.key),
                ),
              ),
            ),
          Align(
            child: ElevatedButton(
              onPressed: () {
                final values = {
                  for (final field in controllers.entries)
                    field.key: field.value.text,
                };
                if (widget.onSubmit case final onSubmit?) {
                  onSubmit(values);
                } else {
                  values.forEach((key, value) => debugPrint('$key: $value'));
                }
              },
              child: LegacyText(
                'Submit',
                style: TextStyle(fontSize: demoScale.font(14)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
