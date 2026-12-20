import 'dart:io';

import 'package:yaml/yaml.dart';

Future<void> main() async {
  final yamlFile = File('lib/core/constants/app_icons.yaml');
  final content = await yamlFile.readAsString();
  final yaml = loadYaml(content) as YamlMap;
  final icons = yaml['icons'] as YamlMap;

  final buffer = StringBuffer()
    ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
    ..writeln('// Source: lib/core/constants/app_icons.yaml')
    ..writeln('// Run: dart run tool/generate_app_icons.dart')
    ..writeln()
    ..writeln("import 'package:hugeicons/styles/stroke_rounded.dart';")
    ..writeln()
    ..writeln('typedef AppIconGlyph = List<List<dynamic>>;')
    ..writeln()
    ..writeln('abstract final class AppIcons {');

  for (final entry in icons.entries) {
    buffer.writeln(
      '  static const ${entry.key} = HugeIconsStrokeRounded.${entry.value};',
    );
  }
  buffer.writeln('}');

  final out = File('lib/core/constants/app_icons.gen.dart');
  await out.writeAsString(buffer.toString());
  // ignore: avoid_print
  print('Wrote ${out.path}');
}
