import 'package:jobs_demo_foundation/jobs_demo_foundation.dart'
    show JobsDemoScale;

import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:jobs_flutter_base_config/demos/Demo@HTML富文本表格/BonusRewardModel.dart';
import 'package:jobs_flutter_base_config/demos/Demo@HTML富文本表格/BonusTableView.dart';

class BonusTablePage extends StatefulWidget {
  const BonusTablePage({super.key});

  @override
  State<BonusTablePage> createState() => _BonusTablePageState();
}

class _BonusTablePageState extends State<BonusTablePage> {
  List<BonusTable> tables = [];

  @override
  void initState() {
    super.initState();
    loadJson();
  }

  Future<void> loadJson() async {
    final jsonStr = await rootBundle.loadString(
      'lib/demos/Demo@HTML富文本表格/assets/bonus_rich_text_data.json',
    );
    final List<dynamic> jsonList = json.decode(jsonStr);
    final List<BonusTable> loaded = jsonList
        .map((e) => BonusTable.fromJson(e))
        .toList();

    setState(() => tables = loaded);
  }

  @override
  Widget build(BuildContext context) {
    final demoScale = JobsDemoScale.of(context);
    return tables.isEmpty
        ? const Center(child: CircularProgressIndicator())
        : ListView.separated(
            padding: EdgeInsets.all(demoScale.radius(16)),
            itemBuilder: (_, index) => BonusTableView(data: tables[index]),
            separatorBuilder: (_, __) => SizedBox(height: demoScale.height(16)),
            itemCount: tables.length,
          );
  }
}
