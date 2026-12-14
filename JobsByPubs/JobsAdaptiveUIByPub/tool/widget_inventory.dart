import 'dart:convert';
import 'dart:io';
import 'package:analyzer/dart/analysis/analysis_context_collection.dart';
import 'package:analyzer/dart/analysis/results.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/dart/element/type.dart';

// 作用：统计并整理 Flutter 控件与现有适配扩展的覆盖情况。

Future<void> main(List<String> arguments) async {
  if (arguments.isNotEmpty &&
      (arguments.length != 1 || arguments.single != '--verify')) {
    stderr.writeln('Usage: dart run tool/widget_inventory.dart [--verify]');
    exitCode = 64;
    return;
  }
  final tool = File.fromUri(Platform.script).parent;
  final package = tool.parent.path;
  final contexts = AnalysisContextCollection(
    includedPaths: [package],
  );
  try {
    final entry = '$package/lib/jobs_adaptive_ui.dart';
    final session = contexts.contextFor(entry).currentSession;
    Future<LibraryElement> library(String uri) async {
      final result = await session.getLibraryByUri(uri);
      if (result is! LibraryElementResult) {
        throw StateError('Cannot resolve $uri. Run flutter pub get first.');
      }
      return result.element;
    }

    final adapters = await library(
      'package:jobs_adaptive_ui/jobs_adaptive_ui.dart',
    );
    final receivers = {
      for (final extension
          in adapters.exportNamespace.definedNames2.values
              .whereType<ExtensionElement>())
        if (extension.getters.any((getter) => getter.name == 'ui') &&
            extension.extendedType is InterfaceType)
          (extension.extendedType as InterfaceType).element,
    };

    final inventories = <String, Map<String, List<String>>>{};
    for (final name in ['material_ui', 'cupertino_ui']) {
      final source = await library('package:$name/$name.dart');
      final widgets =
          source.exportNamespace.definedNames2.values
              .whereType<ClassElement>()
              .where((type) {
                return type.isPublic &&
                    !type.isAbstract &&
                    type.library.uri.toString().startsWith('package:$name/') &&
                    type.constructors.any(
                      (constructor) => constructor.isPublic,
                    ) &&
                    type.allSupertypes.any(
                      (parent) =>
                          parent.element.name == 'Widget' &&
                          parent.element.library.uri.toString().startsWith(
                            'package:flutter/',
                          ),
                    );
              })
              .toList()
            ..sort((a, b) => a.name!.compareTo(b.name!));

      final lists = {
        'direct': <String>[],
        'inherited': <String>[],
        'noGetter': <String>[],
      };
      for (final widget in widgets) {
        if (receivers.contains(widget)) {
          lists['direct']!.add(widget.name!);
        } else if (widget.allSupertypes.any(
          (type) => receivers.contains(type.element),
        )) {
          lists['inherited']!.add(widget.name!);
        } else {
          lists['noGetter']!.add(widget.name!);
        }
      }
      inventories[name] = lists;
    }
    if (arguments.isEmpty) {
      stdout.writeln(const JsonEncoder.withIndent('  ').convert(inventories));
    } else {
      final reviewed = jsonDecode(
        await File('${tool.path}/widget_inventory_exceptions.json')
            .readAsString(),
      ) as Map<String, dynamic>;
      for (final entry in inventories.entries) {
        final groups = reviewed[entry.key] as Map<String, dynamic>;
        final exceptions = {
          for (final group in groups.values) ...(group as List).cast<String>(),
        };
        final missing = entry.value['noGetter']!.toSet();
        final unreviewed = missing.difference(exceptions);
        final outdated = exceptions.difference(missing);
        if (unreviewed.isNotEmpty || outdated.isNotEmpty) {
          stderr.writeln(
            '${entry.key} inventory differs from reviewed exceptions',
          );
          if (unreviewed.isNotEmpty) {
            stderr.writeln('Without .ui: ${unreviewed.join(', ')}');
          }
          if (outdated.isNotEmpty) {
            stderr.writeln(
              'Remove resolved exceptions: ${outdated.join(', ')}',
            );
          }
          exitCode = 1;
        }
        final covered =
            entry.value['direct']!.length + entry.value['inherited']!.length;
        stdout.writeln(
          '${entry.key}: $covered with .ui, ${missing.length} without',
        );
      }
    }
  } finally {
    await contexts.dispose();
  }
}
