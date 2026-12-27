class Vehicle {
  final String id;
  final String groupId;
  final String fahrzeugkennung;
  final String kennzeichen;
  final String? responsibleUserId;
  final int? initialOdometerKm;
  final int? currentOdometerKm;
  final String? nextMonthEndCheckDueDate;
  final String? lastMonthEndCheckAt;
  final String? lastMonthEndCheckByUserId;
  final bool isAvailable;
  final String? unavailableReason;
  final String? unavailableSince;
  final bool isArchived;
  final bool isSharedWithSubgroups;

  const Vehicle({
    required this.id,
    required this.groupId,
    required this.fahrzeugkennung,
    required this.kennzeichen,
    this.responsibleUserId,
    this.initialOdometerKm,
    this.currentOdometerKm,
    this.nextMonthEndCheckDueDate,
    this.lastMonthEndCheckAt,
    this.lastMonthEndCheckByUserId,
    this.isAvailable = true,
    this.unavailableReason,
    this.unavailableSince,
    this.isArchived = false,
    this.isSharedWithSubgroups = false,
  });

  bool isInheritedIn(String contextGroupId) => groupId != contextGroupId;

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'groupId': groupId,
      'fahrzeugkennung': fahrzeugkennung,
      'kennzeichen': kennzeichen,
      'responsibleUserId': responsibleUserId,
      'initialOdometerKm': initialOdometerKm,
      'currentOdometerKm': currentOdometerKm,
      'nextMonthEndCheckDueDate': nextMonthEndCheckDueDate,
      'lastMonthEndCheckAt': lastMonthEndCheckAt,
      'lastMonthEndCheckByUserId': lastMonthEndCheckByUserId,
      'isAvailable': isAvailable,
      'unavailableReason': unavailableReason,
      'unavailableSince': unavailableSince,
      'isArchived': isArchived,
      'isSharedWithSubgroups': isSharedWithSubgroups,
    };
  }

  factory Vehicle.fromJson(Map<String, dynamic> json) {
    return Vehicle(
      id: json['id'] as String,
      groupId: json['groupId'] as String,
      fahrzeugkennung: json['fahrzeugkennung'] as String? ?? '',
      kennzeichen: json['kennzeichen'] as String? ?? '',
      responsibleUserId: json['responsibleUserId'] as String?,
      initialOdometerKm: (json['initialOdometerKm'] as num?)?.toInt(),
      currentOdometerKm: (json['currentOdometerKm'] as num?)?.toInt(),
      nextMonthEndCheckDueDate: json['nextMonthEndCheckDueDate'] as String?,
      lastMonthEndCheckAt: json['lastMonthEndCheckAt'] as String?,
      lastMonthEndCheckByUserId: json['lastMonthEndCheckByUserId'] as String?,
      isAvailable: json['isAvailable'] as bool? ?? true,
      unavailableReason: json['unavailableReason'] as String?,
      unavailableSince: json['unavailableSince'] as String?,
      isArchived: json['isArchived'] as bool? ?? false,
      isSharedWithSubgroups: json['isSharedWithSubgroups'] as bool? ?? false,
    );
  }
}
