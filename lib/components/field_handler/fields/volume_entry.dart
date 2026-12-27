import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:app/components/time/local_date_time.dart';

class VolumeEntry {
  String? entryType;
  String? substanceText;

  double? volume;
  String? volumeUnit;

  double? rate;
  String? rateUnit;

  double? concentration;
  String? concentrationUnit;

  DateTime? time;
  DateTime? start;
  DateTime? stop;

  String? note;

  VolumeEntry({
    this.entryType,
    this.substanceText,
    this.volume,
    this.volumeUnit,
    this.rate,
    this.rateUnit,
    this.concentration,
    this.concentrationUnit,
    this.time,
    this.start,
    this.stop,
    this.note,
  });

  Map<String, dynamic> toJson() {
    final map = <String, dynamic>{};
    if (entryType != null) map['EntryType'] = entryType;
    if (substanceText != null) map['SubstanceText'] = substanceText;
    if (volume != null) map['Volume'] = volume;
    if (volumeUnit != null) map['VolumeUnit'] = volumeUnit;
    if (rate != null) map['Rate'] = rate;
    if (rateUnit != null) map['RateUnit'] = rateUnit;
    if (concentration != null) map['Concentration'] = concentration;
    if (concentrationUnit != null) map['ConcentrationUnit'] = concentrationUnit;
    if (time != null) map['Time'] = LocalDateTimeCodec.encodeDateTime(time!);
    if (start != null) map['Start'] = LocalDateTimeCodec.encodeDateTime(start!);
    if (stop != null) map['Stop'] = LocalDateTimeCodec.encodeDateTime(stop!);
    if (note != null && note!.isNotEmpty) map['Note'] = note;
    return map;
  }

  factory VolumeEntry.fromJson(Map<String, dynamic> json) {
    return VolumeEntry(
      entryType: json['EntryType'],
      substanceText: json['SubstanceText'],
      volume: _parseDouble(json['Volume']),
      volumeUnit: json['VolumeUnit'],
      rate: _parseDouble(json['Rate']),
      rateUnit: json['RateUnit'],
      concentration: _parseDouble(json['Concentration']),
      concentrationUnit: json['ConcentrationUnit'],
      time: LocalDateTimeCodec.decodeDateTime(json['Time']?.toString()),
      start: LocalDateTimeCodec.decodeDateTime(json['Start']?.toString()),
      stop: LocalDateTimeCodec.decodeDateTime(json['Stop']?.toString()),
      note: json['Note'],
    );
  }

  factory VolumeEntry.fromJsonString(String jsonString) {
    try {
      final json = jsonDecode(jsonString) as Map<String, dynamic>;
      return VolumeEntry.fromJson(json);
    } catch (_) {
      return VolumeEntry();
    }
  }

  String toJsonString() => jsonEncode(toJson());

  bool isEmpty() {
    return (substanceText == null || substanceText!.trim().isEmpty) &&
        volume == null &&
        rate == null &&
        concentration == null &&
        time == null &&
        start == null &&
        stop == null &&
        (note == null || note!.trim().isEmpty);
  }

  static double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      try {
        return double.parse(value.replaceAll(',', '.'));
      } catch (_) {
        return null;
      }
    }
    return null;
  }
}

const volumeInEntryTypes = [
  'OralIntake',
  'Infusion',
  'Perfusor',
  'Bolus',
  'Injection',
  'Transfusion',
  'Flush',
  'Other',
];

const volumeOutEntryTypes = [
  'Urine',
  'BloodLoss',
  'Vomiting',
  'Drainage',
  'Stool',
  'Other',
];

const volumeUnits = [
  'ml',
  'l',
  'µl',
];

const rateUnits = [
  'ml/h',
  'ml/min',
  'l/h',
  'l/min',
  'µl/h',
  'µl/min',
  'mg/h',
  'µg/min',
  'µg/kg/min',
  'IE/h',
  'IU/h',
  'mmol/h',
];

const concentrationUnits = [
  'mg/ml',
  'µg/ml',
  'IE/ml',
  'IU/ml',
  'mmol/l',
  'mmol/ml',
  '%',
];

const Map<String, Color> volumeEntryTypeColors = {
  'OralIntake': Colors.indigoAccent,
  'Infusion': Colors.blue,
  'Perfusor': Colors.deepPurple,
  'Bolus': Colors.deepOrangeAccent,
  'Injection': Colors.teal,
  'Transfusion': Colors.red,
  'Flush': Colors.cyan,
  'Urine': Colors.amber,
  'BloodLoss': Colors.red,
  'Vomiting': Colors.greenAccent,
  'Drainage': Colors.brown,
  'Stool': Colors.brown,
  'Other': Colors.blueAccent,
};

bool isTimeBasedEntry(String? entryType) {
  return ['Bolus', 'Injection', 'Flush', 'OralIntake', 'Urine', 'Vomiting', 'BloodLoss', 'Stool', 'Other']
      .contains(entryType);
}

bool isRangeBasedEntry(String? entryType) {
  return ['Infusion', 'Perfusor', 'Transfusion', 'Drainage'].contains(entryType);
}

