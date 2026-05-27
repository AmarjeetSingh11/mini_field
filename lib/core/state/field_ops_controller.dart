import 'package:flutter/foundation.dart';

import '../domain/field_ops_models.dart';

class FieldOpsController extends ChangeNotifier {
  FieldOpsController()
    : _robotHealth = RobotHealth(
        robotId: 'UGV-204',
        batteryPercent: 82,
        mode: RobotMode.standby,
        position: const GeoPoint(latitude: 30.7333, longitude: 76.7794),
        isOnline: true,
        lastSeenAt: DateTime.now(),
      );

  OperatorSession? _session;
  int _selectedTab = 0;
  bool _isOnline = true;
  RobotHealth _robotHealth;

  final List<Mission> _missions = [];
  final List<WorkReport> _reports = [];
  final List<IssueReport> _issues = [];
  final List<SyncJob> _syncQueue = [];

  OperatorSession? get session => _session;
  int get selectedTab => _selectedTab;
  bool get isAuthenticated => _session != null;
  bool get isOnline => _isOnline;
  RobotHealth get robotHealth => _robotHealth;
  List<Mission> get missions => List.unmodifiable(_missions);
  List<WorkReport> get reports => List.unmodifiable(_reports);
  List<IssueReport> get issues => List.unmodifiable(_issues);
  List<SyncJob> get syncQueue => List.unmodifiable(_syncQueue);
  int get pendingSyncCount => _syncQueue.length;

  void signIn({required String operatorName, required String farmName}) {
    _session = OperatorSession(
      operatorId: _createId('operator'),
      operatorName: operatorName.trim(),
      farmName: farmName.trim(),
    );
    notifyListeners();
  }

  void signOut() {
    _session = null;
    _selectedTab = 0;
    notifyListeners();
  }

  void selectTab(int index) {
    if (_selectedTab == index) {
      return;
    }
    _selectedTab = index;
    notifyListeners();
  }

  Mission createMission({required String title, required String fieldName}) {
    final now = DateTime.now();
    final mission = Mission(
      id: _createId('mission'),
      title: title.trim(),
      fieldName: fieldName.trim(),
      boundary: const [
        GeoPoint(latitude: 30.7342, longitude: 76.7781),
        GeoPoint(latitude: 30.7350, longitude: 76.7801),
        GeoPoint(latitude: 30.7332, longitude: 76.7814),
        GeoPoint(latitude: 30.7325, longitude: 76.7792),
      ],
      status: MissionStatus.planned,
      createdAt: now,
      isSynced: false,
    );

    _missions.insert(0, mission);
    _enqueue(entityType: 'mission', entityId: mission.id, action: 'create');
    notifyListeners();
    return mission;
  }

  void startMission(String missionId) {
    _updateMissionStatus(missionId, MissionStatus.active);
    _robotHealth = RobotHealth(
      robotId: _robotHealth.robotId,
      batteryPercent: _robotHealth.batteryPercent,
      mode: RobotMode.autonomous,
      position: _robotHealth.position,
      isOnline: _robotHealth.isOnline,
      lastSeenAt: DateTime.now(),
    );
    notifyListeners();
  }

  void completeMission(String missionId) {
    _updateMissionStatus(missionId, MissionStatus.completed);
    _robotHealth = RobotHealth(
      robotId: _robotHealth.robotId,
      batteryPercent: _robotHealth.batteryPercent,
      mode: RobotMode.returningHome,
      position: _robotHealth.position,
      isOnline: _robotHealth.isOnline,
      lastSeenAt: DateTime.now(),
    );
    notifyListeners();
  }

  WorkReport saveReport({
    required String missionId,
    required String summary,
    required double areaCoveredInAcres,
  }) {
    final report = WorkReport(
      id: _createId('report'),
      missionId: missionId,
      summary: summary.trim(),
      areaCoveredInAcres: areaCoveredInAcres,
      createdAt: DateTime.now(),
      isSynced: false,
    );

    _reports.insert(0, report);
    _enqueue(entityType: 'report', entityId: report.id, action: 'create');
    notifyListeners();
    return report;
  }

  IssueReport logIssue({
    required String title,
    required String description,
    required IssueSeverity severity,
  }) {
    final issue = IssueReport(
      id: _createId('issue'),
      title: title.trim(),
      description: description.trim(),
      severity: severity,
      location: _robotHealth.position,
      photoPath: 'local/photos/${_createId('issue-photo')}.jpg',
      createdAt: DateTime.now(),
      isSynced: false,
    );

    _issues.insert(0, issue);
    _enqueue(entityType: 'issue', entityId: issue.id, action: 'create');
    notifyListeners();
    return issue;
  }

  void toggleConnectivity() {
    _isOnline = !_isOnline;
    notifyListeners();
  }

  void syncNow() {
    if (!_isOnline || _syncQueue.isEmpty) {
      return;
    }

    for (var index = 0; index < _missions.length; index++) {
      _missions[index] = _missions[index].copyWith(isSynced: true);
    }
    for (var index = 0; index < _reports.length; index++) {
      _reports[index] = _reports[index].copyWith(isSynced: true);
    }
    for (var index = 0; index < _issues.length; index++) {
      _issues[index] = _issues[index].copyWith(isSynced: true);
    }
    _syncQueue.clear();
    notifyListeners();
  }

  void _updateMissionStatus(String missionId, MissionStatus status) {
    final index = _missions.indexWhere((mission) => mission.id == missionId);
    if (index == -1) {
      return;
    }
    _missions[index] = _missions[index].copyWith(
      status: status,
      isSynced: false,
    );
    _enqueue(entityType: 'mission', entityId: missionId, action: 'update');
  }

  void _enqueue({
    required String entityType,
    required String entityId,
    required String action,
  }) {
    _syncQueue.add(
      SyncJob(
        id: _createId('sync'),
        entityType: entityType,
        entityId: entityId,
        action: action,
        createdAt: DateTime.now(),
      ),
    );
  }

  String _createId(String prefix) {
    return '$prefix-${DateTime.now().microsecondsSinceEpoch}';
  }
}
