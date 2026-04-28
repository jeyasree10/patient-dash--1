// lib/screens/admin_panel.dart

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/models.dart';
import '../services/app_state.dart';

import 'login_screen.dart';

class AdminPanel extends StatefulWidget {
  const AdminPanel({super.key});

  @override
  State<AdminPanel> createState() => _AdminPanelState();
}

class _AdminPanelState extends State<AdminPanel> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      const _AdminDashboardHome(),
      const _AdminReports(),
      const _AdminAdmissions(),
      const _AdminPatients(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: [
            Icon(Icons.admin_panel_settings, color: Colors.white),
            SizedBox(width: 8),
            Text(
              'Admin Panel',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              context.read<AppState>().logout();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const LoginScreen(),
                ),
              );
            },
          ),
        ],
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: (i) {
          setState(() {
            _selectedIndex = i;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.assignment),
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.local_hospital),
            label: 'Admissions',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.people),
            label: 'Patients',
          ),
        ],
      ),
    );
  }
}

class _AdminDashboardHome extends StatelessWidget {
  const _AdminDashboardHome();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    final pending = state.reports.where((r) => r.status == 'pending').length;

    final admitted =
        state.admissions.where((a) => a.status == 'admitted').length;

    final discharged =
        state.admissions.where((a) => a.status == 'discharged').length;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            "Overview",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.4,
            children: [
              _statCard(
                "Pending Reports",
                pending.toString(),
                Icons.hourglass_empty,
                Colors.orange,
              ),
              _statCard(
                "Currently Admitted",
                admitted.toString(),
                Icons.local_hospital,
                Colors.blue,
              ),
              _statCard(
                "Discharged",
                discharged.toString(),
                Icons.exit_to_app,
                Colors.purple,
              ),
              _statCard(
                "Total Patients",
                state.users.where((u) => u.role == 'patient').length.toString(),
                Icons.people,
                Colors.green,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const Text(
            "Pending Actions",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          ...state.reports
              .where((r) => r.status == 'pending')
              .map(
                (r) => _PendingReportCard(report: r),
              )
              .toList(),
        ],
      ),
    );
  }

  Widget _statCard(
    String label,
    String value,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: color,
              size: 30,
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PendingReportCard extends StatelessWidget {
  final EmergencyReport report;

  const _PendingReportCard({
    required this.report,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Text(
              report.patientName,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 8),
            Text(report.emergencyType),
            Text(report.description),
            Text(report.location),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _updateStatus(
                        context,
                        report.id,
                        "accepted",
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                    ),
                    child: const Text(
                      "Accept",
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _updateStatus(
                        context,
                        report.id,
                        "rejected",
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                    ),
                    child: const Text(
                      "Reject",
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      _updateStatus(
                        context,
                        report.id,
                        "admitted",
                      );
                    },
                    child: const Text(
                      "Admit",
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _updateStatus(
    BuildContext context,
    String id,
    String status,
  ) {
    final appState = context.read<AppState>();

    appState.updateReportStatus(id, status);

    String finalStatus = "";

    if (status == "accepted") {
      finalStatus = "Admission Accepted";
    } else if (status == "rejected") {
      finalStatus = "Admission Rejected";
    } else if (status == "admitted") {
      finalStatus = "Patient Admitted";
    } else if (status == "discharged") {
      finalStatus = "Patient Discharged";
    } else {
      finalStatus = "Pending";
    }

    appState.updateAdmissionStatus(
      hospital: appState.hospitalName.isEmpty
          ? "City General Hospital"
          : appState.hospitalName,
      emergency: appState.emergencyType,
      desc: appState.description,
      time: DateTime.now().toString(),
      status: finalStatus,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          "Status Updated: $finalStatus",
        ),
        backgroundColor: _statusColor(status),
      ),
    );
  }
}

class _AdminReports extends StatelessWidget {
  const _AdminReports();

  @override
  Widget build(BuildContext context) {
    final reports = context.watch<AppState>().reports;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: reports.length,
      itemBuilder: (_, i) {
        final report = reports[i];

        return Card(
          child: ListTile(
            title: Text(report.patientName),
            subtitle: Text(report.emergencyType),
          ),
        );
      },
    );
  }
}

class _AdminAdmissions extends StatelessWidget {
  const _AdminAdmissions();

  @override
  Widget build(BuildContext context) {
    final admissions = context.watch<AppState>().admissions;

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: admissions.length,
      itemBuilder: (_, i) {
        return _AdminAdmissionCard(
          admission: admissions[i],
        );
      },
    );
  }
}

class _AdminAdmissionCard extends StatelessWidget {
  final AdmissionRecord admission;

  const _AdminAdmissionCard({
    required this.admission,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(admission.patientName),
        subtitle: Text(admission.hospitalName),
        trailing: admission.status == "admitted"
            ? ElevatedButton(
                onPressed: () {
                  final appState = context.read<AppState>();

                  appState.dischargePatient(
                    admission.id,
                  );

                  appState.updateAdmissionStatus(
                    hospital: admission.hospitalName,
                    emergency: "Emergency Case",
                    desc: "Patient Discharged",
                    time: DateTime.now().toString(),
                    status: "Patient Discharged",
                  );

                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text(
                        "Patient Discharged",
                      ),
                    ),
                  );
                },
                child: const Text(
                  "Discharge",
                ),
              )
            : null,
      ),
    );
  }
}

class _AdminPatients extends StatelessWidget {
  const _AdminPatients();

  @override
  Widget build(BuildContext context) {
    final patients = context
        .watch<AppState>()
        .users
        .where((u) => u.role == 'patient')
        .toList();

    return ListView.builder(
      itemCount: patients.length,
      itemBuilder: (_, i) {
        final patient = patients[i];

        return Card(
          child: ListTile(
            title: Text(patient.fullName),
            subtitle: Text(patient.email),
          ),
        );
      },
    );
  }
}

Color _statusColor(String status) {
  final value = status.toLowerCase();

  if (value.contains("accept")) {
    return Colors.green;
  }

  if (value.contains("reject")) {
    return Colors.red;
  }

  if (value.contains("admit")) {
    return Colors.blue;
  }

  if (value.contains("discharge")) {
    return Colors.orange;
  }

  return Colors.grey;
}
