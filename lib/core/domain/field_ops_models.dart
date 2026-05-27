enum MissionStatus { planned, active, completed }

enum RobotMode { standby, autonomous, manual, returningHome }

enum IssueSeverity { low, medium, high }

extension MissionStatusLabel on MissionStatus {
  String get label {
    switch (this) {
      case MissionStatus.planned:
        return 'Planned';
      case MissionStatus.active:
        return 'Active';
      case MissionStatus.completed:
        return 'Completed';
    }
  }
}

extension RobotModeLabel on RobotMode {
  String get label {
    switch (this) {
      case RobotMode.standby:
        return 'Standby';
      case RobotMode.autonomous:
        return 'Autonomous';
      case RobotMode.manual:
        return 'Manual';
      case RobotMode.returningHome:
        return 'Returning home';
    }
  }
}

extension IssueSeverityLabel on IssueSeverity {
  String get label {
    switch (this) {
      case IssueSeverity.low:
        return 'Low';
      case IssueSeverity.medium:
        return 'Medium';
      case IssueSeverity.high:
        return 'High';
    }
  }
}

class GeoPoint {
  const GeoPoint({required this.latitude, required this.longitude});

  final double latitude;
  final double longitude;
}

class OperatorSession {
  const OperatorSession({
    required this.operatorId,
    required this.operatorName,
    required this.farmName,
  });

  final String operatorId;
  final String operatorName;
  final String farmName;
}

class Mission {
  const Mission({
    required this.id,
    required this.title,
    required this.fieldName,
    required this.boundary,
    required this.status,
    required this.createdAt,
    required this.isSynced,
  });

  final String id;
  final String title;
  final String fieldName;
  final List<GeoPoint> boundary;
  final MissionStatus status;
  final DateTime createdAt;
  final bool isSynced;

  Mission copyWith({MissionStatus? status, bool? isSynced}) {
    return Mission(
      id: id,
      title: title,
      fieldName: fieldName,
      boundary: boundary,
      status: status ?? this.status,
      createdAt: createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}

class RobotHealth {
  const RobotHealth({
    required this.robotId,
    required this.batteryPercent,
    required this.mode,
    required this.position,
    required this.isOnline,
    required this.lastSeenAt,
  });

  final String robotId;
  final int batteryPercent;
  final RobotMode mode;
  final GeoPoint position;
  final bool isOnline;
  final DateTime lastSeenAt;
}

class WorkReport {
  const WorkReport({
    required this.id,
    required this.missionId,
    required this.summary,
    required this.areaCoveredInAcres,
    required this.createdAt,
    required this.isSynced,
  });

  final String id;
  final String missionId;
  final String summary;
  final double areaCoveredInAcres;
  final DateTime createdAt;
  final bool isSynced;

  WorkReport copyWith({bool? isSynced}) {
    return WorkReport(
      id: id,
      missionId: missionId,
      summary: summary,
      areaCoveredInAcres: areaCoveredInAcres,
      createdAt: createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}

class IssueReport {
  const IssueReport({
    required this.id,
    required this.title,
    required this.description,
    required this.severity,
    required this.location,
    required this.photoPath,
    required this.createdAt,
    required this.isSynced,
  });

  final String id;
  final String title;
  final String description;
  final IssueSeverity severity;
  final GeoPoint location;
  final String photoPath;
  final DateTime createdAt;
  final bool isSynced;

  IssueReport copyWith({bool? isSynced}) {
    return IssueReport(
      id: id,
      title: title,
      description: description,
      severity: severity,
      location: location,
      photoPath: photoPath,
      createdAt: createdAt,
      isSynced: isSynced ?? this.isSynced,
    );
  }
}

class SyncJob {
  const SyncJob({
    required this.id,
    required this.entityType,
    required this.entityId,
    required this.action,
    required this.createdAt,
  });

  final String id;
  final String entityType;
  final String entityId;
  final String action;
  final DateTime createdAt;
}
