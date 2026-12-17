import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hospital_management_system/data/hospital_store.dart';
import 'package:hospital_management_system/main.dart';

void main() {
  test('demo records support create, update, and delete', () async {
    final store = HospitalStore();
    await store.signIn(
      email: 'admin@example.test',
      password: 'not-stored',
      role: UserRole.administrator,
    );

    await store.saveRecord('departments', {
      'name': 'Dermatology',
      'status': 'Open',
    }, id: 'department-test');
    expect(
      store
          .visibleRecords('departments')
          .any((record) => record['name'] == 'Dermatology'),
      isTrue,
    );

    await store.saveRecord('departments', {
      'name': 'Dermatology',
      'status': 'Renovation',
    }, id: 'department-test');
    expect(
      store
          .visibleRecords('departments')
          .firstWhere((record) => record['id'] == 'department-test')['status'],
      'Renovation',
    );

    await store.deleteRecord('departments', 'department-test');
    expect(
      store
          .visibleRecords('departments')
          .any((record) => record['id'] == 'department-test'),
      isFalse,
    );
  });

  testWidgets('administrator demo opens the dashboard and patient directory', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = HospitalStore();
    await tester.pumpWidget(HospitalApp(store: store));
    await tester.tap(find.text('Explore Administrator demo'));
    await tester.pumpAndSettle();

    expect(find.text('Good morning, Olivia'), findsOneWidget);
    expect(find.text('Hospital staff'), findsOneWidget);

    await tester.tap(find.text('Patients').first);
    await tester.pumpAndSettle();
    expect(
      find.text('Patient directory and care-team assignments.'),
      findsOneWidget,
    );
    expect(find.text('Add patient'), findsOneWidget);
    expect(find.text('Alex Morgan'), findsWidgets);

    await tester.tap(find.text('Add patient'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Jordan Lee');
    await tester.enterText(fields.at(1), '41');
    await tester.enterText(fields.at(2), '+1 415 555 0199');
    await tester.enterText(fields.at(3), 'jordan.lee@example.com');
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();
    expect(find.text('Jordan Lee'), findsOneWidget);
  });

  testWidgets('patient workspace exposes patient-facing destinations', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = HospitalStore();
    await store.signIn(
      email: 'patient@example.test',
      password: 'not-stored',
      role: UserRole.patient,
    );
    await tester.pumpWidget(HospitalApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Your care team'), findsOneWidget);
    expect(find.text('Browse doctors'), findsOneWidget);
    expect(find.text('Staff'), findsNothing);
    expect(find.text('Book an appointment'), findsOneWidget);

    await tester.tap(find.text('Notifications').first);
    await tester.pumpAndSettle();
    expect(store.visibleRecords('notifications').length, 1);
    await tester.tap(find.byTooltip('Record actions').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Mark read'));
    await tester.pumpAndSettle();
    expect(store.visibleRecords('notifications').single['read'], 'Read');

    await tester.tap(find.text('Dashboard').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book an appointment'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Book appointment').last);
    await tester.pumpAndSettle();
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Dec 20, 2026');
    await tester.enterText(fields.at(1), '02:00 PM');
    await tester.tap(find.text('Save record'));
    await tester.pumpAndSettle();
    expect(store.visibleRecords('appointments').length, 2);
    expect(
      store.visibleRecords('appointments').first['patientId'],
      store.currentUser!.id,
    );
  });

  testWidgets('patient workspace navigates and books on a phone viewport', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = HospitalStore();
    await store.signIn(
      email: 'patient@example.test',
      password: 'not-stored',
      role: UserRole.patient,
    );
    await tester.pumpWidget(HospitalApp(store: store));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Appointments').first);
    await tester.pumpAndSettle();
    expect(find.text('Book appointment'), findsOneWidget);

    await tester.tap(find.text('Book appointment'));
    await tester.pumpAndSettle();
    expect(find.text('Add appointment'), findsOneWidget);
  });

  testWidgets('doctor workspace shows assigned care data only', (tester) async {
    tester.view.physicalSize = const Size(1440, 1000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final store = HospitalStore();
    await store.signIn(
      email: 'doctor@example.test',
      password: 'not-stored',
      role: UserRole.doctor,
    );
    await tester.pumpWidget(HospitalApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('My patients'), findsOneWidget);
    expect(find.text('Recent patient activity'), findsOneWidget);
    expect(find.text('Staff'), findsNothing);
    expect(store.visibleRecords('patients').length, 2);
    expect(store.visibleRecords('appointments').length, 5);
  });
}
