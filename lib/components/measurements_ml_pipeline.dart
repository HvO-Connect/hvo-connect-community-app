import 'dart:math';

import 'package:app/components/app_logger.dart';
import 'package:app/components/regex_loader.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'ml_handler.dart';
import 'notification_bar.dart';
import 'package:app/l10n/gen/app_localizations.dart';

// Reads vital signs from a photo of a monitor. Android only.
class MeasurementsMlPipeline {
  const MeasurementsMlPipeline();

  static const Map<int, String> classIndexToFieldName = {
    0: "AF",
    1: "BZ",
    2: "DIA",
    3: "Puls",
    4: "SYS",
    5: "SPO2",
    6: "Temperature",
  };

  static const aliases = <String, String>{
    'temperature': 'temperatur',
  };

  String? tryPartialMatch(String classKey, String full, String regex) {
    if (classKey.toLowerCase() == 'temperature' && full.length > 2) {
      final intLen = full.length - 1;
      final tempCandidate = '${full.substring(0, intLen)}.${full.substring(intLen)}';
      if (RegExp(regex).hasMatch(tempCandidate)) {
        return tempCandidate;
      }
    }

    final regExp = RegExp(regex);

    if (regExp.hasMatch(full)) return full;

    for (int i = 0; i < full.length; i++) {
      final left = full.substring(0, full.length - 1 - i);
      final right = full.substring(1 + i);
      if (left.isNotEmpty && regExp.hasMatch(left)) return left;
      if (right.isNotEmpty && regExp.hasMatch(right)) return right;
    }

    return null;
  }

  Future<Map<String, List<String>>> validatePipelineResults(
      List<FieldResult> results) async {
    final rawRegexes = await RegexLoader().getAllRegexes();
    final regexes = <String, String>{
      for (final e in rawRegexes.entries)
        e.key.trim().toLowerCase(): e.value
    };

    final Map<String, List<String>> finalResults = {};

    List<String> sysCandidates = [];
    List<String> diaCandidates = [];

    for (final group in results) {
      final classKey = classIndexToFieldName[group.classIndex];
      if (classKey == null) continue;

      final lookup = classKey.toLowerCase();
      final realKey = aliases[lookup] ?? lookup;

      final regex = regexes[realKey] ?? '';
      final hasRegex = regex.isNotEmpty;

      for (final digits in group.entries) {
        final raw = digits.join();
        String? cleaned;

        if (classKey == 'SYS' || classKey == 'DIA') {
          if (hasRegex) {
            cleaned = tryPartialMatch(classKey, raw, regex) ?? raw;
          } else {
            cleaned = raw;
          }
        } else {
          if (hasRegex) {
            cleaned = tryPartialMatch(classKey, raw, regex);
          }
        }

        if (cleaned == null) continue;

        switch (classKey) {
          case 'SYS':
            sysCandidates.add(cleaned);
            break;
          case 'DIA':
            diaCandidates.add(cleaned);
            break;
          default:
            finalResults.putIfAbsent(classKey, () => []).add(cleaned);
        }
      }
    }

    final nibpRegex = regexes['nibp'] ?? '';
    final pairedSys = <int>{};

    if (nibpRegex.isNotEmpty) {
      final minLen = min(sysCandidates.length, diaCandidates.length);
      for (var i = 0; i < minLen; i++) {
        final combo = '${sysCandidates[i]}/${diaCandidates[i]}';
        if (RegExp(nibpRegex).hasMatch(combo)) {
        finalResults.putIfAbsent('NIBP', () => []).add(combo);
        pairedSys.add(i);
        }
      }
    }

    final unpairedSys = <String>[];
    for (var i = 0; i < sysCandidates.length; i++) {
      if (!pairedSys.contains(i)) {
        unpairedSys.add(sysCandidates[i]);
      }
    }
    if (unpairedSys.isNotEmpty) {
      finalResults.putIfAbsent('NIBP', () => []).addAll(unpairedSys);
    }

    return finalResults;
  }

  // Runs the recognition on a photo.
  // Null if no photo was taken or it failed.
  Future<Map<String, List<String>>?> run(BuildContext context, ImageSource source) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(source: source);
      if (file == null) return null;
      final totalSw = Stopwatch()..start();
      final bytes = await file.readAsBytes();
      final scaledImageBytes = await OpenCVBridge.scaleImage(bytes);
      final pipelineSw = Stopwatch()..start();
      final results = await OpenCVBridge.runFullPipeline(scaledImageBytes);
      pipelineSw.stop();
      AppLogger.d('→ Time for runFullPipeline: ${pipelineSw.elapsedMilliseconds} ms');

      final validated = await validatePipelineResults(results);

      totalSw.stop();
      AppLogger.d('→ Total time: ${totalSw.elapsedMilliseconds} ms');

      return validated;
    } catch (e) {
      if (context.mounted) {
        ErrorNotification(
          AppLocalizations.of(context)!.measurementsMlPipelineError,
          Icons.error_outline,
        ).show(context);
      }
      return null;
    }
  }

  // Lets the user choose gallery or camera, null on cancel.
  Future<ImageSource?> askImageSource(BuildContext context) {
    return showModalBottomSheet<ImageSource>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Wrap(
            children: [
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Text(
                  AppLocalizations.of(context)!.measurementsMlPipelineInfo,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Colors.blueGrey,
                    fontStyle: FontStyle.italic,
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(AppLocalizations.of(context)!.pickFromGallery),
                onTap: () => Navigator.of(ctx).pop(ImageSource.gallery),
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(AppLocalizations.of(context)!.takePhoto),
                onTap: () => Navigator.of(ctx).pop(ImageSource.camera),
              ),
            ],
          ),
        );
      },
    );
  }
}

