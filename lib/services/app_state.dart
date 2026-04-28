// lib/services/app_state.dart

import 'package:flutter/material.dart';
import '../models/models.dart';

class AppState extends ChangeNotifier {
  UserModel? _currentUser;

  final List<EmergencyReport> _reports = [];
  final List<AdmissionRecord> _admissions = [];
  final List<UserModel> _users = [];

  // =====================================================
  // REAL-TIME PATIENT STATUS VARIABLES
  // =====================================================

  String hospitalName = "";
  String emergencyType = "";
  String description = "";
  String appointmentTime = "";
  String admissionStatus = "Pending";

  // =====================================================
  // GETTERS
  // =====================================================

  UserModel? get currentUser => _currentUser;

  List<EmergencyReport> get reports => _reports;

  List<AdmissionRecord> get admissions => _admissions;

  List<UserModel> get users => _users;

  bool get isLoggedIn => _currentUser != null;

  bool get isAdmin => _currentUser?.role == "admin";

  // =====================================================
  // DEMO USERS
  // =====================================================

  final List<Map<String, dynamic>> _registeredUsers = [
    {
      "id": "admin_001",
      "fullName": "Admin User",
      "age": 35,
      "gender": "Male",
      "mobileNumber": "9876543210",
      "address": "Hospital HQ, Mumbai",
      "emergencyContact": "9876543211",
      "bloodGroup": "O+",
      "email": "admin@hospital.com",
      "password": "admin123",
      "role": "admin",
    },
    {
      "id": "patient_001",
      "fullName": "Rahul Sharma",
      "age": 28,
      "gender": "Male",
      "mobileNumber": "9123456789",
      "address": "Andheri West, Mumbai",
      "emergencyContact": "9123456780",
      "bloodGroup": "B+",
      "email": "rahul@email.com",
      "password": "rahul123",
      "role": "patient",
    },
  ];

  // =====================================================
  // CONSTRUCTOR
  // =====================================================

  AppState() {
    _seedDemoUsers();
  }

  void _seedDemoUsers() {
    _users.addAll(
      _registeredUsers.map(
        (user) => UserModel.fromMap(user),
      ),
    );
  }

  // =====================================================
  // LOGIN
  // =====================================================

  bool login(String email, String password) {
    try {
      final matchedUser = _registeredUsers.firstWhere(
        (user) => user["email"] == email && user["password"] == password,
      );

      _currentUser = UserModel.fromMap(matchedUser);

      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  void logout() {
    _currentUser = null;
    notifyListeners();
  }

  // =====================================================
  // REGISTER
  // =====================================================

  bool register(Map<String, dynamic> newUser) {
    final alreadyExists = _registeredUsers.any(
      (user) => user["email"] == newUser["email"],
    );

    if (alreadyExists) {
      return false;
    }

    final userData = {
      ...newUser,
      "id": "patient_${DateTime.now().millisecondsSinceEpoch}",
      "role": "patient",
    };

    _registeredUsers.add(userData);

    final createdUser = UserModel.fromMap(userData);

    _users.add(createdUser);
    _currentUser = createdUser;

    notifyListeners();
    return true;
  }

  // =====================================================
  // STEP 1:
  // SUBMIT EMERGENCY REPORT
  // =====================================================

  void submitEmergencyReport({
    required String emergency,
    required String desc,
    required String location,
    required double lat,
    required double lng,
  }) {
    if (_currentUser == null) return;

    final report = EmergencyReport(
      id: "rep_${DateTime.now().millisecondsSinceEpoch}",
      patientId: _currentUser!.id,
      patientName: _currentUser!.fullName,
      emergencyType: emergency,
      description: desc,
      location: location,
      latitude: lat,
      longitude: lng,
      status: "pending",
      createdAt: DateTime.now(),
      currentSymptoms: [emergency],
    );

    _reports.insert(0, report);

    // Reset status page initially
    hospitalName = "";
    emergencyType = emergency;
    description = desc;
    appointmentTime = "";
    admissionStatus = "Pending";

    notifyListeners();
  }

  // =====================================================
  // STEP 2:
  // USER CLICKS APPOINTMENT IN HOSPITAL PAGE
  // =====================================================

  void bookHospitalAppointment({
    required String hospital,
    required String emergency,
    required String desc,
  }) {
    hospitalName = hospital;
    emergencyType = emergency;
    description = desc;
    appointmentTime = "Waiting for hospital approval";
    admissionStatus = "Pending";

    notifyListeners();
  }

  // =====================================================
  // NEW METHOD
  // FIX FOR ADMIN PANEL ERROR
  // =====================================================

  void updateAdmissionStatus({
    required String hospital,
    required String emergency,
    required String desc,
    required String time,
    required String status,
  }) {
    hospitalName = hospital;
    emergencyType = emergency;
    description = desc;
    appointmentTime = time;
    admissionStatus = status;

    notifyListeners();
  }

  // =====================================================
  // STEP 3:
  // ADMIN ACCEPT / REJECT / ADMIT
  // =====================================================

  void updateReportStatus(
    String reportId,
    String newStatus,
  ) {
    final reportIndex = _reports.indexWhere(
      (report) => report.id == reportId,
    );

    if (reportIndex == -1) return;

    final oldReport = _reports[reportIndex];

    _reports[reportIndex] = oldReport.copyWith(
      status: newStatus,
    );

    // Real-time patient status update
    if (newStatus == "accepted") {
      admissionStatus = "Admission Accepted";
      appointmentTime = "Hospital approved your request";
    }

    if (newStatus == "rejected") {
      admissionStatus = "Admission Rejected";
      appointmentTime = "Rejected by hospital";
    }

    if (newStatus == "admitted") {
      admissionStatus = "Admitted";
      appointmentTime = "Immediate Admission";

      _admissions.add(
        AdmissionRecord(
          id: "adm_${DateTime.now().millisecondsSinceEpoch}",
          reportId: oldReport.id,
          patientId: oldReport.patientId,
          patientName: oldReport.patientName,
          hospitalName:
              hospitalName.isEmpty ? "City General Hospital" : hospitalName,
          status: "admitted",
          admitDate: DateTime.now(),
        ),
      );
    }

    notifyListeners();
  }

  // =====================================================
  // STEP 4:
  // ADMIN DISCHARGE
  // =====================================================

  void dischargePatient(String admissionId) {
    final admissionIndex = _admissions.indexWhere(
      (admission) => admission.id == admissionId,
    );

    if (admissionIndex == -1) return;

    final oldAdmission = _admissions[admissionIndex];

    _admissions[admissionIndex] = AdmissionRecord(
      id: oldAdmission.id,
      reportId: oldAdmission.reportId,
      patientId: oldAdmission.patientId,
      patientName: oldAdmission.patientName,
      hospitalName: oldAdmission.hospitalName,
      status: "discharged",
      admitDate: oldAdmission.admitDate,
      dischargeDate: DateTime.now(),
    );

    admissionStatus = "Discharged";
    appointmentTime = "Patient discharged successfully";

    notifyListeners();
  }

  // =====================================================
  // FILTERED DATA
  // =====================================================

  List<EmergencyReport> get myReports {
    if (_currentUser == null) return [];

    return _reports
        .where(
          (report) => report.patientId == _currentUser!.id,
        )
        .toList();
  }

  List<AdmissionRecord> get myAdmissions {
    if (_currentUser == null) return [];

    return _admissions
        .where(
          (admission) => admission.patientId == _currentUser!.id,
        )
        .toList();
  }
}
