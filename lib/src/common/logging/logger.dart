import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:logger/logger.dart';
import 'package:path_provider/path_provider.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'logger.g.dart';

Logger? logger;

/// Used in case of a web app
String logs = '';

Future<Logger> buildLogger() async {
  return Logger(
    output: kIsWeb ? DummyLogOutput() : FileLogOutput(await getLogFilePath()),
    printer: SimplePrinter(),
    level: Level.info,
  );
}

Future<String> getLogFilePath() async {
  final baseDir = await getApplicationSupportDirectory();
  final dir = Directory('${baseDir.path}/.logs');

  return '${dir.path}/log.txt';
}

class FileLogOutput extends LogOutput {
  FileLogOutput(this.path) {
    final file = File(path);
    if (!file.existsSync()) {
      file.createSync(recursive: true);
    }
    _sink = File(path).openWrite(mode: FileMode.append);
  }

  final String path;
  late IOSink _sink;

  @override
  void output(OutputEvent event) {
    // write to file
    _sink.writeln(event.origin.message);
    if (event.origin.error != null) {
      _sink.writeln(event.origin.error);
    }
    if (event.origin.stackTrace != null) {
      _sink.writeln(event.origin.stackTrace);
    }
    log(event.lines.join('\n'), level: event.level.value);
  }
}

class DummyLogOutput extends LogOutput {
  DummyLogOutput();

  @override
  void output(OutputEvent event) {
    // write to file
    logs += event.lines.join('\n');
    log(event.lines.join('\n'), level: event.level.value);
  }
}

@riverpod
Future<String> getLogs(GetLogsRef ref) async {
  if (kIsWeb) {
    return logs;
  }

  final logFilePath = await getLogFilePath();
  final file = File(logFilePath);
  if (!await file.exists()) {
    return '';
  }
  return file.readAsString();
}
