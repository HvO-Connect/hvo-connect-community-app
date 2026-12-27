import 'package:app/components/category_handler/ventilation.dart';

class VentilationDevicePreset {
  final String name;
  final List<VentilationMode> modes;

  const VentilationDevicePreset({required this.name, required this.modes});
}

const List<VentilationDevicePreset> kVentilationDevicePresets = [
  VentilationDevicePreset(
    name: 'Hamilton T1',
    modes: [
      VentilationMode(name: '(S)CMV', parameters: ['af', 'vt', 'ti', 'ie', 'fio2', 'peep', 'pmax']),
      VentilationMode(name: 'P-CMV', parameters: ['af', 'ti', 'ie', 'fio2', 'peep', 'deltaPinsp', 'pmax']),
      VentilationMode(name: 'SIMV', parameters: ['af', 'vt', 'ti', 'ie', 'fio2', 'peep', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'P-SIMV', parameters: ['af', 'ti', 'ie', 'fio2', 'peep', 'deltaPinsp', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'SPONT', parameters: ['fio2', 'peep', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'DuoPAP', parameters: ['af', 'ti', 'fio2', 'peep', 'pinsp', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'APRV', parameters: ['ti', 'te', 'fio2', 'peep', 'pinsp', 'pmax']),
      VentilationMode(name: 'NIV', parameters: ['fio2', 'peep', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'NIV-ST', parameters: ['af', 'ti', 'fio2', 'peep', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'nCPAP-PS', parameters: ['af', 'ti', 'fio2', 'peep', 'deltaPsupp']),
      VentilationMode(name: 'HiFlowO2', parameters: ['fio2', 'flow']),
    ],
  ),
  VentilationDevicePreset(
    name: 'Dräger Oxylog 3000 plus',
    modes: [
      VentilationMode(name: 'VC-CMV', parameters: ['af', 'vt', 'ti', 'ie', 'fio2', 'peep', 'pmax']),
      VentilationMode(name: 'VC-AC', parameters: ['af', 'vt', 'ti', 'ie', 'fio2', 'peep', 'pmax']),
      VentilationMode(name: 'VC-SIMV', parameters: ['af', 'vt', 'ti', 'ie', 'fio2', 'peep', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'PC-BIPAP', parameters: ['af', 'ti', 'ie', 'fio2', 'peep', 'pinsp', 'deltaPsupp']),
      VentilationMode(name: 'SpnCPAP', parameters: ['fio2', 'peep', 'deltaPsupp']),
    ],
  ),
  VentilationDevicePreset(
    name: 'Weinmann MEDUMAT Standard²',
    modes: [
      VentilationMode(name: 'IPPV', parameters: ['af', 'vt', 'ie', 'fio2', 'peep', 'pmax']),
      VentilationMode(name: 'S-IPPV', parameters: ['af', 'vt', 'ie', 'fio2', 'peep', 'pmax']),
      VentilationMode(name: 'SIMV', parameters: ['af', 'vt', 'ie', 'fio2', 'peep', 'pmax']),
      VentilationMode(name: 'SIMV+ASB', parameters: ['af', 'vt', 'ie', 'fio2', 'peep', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'PCV', parameters: ['af', 'ie', 'fio2', 'peep', 'pinsp']),
      VentilationMode(name: 'aPCV', parameters: ['af', 'ie', 'fio2', 'peep', 'pinsp']),
      VentilationMode(name: 'BiLevel+ASB', parameters: ['af', 'ie', 'fio2', 'peep', 'pinsp', 'deltaPsupp']),
      VentilationMode(name: 'PRVC+ASB', parameters: ['af', 'vt', 'ie', 'fio2', 'peep', 'deltaPsupp', 'pmax']),
      VentilationMode(name: 'CPAP', parameters: ['fio2', 'peep']),
      VentilationMode(name: 'CPAP+ASB', parameters: ['fio2', 'peep', 'deltaPsupp']),
    ],
  ),
];
