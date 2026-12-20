import 'dart:async';

import 'package:build/build.dart';
import 'package:yaml/yaml.dart';

/// Generates [lib/core/constants/app_icons.g.dart] from [app_icons.yaml].
Builder appIconsBuilder(BuilderOptions options) => _AppIconsBuilder();

class _AppIconsBuilder implements Builder {
  @override
  Map<String, List<String>> get buildExtensions => const {
    r'$lib$core/constants/app_icons.yaml': [
      r'$lib$core/constants/app_icons.gen.dart',
    ],
  };

  @override
  Future<void> build(BuildStep buildStep) async {
    final inputId = buildStep.inputId;
    final content = await buildStep.readAsString(inputId);
    final yaml = loadYaml(content);
    if (yaml is! YamlMap) {
      throw ArgumentError('app_icons.yaml must be a map');
    }
    final icons = yaml['icons'];
    if (icons is! YamlMap) {
      throw ArgumentError('app_icons.yaml must contain an icons map');
    }

    final buffer = StringBuffer()
      ..writeln('// GENERATED CODE - DO NOT MODIFY BY HAND')
      ..writeln('// Source: lib/core/constants/app_icons.yaml')
      ..writeln(
        '// Run: dart run build_runner build --delete-conflicting-outputs',
      )
      ..writeln()
      ..writeln("import 'package:hugeicons/styles/stroke_rounded.dart';")
      ..writeln()
      ..writeln('/// Semantic Hugeicons glyphs for Field Log.')
      ..writeln('typedef AppIconGlyph = List<List<dynamic>>;')
      ..writeln()
      ..writeln('abstract final class AppIcons {');

    for (final entry in icons.entries) {
      final field = entry.key as String;
      final glyph = entry.value as String;
      buffer.writeln('  static const $field = HugeIconsStrokeRounded.$glyph;');
    }

    buffer.writeln('}');

    final outputId = inputId.changeExtension('.gen.dart');
    await buildStep.writeAsString(outputId, buffer.toString());
  }
}
