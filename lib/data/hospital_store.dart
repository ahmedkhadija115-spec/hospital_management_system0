import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

enum UserRole {
  administrator('Administrator', 'administrator'),
  doctor('Doctor', 'doctor'),
  patient('Patient', 'patient');

  const UserRole(this.label, this.key);

  final String label;
  final String key;

  static UserRole fromKey(String key) =>
      UserRole.values.firstWhere((role) => role.key == key);
}

class SessionUser {
  const SessionUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.specialty = '',
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String specialty;
}

class FieldSpec {
  const FieldSpec(
    this.key,
    this.label, {
    this.required = true,
    this.options = const [],
    this.multiline = false,
  });

  final String key;
  final String label;
  final bool required;
  final List<String> options;
  final bool multiline;
}

class ModuleSpec {
  const ModuleSpec({
    required this.key,
    required this.label,
    required this.singular,
    required this.description,
    required this.icon,
    required this.fields,
  });

  final String key;
  final String label;
  final String singular;
  final String description;
  final IconData icon;
  final List<FieldSpec> fields;
}

const modules = <ModuleSpec>[
  ModuleSpec(
    key: 'doctors',
    label: 'Doctors',
    singular: 'doctor',
    description: 'Manage medical professionals and their availability.',
    icon: Icons.medical_services_outlined,
    fields: [
      FieldSpec('name', 'Full name'),
      FieldSpec('specialty', 'Specialty'),
      FieldSpec('department', 'Department'),
      FieldSpec('email', 'Email address'),
      FieldSpec('phone', 'Phone'),
      FieldSpec('experience', 'Years of experience'),
      FieldSpec(
        'status',
        'Availability',
        options: ['Available', 'On leave', 'Unavailable'],
      ),
      FieldSpec('accountId', 'Linked account ID', required: false),
    ],
  ),
  ModuleSpec(
    key: 'patients',
    label: 'Patients',
    singular: 'patient',
    description: 'Patient directory and care-team assignments.',
    icon: Icons.personal_injury_outlined,
    fields: [
      FieldSpec('name', 'Full name'),
      FieldSpec('age', 'Age'),
      FieldSpec(
        'gender',
        'Gender',
        options: ['Female', 'Male', 'Non-binary', 'Prefer not to say'],
      ),
      FieldSpec('phone', 'Phone'),
      FieldSpec('email', 'Email address'),
      FieldSpec(
        'bloodGroup',
        'Blood group',
        options: ['A+', 'A-', 'B+', 'B-', 'AB+', 'AB-', 'O+', 'O-'],
      ),
      FieldSpec(
        'assignedDoctorId',
        'Assigned doctor account ID',
        required: false,
      ),
      FieldSpec(
        'status',
        'Patient status',
        options: ['Active', 'Follow-up', 'Discharged'],
      ),
      FieldSpec('accountId', 'Linked account ID', required: false),
    ],
  ),
  ModuleSpec(
    key: 'appointments',
    label: 'Appointments',
    singular: 'appointment',
    description: 'Schedule visits and follow appointment progress.',
    icon: Icons.calendar_month_outlined,
    fields: [
      FieldSpec('patientName', 'Patient name'),
      FieldSpec('patientId', 'Patient account ID'),
      FieldSpec('doctorName', 'Doctor'),
      FieldSpec('doctorId', 'Doctor account ID'),
      FieldSpec('department', 'Department'),
      FieldSpec('date', 'Date (e.g. Dec 18, 2026)'),
      FieldSpec('time', 'Time (e.g. 10:30 AM)'),
      FieldSpec(
        'type',
        'Visit type',
        options: ['In person', 'Video consultation', 'Follow-up'],
      ),
      FieldSpec(
        'status',
        'Status',
        options: ['Pending', 'Confirmed', 'Completed', 'Cancelled'],
      ),
    ],
  ),
  ModuleSpec(
    key: 'departments',
    label: 'Departments',
    singular: 'department',
    description: 'Organize specialties, locations, and clinical teams.',
    icon: Icons.domain_outlined,
    fields: [
      FieldSpec('name', 'Department name'),
      FieldSpec('leadDoctor', 'Department lead'),
      FieldSpec('location', 'Location'),
      FieldSpec('patients', 'Patients this month'),
      FieldSpec('status', 'Status', options: ['Open', 'Renovation']),
    ],
  ),
  ModuleSpec(
    key: 'services',
    label: 'Medical services',
    singular: 'service',
    description: 'Manage consultations, diagnostics, and service fees.',
    icon: Icons.health_and_safety_outlined,
    fields: [
      FieldSpec('name', 'Service name'),
      FieldSpec('department', 'Department'),
      FieldSpec('duration', 'Duration'),
      FieldSpec('fee', 'Fee'),
      FieldSpec('status', 'Status', options: ['Active', 'Paused']),
    ],
  ),
  ModuleSpec(
    key: 'staff',
    label: 'Staff',
    singular: 'staff member',
    description: 'Keep hospital operations and team contacts organized.',
    icon: Icons.groups_2_outlined,
    fields: [
      FieldSpec('name', 'Full name'),
      FieldSpec('role', 'Job title'),
      FieldSpec('department', 'Department'),
      FieldSpec('email', 'Email address'),
      FieldSpec('phone', 'Phone'),
      FieldSpec('shift', 'Shift', options: ['Morning', 'Evening', 'Night']),
      FieldSpec('status', 'Status', options: ['On duty', 'Off duty']),
    ],
  ),
  ModuleSpec(
    key: 'medicalRecords',
    label: 'Medical records',
    singular: 'medical record',
    description: 'Document diagnoses, care plans, and clinical follow-ups.',
    icon: Icons.assignment_outlined,
    fields: [
      FieldSpec('patientName', 'Patient'),
      FieldSpec('patientId', 'Patient account ID'),
      FieldSpec('doctorName', 'Clinician'),
      FieldSpec('doctorId', 'Doctor account ID'),
      FieldSpec('date', 'Date'),
      FieldSpec('diagnosis', 'Diagnosis', multiline: true),
      FieldSpec('prescription', 'Treatment / prescription', multiline: true),
      FieldSpec(
        'status',
        'Status',
        options: ['Active', 'Follow-up', 'Resolved'],
      ),
    ],
  ),
  ModuleSpec(
    key: 'notifications',
    label: 'Notifications',
    singular: 'notification',
    description: 'Share timely care updates with the right people.',
    icon: Icons.notifications_none_rounded,
    fields: [
      FieldSpec('title', 'Title'),
      FieldSpec('message', 'Message', multiline: true),
      FieldSpec(
        'audience',
        'Audience',
        options: ['All', 'Administrator', 'Doctor', 'Patient'],
      ),
      FieldSpec('date', 'Date'),
      FieldSpec('read', 'Read status', options: ['Unread', 'Read']),
    ],
  ),
];

class HospitalStore extends ChangeNotifier {
  SessionUser? currentUser;
  Object? startupError;
  bool firebaseEnabled = false;
  bool busy = false;
  final Map<String, List<Map<String, dynamic>>> records = {};

  HospitalStore() {
    for (final module in modules) {
      records[module.key] = _demoRecords[module.key]!
          .map((record) => Map<String, dynamic>.from(record))
          .toList();
    }
  }

  void enableFirebase() {
    firebaseEnabled = true;
    for (final key in records.keys) {
      records[key] = [];
    }
  }

  void setStartupError(Object error) {
    startupError = error;
    notifyListeners();
  }

  Future<void> restoreSession() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    _clearRecords();
    try {
      currentUser = await _loadUser(user);
      await _loadVisibleRecords();
      notifyListeners();
    } catch (_) {
      currentUser = null;
      _clearRecords();
      await FirebaseAuth.instance.signOut();
      rethrow;
    }
  }

  Future<void> signIn({
    required String email,
    required String password,
    required UserRole role,
    String? name,
  }) async {
    busy = true;
    notifyListeners();
    try {
      if (firebaseEnabled) {
        _clearRecords();
        try {
          final credential = await FirebaseAuth.instance
              .signInWithEmailAndPassword(
                email: email.trim().toLowerCase(),
                password: password,
              );
          final user = credential.user;
          if (user == null) {
            throw StateError('Authentication returned no user.');
          }
          currentUser = await _loadUser(user);
          await _loadVisibleRecords();
        } catch (_) {
          currentUser = null;
          _clearRecords();
          await FirebaseAuth.instance.signOut();
          rethrow;
        }
      } else {
        currentUser = SessionUser(
          id: _demoAccountId(role),
          name: name?.trim().isNotEmpty == true
              ? name!.trim()
              : _demoName(role),
          email: email.trim(),
          role: role,
          specialty: role == UserRole.doctor ? 'Cardiology' : '',
        );
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
    required UserRole role,
  }) async {
    busy = true;
    notifyListeners();
    try {
      if (firebaseEnabled) {
        if (role != UserRole.patient) {
          throw StateError(
            'Self-registration is limited to patients. Hospital staff accounts '
            'must be provisioned by an administrator.',
          );
        }
        final credential = await FirebaseAuth.instance
            .createUserWithEmailAndPassword(
              email: email.trim().toLowerCase(),
              password: password,
            );
        final user = credential.user;
        if (user == null) throw StateError('Account creation failed.');
        final firestore = FirebaseFirestore.instance;
        final batch = firestore.batch();
        batch.set(firestore.collection('users').doc(user.uid), {
          'name': name.trim(),
          'email': email.trim().toLowerCase(),
          'role': UserRole.patient.key,
          'createdAt': FieldValue.serverTimestamp(),
        });
        batch.set(firestore.collection('patients').doc(user.uid), {
          'name': name.trim(),
          'email': email.trim().toLowerCase(),
          'accountId': user.uid,
          'assignedDoctorId': '',
          'status': 'Active',
          'createdAt': FieldValue.serverTimestamp(),
        });
        try {
          await batch.commit();
        } catch (error) {
          try {
            await user.delete();
          } catch (cleanupError) {
            throw StateError(
              'Profile setup failed ($error), and the new authentication '
              'account could not be removed ($cleanupError).',
            );
          }
          rethrow;
        }
        currentUser = SessionUser(
          id: user.uid,
          name: name.trim(),
          email: email.trim().toLowerCase(),
          role: UserRole.patient,
        );
        try {
          await _loadVisibleRecords();
        } catch (_) {
          currentUser = null;
          _clearRecords();
          await FirebaseAuth.instance.signOut();
          rethrow;
        }
      } else {
        currentUser = SessionUser(
          id: 'demo-${DateTime.now().microsecondsSinceEpoch}',
          name: name.trim(),
          email: email.trim(),
          role: role,
        );
      }
    } finally {
      busy = false;
      notifyListeners();
    }
  }

  Future<void> sendPasswordReset(String email) async {
    if (!firebaseEnabled) {
      throw StateError(
        'Password reset is available once your Firebase project is connected.',
      );
    }
    await FirebaseAuth.instance.sendPasswordResetEmail(
      email: email.trim().toLowerCase(),
    );
  }

  Future<void> signOut() async {
    if (firebaseEnabled) await FirebaseAuth.instance.signOut();
    currentUser = null;
    _clearRecords();
    notifyListeners();
  }

  List<Map<String, dynamic>> visibleRecords(String key) {
    final user = currentUser;
    final values = records[key] ?? [];
    if (user == null || user.role == UserRole.administrator) {
      return values;
    }
    if (user.role == UserRole.patient) {
      if (key == 'appointments' || key == 'medicalRecords') {
        return values.where((row) => row['patientId'] == user.id).toList();
      }
      if (key == 'patients') {
        return values
            .where((row) => row['accountId'] == user.id || row['id'] == user.id)
            .toList();
      }
      if (key == 'notifications') {
        return values
            .where(
              (row) =>
                  row['audience'] == 'All' ||
                  row['audience'] == user.role.label,
            )
            .toList();
      }
    }
    if (user.role == UserRole.doctor) {
      if (key == 'appointments' || key == 'medicalRecords') {
        return values.where((row) => row['doctorId'] == user.id).toList();
      }
      if (key == 'patients') {
        return values
            .where((row) => row['assignedDoctorId'] == user.id)
            .toList();
      }
      if (key == 'doctors') {
        return values
            .where((row) => row['accountId'] == user.id || row['id'] == user.id)
            .toList();
      }
      if (key == 'notifications') {
        return values
            .where(
              (row) =>
                  row['audience'] == 'All' ||
                  row['audience'] == user.role.label,
            )
            .toList();
      }
    }
    return values;
  }

  Future<void> saveRecord(
    String collection,
    Map<String, dynamic> values, {
    String? id,
  }) async {
    final user = currentUser;
    if (user == null) throw StateError('Sign in before saving records.');
    final cleanValues = Map<String, dynamic>.from(values)..remove('id');
    final accountId = cleanValues['accountId']?.toString().trim() ?? '';
    final linkByAccountId =
        firebaseEnabled &&
        (collection == 'doctors' || collection == 'patients') &&
        accountId.isNotEmpty;
    if (linkByAccountId) cleanValues['accountId'] = accountId;
    final docId = linkByAccountId
        ? accountId
        : id ?? 'record-${DateTime.now().microsecondsSinceEpoch}';
    if (firebaseEnabled) {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();
      batch.set(
        firestore.collection(collection).doc(docId),
        cleanValues,
        SetOptions(merge: true),
      );
      if (id != null && id != docId) {
        batch.delete(firestore.collection(collection).doc(id));
      }
      await batch.commit();
    }
    final list = records[collection]!;
    if (id != null && id != docId) {
      list.removeWhere((row) => row['id'] == id);
    }
    final index = list.indexWhere((row) => row['id'] == docId);
    final updated = {'id': docId, ...cleanValues};
    if (index == -1) {
      list.insert(0, updated);
    } else {
      list[index] = updated;
    }
    notifyListeners();
  }

  Future<void> deleteRecord(String collection, String id) async {
    if (firebaseEnabled) {
      await FirebaseFirestore.instance.collection(collection).doc(id).delete();
    }
    records[collection]!.removeWhere((record) => record['id'] == id);
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String name,
    required String email,
    required String specialty,
  }) async {
    final user = currentUser!;
    final normalizedEmail = email.trim().toLowerCase();
    var emailVerificationPending = false;
    if (firebaseEnabled) {
      final profileChanges = <String, dynamic>{
        'name': name.trim(),
        'specialty': specialty.trim(),
        'role': user.role.key,
        'updatedAt': FieldValue.serverTimestamp(),
      };
      if (normalizedEmail != user.email) {
        await FirebaseAuth.instance.currentUser!.verifyBeforeUpdateEmail(
          normalizedEmail,
        );
        emailVerificationPending = true;
      } else {
        profileChanges['email'] = normalizedEmail;
      }
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();
      batch.set(
        firestore.collection('users').doc(user.id),
        profileChanges,
        SetOptions(merge: true),
      );
      if (user.role == UserRole.patient) {
        batch.set(firestore.collection('patients').doc(user.id), {
          'name': name.trim(),
          if (!emailVerificationPending) 'email': normalizedEmail,
        }, SetOptions(merge: true));
      } else if (user.role == UserRole.doctor) {
        batch.set(firestore.collection('doctors').doc(user.id), {
          'name': name.trim(),
          if (!emailVerificationPending) 'email': normalizedEmail,
          'specialty': specialty.trim(),
        }, SetOptions(merge: true));
      }
      await batch.commit();
    }
    currentUser = SessionUser(
      id: user.id,
      name: name.trim(),
      email: emailVerificationPending ? user.email : normalizedEmail,
      role: user.role,
      specialty: specialty.trim(),
    );
    notifyListeners();
    return emailVerificationPending;
  }

  Future<SessionUser> _loadUser(User user) async {
    final profile = await _readUserProfile(user.uid);
    if (profile == null) {
      await FirebaseAuth.instance.signOut();
      throw StateError(
        'The signed-in account does not have a hospital profile.',
      );
    }
    final session = _sessionFromMap(user.uid, profile, user.email ?? '');
    if (user.email != null && profile['email'] != user.email) {
      final firestore = FirebaseFirestore.instance;
      final batch = firestore.batch();
      batch.set(firestore.collection('users').doc(user.uid), {
        'email': user.email,
      }, SetOptions(merge: true));
      if (session.role == UserRole.doctor) {
        batch.set(firestore.collection('doctors').doc(user.uid), {
          'email': user.email,
        }, SetOptions(merge: true));
      } else if (session.role == UserRole.patient) {
        batch.set(firestore.collection('patients').doc(user.uid), {
          'email': user.email,
        }, SetOptions(merge: true));
      }
      await batch.commit();
      profile['email'] = user.email;
    }
    if (session.role == UserRole.doctor) {
      final doctor = await FirebaseFirestore.instance
          .collection('doctors')
          .doc(user.uid)
          .get();
      if (!doctor.exists || doctor.data()?['accountId'] != user.uid) {
        throw StateError(
          'Ask your administrator to link your doctor directory record to '
          'your Firebase account before signing in.',
        );
      }
    } else if (session.role == UserRole.patient) {
      final patient = await FirebaseFirestore.instance
          .collection('patients')
          .doc(user.uid)
          .get();
      if (!patient.exists || patient.data()?['accountId'] != user.uid) {
        throw StateError(
          'Your patient account is not linked to a patient record. '
          'Contact your hospital administrator.',
        );
      }
    }
    return _sessionFromMap(user.uid, profile, user.email ?? '');
  }

  Future<Map<String, dynamic>?> _readUserProfile(String uid) async {
    final snapshot = await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .get();
    return snapshot.data();
  }

  SessionUser _sessionFromMap(
    String uid,
    Map<String, dynamic> profile,
    String fallbackEmail,
  ) {
    final role = UserRole.fromKey(profile['role'] as String);
    return SessionUser(
      id: uid,
      name: profile['name'] as String? ?? 'Hospital user',
      email: profile['email'] as String? ?? fallbackEmail,
      role: role,
      specialty: profile['specialty'] as String? ?? '',
    );
  }

  Future<void> _loadVisibleRecords() async {
    final user = currentUser!;
    final firestore = FirebaseFirestore.instance;
    for (final module in modules) {
      final key = module.key;
      Query<Map<String, dynamic>> query = firestore.collection(key);
      if (user.role == UserRole.doctor) {
        if (key == 'appointments' || key == 'medicalRecords') {
          query = query.where('doctorId', isEqualTo: user.id);
        } else if (key == 'patients') {
          query = query.where('assignedDoctorId', isEqualTo: user.id);
        } else if (key == 'doctors') {
          query = query.where('accountId', isEqualTo: user.id);
        } else if (key == 'notifications') {
          final targeted = await firestore
              .collection(key)
              .where('audience', isEqualTo: user.role.label)
              .get();
          final broadcast = await firestore
              .collection(key)
              .where('audience', isEqualTo: 'All')
              .get();
          records[key] = [...targeted.docs, ...broadcast.docs]
              .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
              .toList();
          continue;
        } else if (key != 'departments' && key != 'services') {
          continue;
        }
      } else if (user.role == UserRole.patient) {
        if (key == 'appointments' || key == 'medicalRecords') {
          query = query.where('patientId', isEqualTo: user.id);
        } else if (key == 'patients') {
          query = query.where('accountId', isEqualTo: user.id);
        } else if (key == 'notifications') {
          final targeted = await firestore
              .collection(key)
              .where('audience', isEqualTo: user.role.label)
              .get();
          final broadcast = await firestore
              .collection(key)
              .where('audience', isEqualTo: 'All')
              .get();
          records[key] = [...targeted.docs, ...broadcast.docs]
              .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
              .toList();
          continue;
        } else if (key != 'doctors' &&
            key != 'departments' &&
            key != 'services') {
          continue;
        }
      }
      final snapshot = await query.get();
      records[key] = snapshot.docs
          .map((doc) => <String, dynamic>{'id': doc.id, ...doc.data()})
          .toList();
    }
  }

  void _clearRecords() {
    for (final key in records.keys) {
      records[key] = [];
    }
  }
}

String _demoAccountId(UserRole role) => switch (role) {
  UserRole.administrator => 'demo-admin',
  UserRole.doctor => 'demo-doctor',
  UserRole.patient => 'demo-patient',
};

String _demoName(UserRole role) => switch (role) {
  UserRole.administrator => 'Olivia Bennett',
  UserRole.doctor => 'Dr. James Wilson',
  UserRole.patient => 'Alex Morgan',
};

final Map<String, List<Map<String, dynamic>>> _demoRecords = {
  'doctors': [
    {
      'id': 'doc-1',
      'name': 'Dr. James Wilson',
      'specialty': 'Cardiology',
      'department': 'Cardiology',
      'email': 'j.wilson@lumacare.demo',
      'phone': '+1 (415) 555-0134',
      'experience': '12 years',
      'status': 'Available',
      'accountId': 'demo-doctor',
    },
    {
      'id': 'doc-2',
      'name': 'Dr. Sophia Chen',
      'specialty': 'Neurology',
      'department': 'Neurology',
      'email': 's.chen@lumacare.demo',
      'phone': '+1 (415) 555-0172',
      'experience': '9 years',
      'status': 'Available',
      'accountId': 'doc-2',
    },
    {
      'id': 'doc-3',
      'name': 'Dr. Ethan Patel',
      'specialty': 'Pediatrics',
      'department': 'Pediatrics',
      'email': 'e.patel@lumacare.demo',
      'phone': '+1 (415) 555-0191',
      'experience': '7 years',
      'status': 'On leave',
      'accountId': 'doc-3',
    },
    {
      'id': 'doc-4',
      'name': 'Dr. Mia Rodriguez',
      'specialty': 'Orthopedics',
      'department': 'Orthopedics',
      'email': 'm.rodriguez@lumacare.demo',
      'phone': '+1 (415) 555-0148',
      'experience': '11 years',
      'status': 'Available',
      'accountId': 'doc-4',
    },
  ],
  'patients': [
    {
      'id': 'pat-1',
      'name': 'Alex Morgan',
      'age': '34',
      'gender': 'Female',
      'phone': '+1 (415) 555-0101',
      'email': 'alex.morgan@example.com',
      'bloodGroup': 'O+',
      'assignedDoctorId': 'demo-doctor',
      'accountId': 'demo-patient',
      'status': 'Active',
    },
    {
      'id': 'pat-2',
      'name': 'Noah Williams',
      'age': '52',
      'gender': 'Male',
      'phone': '+1 (415) 555-0102',
      'email': 'noah.williams@example.com',
      'bloodGroup': 'A+',
      'assignedDoctorId': 'demo-doctor',
      'status': 'Follow-up',
    },
    {
      'id': 'pat-3',
      'name': 'Isabella Garcia',
      'age': '27',
      'gender': 'Female',
      'phone': '+1 (415) 555-0103',
      'email': 'isabella.garcia@example.com',
      'bloodGroup': 'B+',
      'assignedDoctorId': 'doc-2',
      'status': 'Active',
    },
    {
      'id': 'pat-4',
      'name': 'Liam Thompson',
      'age': '45',
      'gender': 'Male',
      'phone': '+1 (415) 555-0104',
      'email': 'liam.thompson@example.com',
      'bloodGroup': 'AB+',
      'assignedDoctorId': 'doc-3',
      'status': 'Discharged',
    },
  ],
  'appointments': [
    {
      'id': 'apt-1',
      'patientName': 'Alex Morgan',
      'patientId': 'demo-patient',
      'doctorName': 'Dr. James Wilson',
      'doctorId': 'demo-doctor',
      'department': 'Cardiology',
      'date': 'Dec 17, 2026',
      'time': '09:30 AM',
      'type': 'In person',
      'status': 'Confirmed',
    },
    {
      'id': 'apt-2',
      'patientName': 'Noah Williams',
      'patientId': 'pat-2',
      'doctorName': 'Dr. Sophia Chen',
      'doctorId': 'demo-doctor',
      'department': 'Neurology',
      'date': 'Dec 17, 2026',
      'time': '10:15 AM',
      'type': 'Follow-up',
      'status': 'Pending',
    },
    {
      'id': 'apt-3',
      'patientName': 'Isabella Garcia',
      'patientId': 'pat-3',
      'doctorName': 'Dr. James Wilson',
      'doctorId': 'demo-doctor',
      'department': 'Cardiology',
      'date': 'Dec 17, 2026',
      'time': '11:00 AM',
      'type': 'Video consultation',
      'status': 'Confirmed',
    },
    {
      'id': 'apt-4',
      'patientName': 'Liam Thompson',
      'patientId': 'pat-4',
      'doctorName': 'Dr. Ethan Patel',
      'doctorId': 'demo-doctor',
      'department': 'Pediatrics',
      'date': 'Dec 18, 2026',
      'time': '02:30 PM',
      'type': 'In person',
      'status': 'Completed',
    },
    {
      'id': 'apt-5',
      'patientName': 'Maya Robinson',
      'patientId': 'pat-5',
      'doctorName': 'Dr. James Wilson',
      'doctorId': 'demo-doctor',
      'department': 'Cardiology',
      'date': 'Dec 19, 2026',
      'time': '03:00 PM',
      'type': 'In person',
      'status': 'Pending',
    },
  ],
  'departments': [
    {
      'id': 'dep-1',
      'name': 'Cardiology',
      'leadDoctor': 'Dr. James Wilson',
      'location': 'East wing · 2nd floor',
      'patients': '284',
      'status': 'Open',
    },
    {
      'id': 'dep-2',
      'name': 'Neurology',
      'leadDoctor': 'Dr. Sophia Chen',
      'location': 'West wing · 3rd floor',
      'patients': '198',
      'status': 'Open',
    },
    {
      'id': 'dep-3',
      'name': 'Pediatrics',
      'leadDoctor': 'Dr. Ethan Patel',
      'location': 'North wing · 1st floor',
      'patients': '312',
      'status': 'Open',
    },
    {
      'id': 'dep-4',
      'name': 'Orthopedics',
      'leadDoctor': 'Dr. Mia Rodriguez',
      'location': 'East wing · 4th floor',
      'patients': '156',
      'status': 'Open',
    },
  ],
  'services': [
    {
      'id': 'srv-1',
      'name': 'Cardiology consultation',
      'department': 'Cardiology',
      'duration': '30 min',
      'fee': '\$120',
      'status': 'Active',
    },
    {
      'id': 'srv-2',
      'name': 'ECG / EKG',
      'department': 'Cardiology',
      'duration': '20 min',
      'fee': '\$80',
      'status': 'Active',
    },
    {
      'id': 'srv-3',
      'name': 'Neurology consultation',
      'department': 'Neurology',
      'duration': '45 min',
      'fee': '\$150',
      'status': 'Active',
    },
  ],
  'staff': [
    {
      'id': 'stf-1',
      'name': 'Emma Johnson',
      'role': 'Head nurse',
      'department': 'Cardiology',
      'email': 'emma.johnson@lumacare.demo',
      'phone': '+1 (415) 555-0221',
      'shift': 'Morning',
      'status': 'On duty',
    },
    {
      'id': 'stf-2',
      'name': 'Oliver Brown',
      'role': 'Lab technician',
      'department': 'Diagnostics',
      'email': 'oliver.brown@lumacare.demo',
      'phone': '+1 (415) 555-0222',
      'shift': 'Evening',
      'status': 'On duty',
    },
    {
      'id': 'stf-3',
      'name': 'Ava Davis',
      'role': 'Patient coordinator',
      'department': 'Administration',
      'email': 'ava.davis@lumacare.demo',
      'phone': '+1 (415) 555-0223',
      'shift': 'Morning',
      'status': 'Off duty',
    },
  ],
  'medicalRecords': [
    {
      'id': 'med-1',
      'patientName': 'Alex Morgan',
      'patientId': 'demo-patient',
      'doctorName': 'Dr. James Wilson',
      'doctorId': 'demo-doctor',
      'date': 'Dec 10, 2026',
      'diagnosis': 'Mild hypertension',
      'prescription': 'Lifestyle changes and daily blood-pressure monitoring.',
      'status': 'Follow-up',
    },
    {
      'id': 'med-2',
      'patientName': 'Noah Williams',
      'patientId': 'pat-2',
      'doctorName': 'Dr. James Wilson',
      'doctorId': 'demo-doctor',
      'date': 'Dec 12, 2026',
      'diagnosis': 'Seasonal asthma',
      'prescription': 'Inhaler as prescribed; review in four weeks.',
      'status': 'Active',
    },
    {
      'id': 'med-3',
      'patientName': 'Isabella Garcia',
      'patientId': 'pat-3',
      'doctorName': 'Dr. Sophia Chen',
      'doctorId': 'demo-doctor',
      'date': 'Dec 13, 2026',
      'diagnosis': 'Migraine',
      'prescription': 'Hydration plan and symptom diary.',
      'status': 'Follow-up',
    },
  ],
  'notifications': [
    {
      'id': 'ntf-1',
      'title': 'Appointment confirmed',
      'message': 'Your cardiology visit is scheduled for tomorrow at 9:30 AM.',
      'audience': 'Patient',
      'date': 'Today · 9:12 AM',
      'read': 'Unread',
    },
    {
      'id': 'ntf-2',
      'title': 'New patient assigned',
      'message': 'A new patient has been added to your care team.',
      'audience': 'Doctor',
      'date': 'Today · 8:45 AM',
      'read': 'Unread',
    },
    {
      'id': 'ntf-3',
      'title': 'Weekly operations report',
      'message': 'Your hospital performance summary is ready to review.',
      'audience': 'Administrator',
      'date': 'Yesterday',
      'read': 'Read',
    },
  ],
};
