import 'package:flutter/material.dart';

import '../data/hospital_store.dart';

const _teal = Color(0xFF159C98);
const _royal = Color(0xFF2D65C8);
const _navy = Color(0xFF122C43);
const _muted = Color(0xFF657D8E);
const _line = Color(0xFFDCE7EE);

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.store,
    required this.onNavigate,
  });

  final HospitalStore store;
  final ValueChanged<String> onNavigate;

  @override
  Widget build(BuildContext context) {
    switch (store.currentUser!.role) {
      case UserRole.administrator:
        return _administratorDashboard(context);
      case UserRole.doctor:
        return _doctorDashboard(context);
      case UserRole.patient:
        return _patientDashboard(context);
    }
  }

  Widget _administratorDashboard(BuildContext context) {
    final patients = store.visibleRecords('patients');
    final doctors = store.visibleRecords('doctors');
    final appointments = store.visibleRecords('appointments');
    final staff = store.visibleRecords('staff');
    return _PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WelcomeBanner(
            greeting:
                'Good morning, ${store.currentUser!.name.split(' ').first}',
            subtitle: 'Here is what is happening across your hospital today.',
            tag: 'TUESDAY · DECEMBER 16',
            actionLabel: 'Add patient',
            onAction: () => onNavigate('patients'),
            photo: 'assets/images/care_team.jpg',
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              _MetricCard(
                title: 'Total patients',
                value: '${patients.length}',
                change: '+12.8%',
                icon: Icons.personal_injury_outlined,
                photo: 'assets/images/care_team.jpg',
                tint: const Color(0xFFDCEAF8),
                iconColor: const Color(0xFF2D65C8),
                onTap: () => onNavigate('patients'),
              ),
              _MetricCard(
                title: 'Medical team',
                value: '${doctors.length}',
                change: '+2 this month',
                icon: Icons.medical_services_outlined,
                photo: 'assets/images/doctor_rodriguez.jpg',
                tint: const Color(0xFFD9EFEC),
                iconColor: const Color(0xFF168B8A),
                onTap: () => onNavigate('doctors'),
              ),
              _MetricCard(
                title: 'Appointments',
                value: '${appointments.length}',
                change: '+8.2%',
                icon: Icons.calendar_month_outlined,
                photo: 'assets/images/hospital.jpg',
                tint: const Color(0xFFDCEFE3),
                iconColor: const Color(0xFF26714F),
                onTap: () => onNavigate('appointments'),
              ),
              _MetricCard(
                title: 'Hospital staff',
                value: '${staff.length}',
                change: 'Across 4 shifts',
                icon: Icons.groups_2_outlined,
                photo: 'assets/images/care_team.jpg',
                tint: const Color(0xFFDDEAF2),
                iconColor: const Color(0xFF17496C),
                onTap: () => onNavigate('staff'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          LayoutBuilder(
            builder: (context, constraints) {
              final wide = constraints.maxWidth > 900;
              final analytics = _AnalyticsCard(
                appointments: appointments,
                onViewAll: () => onNavigate('appointments'),
              );
              final departments = _DepartmentCard(
                departments: store.visibleRecords('departments'),
                onViewAll: () => onNavigate('departments'),
              );
              if (!wide) {
                return Column(
                  children: [
                    analytics,
                    const SizedBox(height: 17),
                    departments,
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: analytics),
                  const SizedBox(width: 17),
                  Expanded(flex: 4, child: departments),
                ],
              );
            },
          ),
          const SizedBox(height: 22),
          _UpcomingAppointments(
            appointments: appointments,
            onViewAll: () => onNavigate('appointments'),
          ),
          const SizedBox(height: 25),
          const _DemoNotice(),
        ],
      ),
    );
  }

  Widget _doctorDashboard(BuildContext context) {
    final patients = store.visibleRecords('patients');
    final appointments = store.visibleRecords('appointments');
    final records = store.visibleRecords('medicalRecords');
    final today = appointments
        .where(
          (row) =>
              row['date'].toString().contains('Dec 17') &&
              row['status'] != 'Cancelled',
        )
        .toList();
    return _PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WelcomeBanner(
            greeting:
                'Welcome back, ${store.currentUser!.name.split(' ').last}',
            subtitle:
                'Your care team is ready. Here is your schedule for today.',
            tag: 'YOUR CLINICAL WORKSPACE',
            actionLabel: 'View appointments',
            onAction: () => onNavigate('appointments'),
            photo: 'assets/images/doctor_wilson.jpg',
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              _MetricCard(
                title: 'My patients',
                value: '${patients.length}',
                change: 'Your care team',
                icon: Icons.people_alt_outlined,
                photo: 'assets/images/care_team.jpg',
                tint: const Color(0xFFDCEAF8),
                iconColor: const Color(0xFF2D65C8),
                onTap: () => onNavigate('patients'),
              ),
              _MetricCard(
                title: "Today's visits",
                value: '${today.length}',
                change: 'Scheduled today',
                icon: Icons.today_outlined,
                photo: 'assets/images/doctor_wilson.jpg',
                tint: const Color(0xFFD9EFEC),
                iconColor: const Color(0xFF168B8A),
                onTap: () => onNavigate('appointments'),
              ),
              _MetricCard(
                title: 'Upcoming',
                value:
                    '${appointments.where((row) => row['status'] != 'Completed' && row['status'] != 'Cancelled').length}',
                change: 'Visits to prepare',
                icon: Icons.upcoming_outlined,
                photo: 'assets/images/hospital.jpg',
                tint: const Color(0xFFDCEFE3),
                iconColor: const Color(0xFF26714F),
                onTap: () => onNavigate('appointments'),
              ),
              _MetricCard(
                title: 'Care notes',
                value: '${records.length}',
                change: 'Clinical records',
                icon: Icons.assignment_outlined,
                photo: 'assets/images/doctor_chen.jpg',
                tint: const Color(0xFFDDEAF2),
                iconColor: const Color(0xFF17496C),
                onTap: () => onNavigate('medicalRecords'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _UpcomingAppointments(
            appointments: appointments,
            onViewAll: () => onNavigate('appointments'),
          ),
          const SizedBox(height: 18),
          _CareTeamPanel(
            patients: patients,
            onViewAll: () => onNavigate('patients'),
          ),
          const SizedBox(height: 25),
          const _DemoNotice(),
        ],
      ),
    );
  }

  Widget _patientDashboard(BuildContext context) {
    final appointments = store.visibleRecords('appointments');
    final records = store.visibleRecords('medicalRecords');
    final doctors = store.visibleRecords('doctors');
    final patient = store
        .visibleRecords('patients')
        .where(
          (row) =>
              row['accountId'] == store.currentUser!.id ||
              row['id'] == store.currentUser!.id,
        )
        .firstOrNull;
    final assignedDoctorId = patient?['assignedDoctorId'];
    final doctor = assignedDoctorId == null
        ? null
        : doctors
              .where(
                (row) =>
                    row['accountId'] == assignedDoctorId ||
                    row['id'] == assignedDoctorId,
              )
              .firstOrNull;
    final upcoming = appointments
        .where(
          (row) => row['status'] != 'Completed' && row['status'] != 'Cancelled',
        )
        .toList();
    return _PageBody(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WelcomeBanner(
            greeting: 'Hello, ${store.currentUser!.name.split(' ').first}',
            subtitle:
                'Your health journey, all in one place. We are here for you.',
            tag: 'YOUR PERSONAL CARE SPACE',
            actionLabel: 'Book an appointment',
            onAction: () => onNavigate('appointments'),
            photo: 'assets/images/care_team.jpg',
          ),
          const SizedBox(height: 22),
          Wrap(
            spacing: 15,
            runSpacing: 15,
            children: [
              _MetricCard(
                title: 'Upcoming visits',
                value: '${upcoming.length}',
                change: 'Stay on top of care',
                icon: Icons.calendar_month_outlined,
                photo: 'assets/images/hospital.jpg',
                tint: const Color(0xFFDCEAF8),
                iconColor: const Color(0xFF2D65C8),
                onTap: () => onNavigate('appointments'),
              ),
              _MetricCard(
                title: 'Past appointments',
                value:
                    '${appointments.where((row) => row['status'] == 'Completed').length}',
                change: 'Your care history',
                icon: Icons.history_rounded,
                photo: 'assets/images/care_team.jpg',
                tint: const Color(0xFFD9EFEC),
                iconColor: const Color(0xFF168B8A),
                onTap: () => onNavigate('appointments'),
              ),
              _MetricCard(
                title: 'Health records',
                value: '${records.length}',
                change: 'Secure and personal',
                icon: Icons.health_and_safety_outlined,
                photo: 'assets/images/doctor_patel.jpg',
                tint: const Color(0xFFDCEFE3),
                iconColor: const Color(0xFF26714F),
                onTap: () => onNavigate('medicalRecords'),
              ),
              _MetricCard(
                title: 'Your care team',
                value: doctor == null ? '—' : '1',
                change: doctor?['specialty'] as String? ?? 'Meet your doctor',
                icon: Icons.medical_services_outlined,
                photo: 'assets/images/doctor_wilson.jpg',
                tint: const Color(0xFFDDEAF2),
                iconColor: const Color(0xFF17496C),
                onTap: () => onNavigate('doctors'),
              ),
            ],
          ),
          const SizedBox(height: 22),
          if (doctor != null) ...[
            _AssignedDoctorCard(doctor: doctor),
            const SizedBox(height: 18),
          ],
          _UpcomingAppointments(
            appointments: upcoming,
            onViewAll: () => onNavigate('appointments'),
            patientView: true,
          ),
          const SizedBox(height: 25),
          const _DemoNotice(),
        ],
      ),
    );
  }
}

class _PageBody extends StatelessWidget {
  const _PageBody({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(26, 22, 26, 36),
    child: Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1450),
        child: child,
      ),
    ),
  );
}

class _WelcomeBanner extends StatelessWidget {
  const _WelcomeBanner({
    required this.greeting,
    required this.subtitle,
    required this.tag,
    required this.actionLabel,
    required this.onAction,
    required this.photo,
  });

  final String greeting;
  final String subtitle;
  final String tag;
  final String actionLabel;
  final VoidCallback onAction;
  final String photo;

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    return Container(
      height: compact ? 220 : 205,
      decoration: BoxDecoration(
        color: const Color(0xFF122C43),
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(
            color: Color(0x332D205B),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned(
              right: 0,
              top: 0,
              bottom: 0,
              width: 440,
              child: Image.asset(
                photo,
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => const SizedBox(),
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF122C43),
                    const Color(0xFF17496C).withValues(alpha: .97),
                    const Color(0xFF2D65C8).withValues(alpha: .75),
                    const Color(0xFF159C98).withValues(alpha: .08),
                  ],
                  stops: const [0, .48, .7, 1],
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 20 : 27,
                vertical: compact ? 14 : 18,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    tag,
                    style: TextStyle(
                      color: Color(0xFF9BE0D3),
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.4,
                    ),
                  ),
                  SizedBox(height: compact ? 5 : 8),
                  Text(
                    greeting,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: compact ? 22 : 26,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                    ),
                  ),
                  SizedBox(height: compact ? 4 : 6),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Text(
                      subtitle,
                      style: TextStyle(
                        color: Color(0xFFE0F0F4),
                        fontSize: compact ? 11 : 12,
                        height: 1.45,
                      ),
                    ),
                  ),
                  SizedBox(height: compact ? 10 : 16),
                  FilledButton.icon(
                    onPressed: onAction,
                    icon: const Icon(Icons.arrow_forward_rounded, size: 15),
                    label: Text(actionLabel),
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: _royal,
                      padding: EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: compact ? 7 : 10,
                      ),
                      textStyle: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({
    required this.title,
    required this.value,
    required this.change,
    required this.icon,
    required this.photo,
    required this.tint,
    required this.iconColor,
    required this.onTap,
  });

  final String title;
  final String value;
  final String change;
  final IconData icon;
  final String photo;
  final Color tint;
  final Color iconColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _metricWidth(context),
    child: Material(
      color: iconColor,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            boxShadow: [
              BoxShadow(
                color: iconColor.withValues(alpha: .2),
                blurRadius: 17,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(17),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Opacity(
                    opacity: .45,
                    child: Image.asset(
                      photo,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => ColoredBox(color: iconColor),
                    ),
                  ),
                ),
                Positioned.fill(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          iconColor.withValues(alpha: .78),
                          Color.lerp(
                            iconColor,
                            _navy,
                            .35,
                          )!.withValues(alpha: .68),
                        ],
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(17),
                  child: Row(
                    children: [
                      Container(
                        width: 43,
                        height: 43,
                        decoration: BoxDecoration(
                          color: tint.withValues(alpha: .5),
                          borderRadius: BorderRadius.circular(13),
                        ),
                        child: Icon(icon, size: 21, color: Colors.white),
                      ),
                      const SizedBox(width: 13),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: .9),
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  value,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 23,
                                    height: 1,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const SizedBox(width: 7),
                                Flexible(
                                  child: Padding(
                                    padding: const EdgeInsets.only(bottom: 2),
                                    child: Text(
                                      change,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        color: Color(0xFFB7E8DE),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}

double _metricWidth(BuildContext context) {
  final width = MediaQuery.sizeOf(context).width;
  if (width > 1280) return (width - 360) / 4;
  if (width > 820) return (width - 330) / 2;
  return width - 84;
}

class _AnalyticsCard extends StatelessWidget {
  const _AnalyticsCard({required this.appointments, required this.onViewAll});

  final List<Map<String, dynamic>> appointments;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final points = _weeklyAppointments(appointments);
    final maxCount = points.fold<int>(
      0,
      (maximum, point) => point.count > maximum ? point.count : maximum,
    );
    final scale = maxCount == 0 ? 1 : maxCount;
    final axis = [
      scale,
      (scale * .75).round(),
      (scale * .5).round(),
      (scale * .25).round(),
      0,
    ];
    return _Panel(
      title: 'Appointment overview',
      subtitle: 'This week · live appointment records',
      action: TextButton(onPressed: onViewAll, child: const Text('View all')),
      child: SizedBox(
        height: 212,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Padding(
              padding: const EdgeInsets.only(bottom: 22, right: 10),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (final value in axis) Text('$value', style: _axisStyle),
                ],
              ),
            ),
            Expanded(
              child: CustomPaint(
                painter: _BarChartPainter(
                  points: points,
                  maxCount: scale,
                  todayIndex: DateTime.now().weekday - 1,
                ),
                child: const SizedBox.expand(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

const _axisStyle = TextStyle(color: _muted, fontSize: 9);

class _ChartPoint {
  const _ChartPoint(this.label, this.count);

  final String label;
  final int count;
}

List<_ChartPoint> _weeklyAppointments(List<Map<String, dynamic>> appointments) {
  const weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  final today = DateTime.now();
  final monday = DateTime(
    today.year,
    today.month,
    today.day,
  ).subtract(Duration(days: today.weekday - 1));
  final counts = List<int>.filled(weekdays.length, 0);
  for (final appointment in appointments) {
    if (appointment['status'] == 'Cancelled') continue;
    final date = _parseAppointmentDate(appointment['date']?.toString());
    if (date == null) continue;
    final dayOffset = DateTime(
      date.year,
      date.month,
      date.day,
    ).difference(monday).inDays;
    if (dayOffset >= 0 && dayOffset < counts.length) counts[dayOffset]++;
  }
  return [
    for (var index = 0; index < weekdays.length; index++)
      _ChartPoint(weekdays[index], counts[index]),
  ];
}

DateTime? _parseAppointmentDate(String? value) {
  if (value == null) return null;
  final isoDate = DateTime.tryParse(value);
  if (isoDate != null) return isoDate;
  final match = RegExp(r'^([A-Za-z]{3})\s+(\d{1,2}),?\s+(\d{4})$')
      .firstMatch(value.trim());
  if (match == null) return null;
  const months = {
    'Jan': 1,
    'Feb': 2,
    'Mar': 3,
    'Apr': 4,
    'May': 5,
    'Jun': 6,
    'Jul': 7,
    'Aug': 8,
    'Sep': 9,
    'Oct': 10,
    'Nov': 11,
    'Dec': 12,
  };
  final month = months[match.group(1)];
  if (month == null) return null;
  return DateTime(
    int.parse(match.group(3)!),
    month,
    int.parse(match.group(2)!),
  );
}

class _BarChartPainter extends CustomPainter {
  const _BarChartPainter({
    required this.points,
    required this.maxCount,
    required this.todayIndex,
  });

  final List<_ChartPoint> points;
  final int maxCount;
  final int todayIndex;

  @override
  void paint(Canvas canvas, Size size) {
    final chartHeight = size.height - 25;
    final gap = size.width / points.length;
    final grid = Paint()
      ..color = _line
      ..strokeWidth = 1;
    for (var index = 0; index < 5; index++) {
      final y = chartHeight * index / 4;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), grid);
    }
    for (var index = 0; index < points.length; index++) {
      final x = gap * index + gap * .22;
      final barWidth = gap * .22;
      final height = chartHeight * points[index].count / maxCount;
      final rect = RRect.fromRectAndRadius(
        Rect.fromLTWH(x, chartHeight - height, barWidth, height),
        const Radius.circular(5),
      );
      final paint = Paint()
        ..color = index == todayIndex
            ? const Color(0xFF2D65C8)
            : const Color(0xFFDCEAF8);
      canvas.drawRRect(rect, paint);
      final textPainter = TextPainter(
        text: TextSpan(
          text: points[index].label,
          style: const TextStyle(color: _muted, fontSize: 9),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      textPainter.paint(
        canvas,
        Offset(gap * index + (gap - textPainter.width) / 2, chartHeight + 8),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _BarChartPainter oldDelegate) =>
      points != oldDelegate.points ||
      maxCount != oldDelegate.maxCount ||
      todayIndex != oldDelegate.todayIndex;
}

class _DepartmentCard extends StatelessWidget {
  const _DepartmentCard({required this.departments, required this.onViewAll});

  final List<Map<String, dynamic>> departments;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => _Panel(
    title: 'Departments',
    subtitle: 'Patient activity by care team',
    action: IconButton(
      tooltip: 'View departments',
      onPressed: onViewAll,
      icon: const Icon(Icons.arrow_forward_rounded, size: 18),
    ),
    child: Column(
      children: departments.take(4).map((department) {
        final index = departments.indexOf(department);
        final colors = [
          const Color(0xFF159C98),
          const Color(0xFF2D65C8),
          const Color(0xFF26714F),
          const Color(0xFF17496C),
        ];
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: colors[index % colors.length],
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '${department['name']}',
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '${department['patients']} patients',
                style: const TextStyle(color: _muted, fontSize: 10),
              ),
            ],
          ),
        );
      }).toList(),
    ),
  );
}

class _UpcomingAppointments extends StatelessWidget {
  const _UpcomingAppointments({
    required this.appointments,
    required this.onViewAll,
    this.patientView = false,
  });

  final List<Map<String, dynamic>> appointments;
  final VoidCallback onViewAll;
  final bool patientView;

  @override
  Widget build(BuildContext context) {
    final items = appointments.take(4).toList();
    return _Panel(
      title: patientView ? 'Your appointments' : 'Upcoming appointments',
      subtitle: patientView
          ? 'Your next steps in care'
          : 'A quick look at the day ahead',
      action: TextButton(
        onPressed: onViewAll,
        child: const Text('View schedule'),
      ),
      child: items.isEmpty
          ? const _EmptyPanel(
              icon: Icons.event_available_outlined,
              title: 'No upcoming appointments',
              subtitle: 'New visits will appear here once they are scheduled.',
            )
          : Column(
              children: [
                for (final item in items)
                  _AppointmentRow(
                    item: item,
                    patientView: patientView,
                    last: item == items.last,
                  ),
              ],
            ),
    );
  }
}

class _AppointmentRow extends StatelessWidget {
  const _AppointmentRow({
    required this.item,
    required this.patientView,
    required this.last,
  });

  final Map<String, dynamic> item;
  final bool patientView;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final status = item['status']?.toString() ?? 'Pending';
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : const Border(bottom: BorderSide(color: _line)),
      ),
      child: Row(
        children: [
          Container(
            width: 43,
            height: 43,
            decoration: BoxDecoration(
              color: const Color(0xFFE5EFFA),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              color: _teal,
              size: 19,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  patientView
                      ? '${item['doctorName'] ?? 'Care team'}'
                      : '${item['patientName'] ?? 'Patient'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${item['department'] ?? item['type'] ?? 'Consultation'}',
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ),
          Expanded(
            flex: 2,
            child: Text(
              '${item['date'] ?? ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(color: _muted, fontSize: 10),
            ),
          ),
          Expanded(
            flex: 1,
            child: Text(
              '${item['time'] ?? ''}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _navy,
                fontSize: 10,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 9),
          StatusPill(status: status),
        ],
      ),
    );
  }
}

class _CareTeamPanel extends StatelessWidget {
  const _CareTeamPanel({required this.patients, required this.onViewAll});

  final List<Map<String, dynamic>> patients;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) => _Panel(
    title: 'Recent patient activity',
    subtitle: 'Patients currently assigned to your care',
    action: TextButton(
      onPressed: onViewAll,
      child: const Text('View patients'),
    ),
    child: Column(
      children: patients.take(4).map((patient) {
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: _PersonAvatar(name: '${patient['name'] ?? 'Patient'}'),
          title: Text(
            '${patient['name'] ?? 'Patient'}',
            style: const TextStyle(
              color: _navy,
              fontSize: 12,
              fontWeight: FontWeight.w700,
            ),
          ),
          subtitle: Text(
            '${patient['age'] ?? '—'} years · ${patient['bloodGroup'] ?? 'Blood group not listed'}',
            style: const TextStyle(color: _muted, fontSize: 10),
          ),
          trailing: StatusPill(status: '${patient['status'] ?? 'Active'}'),
        );
      }).toList(),
    ),
  );
}

class _AssignedDoctorCard extends StatelessWidget {
  const _AssignedDoctorCard({required this.doctor});

  final Map<String, dynamic> doctor;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(17),
    ),
    child: Row(
      children: [
        _DoctorPortrait(
          name: '${doctor['name'] ?? 'Doctor'}',
          photo: 'assets/images/doctor_chen.jpg',
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'YOUR PRIMARY DOCTOR',
                style: TextStyle(
                  color: _muted,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                '${doctor['name'] ?? 'Doctor'}',
                style: const TextStyle(
                  color: _navy,
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${doctor['specialty'] ?? 'Care team'} · ${doctor['department'] ?? ''}',
                style: const TextStyle(color: _muted, fontSize: 11),
              ),
            ],
          ),
        ),
        const Icon(Icons.verified_rounded, color: Color(0xFF159C98)),
      ],
    ),
  );
}

class _DoctorPortrait extends StatelessWidget {
  const _DoctorPortrait({required this.name, required this.photo});

  final String name;
  final String photo;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: Image.asset(
        photo,
        width: 52,
        height: 52,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => Container(
          width: 52,
          height: 52,
          color: const Color(0xFFE5EFFA),
          alignment: Alignment.center,
          child: Text(
            name
                .replaceFirst('Dr. ', '')
                .split(' ')
                .take(2)
                .map((part) => part.isNotEmpty ? part[0] : '')
                .join(),
            style: const TextStyle(
              color: _teal,
              fontWeight: FontWeight.w800,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class _PersonAvatar extends StatelessWidget {
  const _PersonAvatar({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    return CircleAvatar(
      backgroundColor: const Color(0xFFDCEAF8),
      child: Text(
        initials,
        style: const TextStyle(
          color: Color(0xFF2D65C8),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _Panel extends StatelessWidget {
  const _Panel({
    required this.title,
    required this.subtitle,
    required this.child,
    this.action,
  });

  final String title;
  final String subtitle;
  final Widget child;
  final Widget? action;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.fromLTRB(19, 17, 19, 15),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(18),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      color: _navy,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    subtitle,
                    style: const TextStyle(color: _muted, fontSize: 10),
                  ),
                ],
              ),
            ),
            ?action,
          ],
        ),
        const SizedBox(height: 14),
        child,
      ],
    ),
  );
}

class StatusPill extends StatelessWidget {
  const StatusPill({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final normalized = status.toLowerCase();
    final (Color foreground, Color background) = switch (normalized) {
      'confirmed' ||
      'active' ||
      'available' ||
      'open' ||
      'on duty' => (const Color(0xFF218465), const Color(0xFFE9F7F1)),
      'pending' ||
      'follow-up' ||
      'unread' => (const Color(0xFF2D65C8), const Color(0xFFEAF2FA)),
      'cancelled' ||
      'discharged' ||
      'off duty' ||
      'unavailable' => (const Color(0xFFAD5B5B), const Color(0xFFFFEEEE)),
      _ => (const Color(0xFF587185), const Color(0xFFEEF3F7)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: foreground,
          fontSize: 9,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 22),
    child: Center(
      child: Column(
        children: [
          Icon(icon, color: const Color(0xFF95A7B2), size: 32),
          const SizedBox(height: 8),
          Text(
            title,
            style: const TextStyle(color: _navy, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            textAlign: TextAlign.center,
            style: const TextStyle(color: _muted, fontSize: 11),
          ),
        ],
      ),
    ),
  );
}

class _DemoNotice extends StatelessWidget {
  const _DemoNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF3F6),
      border: Border.all(color: const Color(0xFFD4E5EA)),
      borderRadius: BorderRadius.circular(12),
    ),
    child: const Row(
      children: [
        Icon(Icons.info_outline_rounded, size: 17, color: Color(0xFF26714F)),
        SizedBox(width: 9),
        Expanded(
          child: Text(
            'Demonstration content only. Sample data is not connected to a medical record system.',
            style: TextStyle(color: Color(0xFF35566E), fontSize: 10),
          ),
        ),
      ],
    ),
  );
}

const _moduleAccent = Color(0xFF2D65C8);
const _moduleNavy = Color(0xFF122C43);
const _moduleMuted = Color(0xFF657D8E);
const _moduleLine = Color(0xFFDCE7EE);

class ModuleScreen extends StatefulWidget {
  const ModuleScreen({
    super.key,
    required this.store,
    required this.module,
    required this.onNavigate,
    this.initialSearch = '',
  });

  final HospitalStore store;
  final ModuleSpec module;
  final ValueChanged<String> onNavigate;
  final String initialSearch;

  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> {
  String _search = '';
  String _statusFilter = 'All statuses';
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _search = widget.initialSearch;
    _searchController = TextEditingController(text: widget.initialSearch);
  }

  @override
  void didUpdateWidget(covariant ModuleScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSearch != oldWidget.initialSearch) {
      _search = widget.initialSearch;
      _searchController.text = widget.initialSearch;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  SessionUser get _user => widget.store.currentUser!;

  bool get _canAdd {
    if (_user.role == UserRole.administrator) return true;
    if (_user.role == UserRole.doctor) {
      return ['appointments', 'medicalRecords'].contains(widget.module.key);
    }
    return widget.module.key == 'appointments';
  }

  bool _canEdit(Map<String, dynamic> record) {
    if (_user.role == UserRole.administrator) return true;
    if (_user.role == UserRole.doctor) {
      return (widget.module.key == 'appointments' ||
              widget.module.key == 'medicalRecords') &&
          record['doctorId'] == _user.id;
    }
    return false;
  }

  bool _canDelete(Map<String, dynamic> record) =>
      _user.role == UserRole.administrator && _canEdit(record);

  List<Map<String, dynamic>> get _filteredRecords {
    final query = _search.trim().toLowerCase();
    return widget.store.visibleRecords(widget.module.key).where((record) {
      final matchesSearch =
          query.isEmpty ||
          record.entries.any(
            (entry) => entry.value.toString().toLowerCase().contains(query),
          );
      final status = record['status']?.toString();
      final matchesStatus =
          _statusFilter == 'All statuses' || status == _statusFilter;
      return matchesSearch && matchesStatus;
    }).toList();
  }

  Future<void> _addRecord() async {
    await _editRecord(null);
  }

  Future<void> _editRecord(Map<String, dynamic>? existing) async {
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => _RecordEditor(
        store: widget.store,
        module: widget.module,
        existing: existing,
      ),
    );
    if (result == null || !mounted) return;
    try {
      await widget.store.saveRecord(
        widget.module.key,
        result,
        id: existing?['id'] as String?,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${widget.module.singular} ${existing == null ? 'added' : 'updated'} successfully.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _deleteRecord(Map<String, dynamic> record) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${widget.module.singular}?'),
        content: const Text(
          'This action cannot be undone. The record will be permanently removed.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep record'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await widget.store.deleteRecord(
        widget.module.key,
        record['id'].toString(),
      );
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  Future<void> _updateStatus(Map<String, dynamic> record, String status) async {
    try {
      final statusField = widget.module.key == 'notifications'
          ? 'read'
          : 'status';
      await widget.store.saveRecord(widget.module.key, {
        ...record,
        statusField: status,
      }, id: record['id'] as String);
    } catch (error) {
      if (mounted) _showError(error);
    }
  }

  void _showError(Object error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF9F4038),
        content: Text(error.toString().replaceFirst('Bad state: ', '')),
      ),
    );
  }

  void _viewRecord(Map<String, dynamic> record) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          '${record['name'] ?? record['patientName'] ?? record['title'] ?? widget.module.singular}',
        ),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (final field in widget.module.fields)
                  if (record[field.key]?.toString().isNotEmpty == true)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 7),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 140,
                            child: Text(
                              field.label,
                              style: const TextStyle(
                                color: _moduleMuted,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          Expanded(
                            child: Text(
                              '${record[field.key]}',
                              style: const TextStyle(
                                color: _moduleNavy,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (_canEdit(record))
            FilledButton.tonal(
              onPressed: () {
                Navigator.pop(context);
                _editRecord(record);
              },
              child: const Text('Edit record'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final records = _filteredRecords;
    final statuses =
        widget.store
            .visibleRecords(widget.module.key)
            .map((record) => record['status']?.toString())
            .whereType<String>()
            .toSet()
            .toList()
          ..sort();
    final width = MediaQuery.sizeOf(context).width;
    return ListenableBuilder(
      listenable: widget.store,
      builder: (context, _) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(26, 22, 26, 36),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1450),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ModuleHeading(
                  module: widget.module,
                  count: records.length,
                  canAdd: _canAdd,
                  onAdd: _addRecord,
                  onNavigate: widget.onNavigate,
                  role: _user.role,
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: _moduleLine),
                  ),
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stack = constraints.maxWidth < 590;
                      final search = TextField(
                        controller: _searchController,
                        decoration: const InputDecoration(
                          hintText: 'Search this list...',
                          prefixIcon: Icon(Icons.search_rounded, size: 19),
                          contentPadding: EdgeInsets.zero,
                        ),
                        onChanged: (value) => setState(() => _search = value),
                      );
                      final filter = DropdownButtonFormField<String>(
                        initialValue: _statusFilter,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                        ),
                        items:
                            [
                                  'All statuses',
                                  ...statuses.where(
                                    (status) =>
                                        status.toLowerCase() != 'all statuses',
                                  ),
                                ]
                                .map(
                                  (status) => DropdownMenuItem(
                                    value: status,
                                    child: Text(status),
                                  ),
                                )
                                .toList(),
                        onChanged: (value) => setState(
                          () => _statusFilter = value ?? 'All statuses',
                        ),
                      );
                      final resultCount = Text(
                        '${records.length} ${records.length == 1 ? 'result' : 'results'}',
                        style: const TextStyle(
                          color: _moduleMuted,
                          fontSize: 11,
                        ),
                      );
                      if (stack) {
                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            search,
                            const SizedBox(height: 10),
                            filter,
                            const SizedBox(height: 9),
                            Align(
                              alignment: Alignment.centerRight,
                              child: resultCount,
                            ),
                          ],
                        );
                      }
                      return Row(
                        children: [
                          Expanded(child: search),
                          const SizedBox(width: 12),
                          SizedBox(width: 190, child: filter),
                          const Spacer(),
                          if (width > 650)
                            Padding(
                              padding: const EdgeInsets.only(left: 14),
                              child: resultCount,
                            ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 14),
                if (records.isEmpty)
                  _EmptyResults(
                    module: widget.module,
                    canAdd: _canAdd,
                    onAdd: _addRecord,
                    isFiltered:
                        _search.isNotEmpty || _statusFilter != 'All statuses',
                  )
                else if (widget.module.key == 'doctors')
                  _DoctorCards(
                    doctors: records,
                    canBook: _user.role == UserRole.patient,
                    onBook: () => widget.onNavigate('appointments'),
                  )
                else if (width < 700)
                  Column(
                    children: records
                        .map(
                          (record) => _RecordCard(
                            module: widget.module,
                            record: record,
                            canEdit: _canEdit(record),
                            canDelete: _canDelete(record),
                            role: _user.role,
                            onTap: () => _viewRecord(record),
                            onEdit: () => _editRecord(record),
                            onDelete: () => _deleteRecord(record),
                            onStatus: (status) => _updateStatus(record, status),
                          ),
                        )
                        .toList(),
                  )
                else
                  _RecordTable(
                    module: widget.module,
                    records: records,
                    role: _user.role,
                    canEdit: _canEdit,
                    canDelete: _canDelete,
                    onTap: _viewRecord,
                    onEdit: _editRecord,
                    onDelete: _deleteRecord,
                    onStatus: _updateStatus,
                  ),
                const SizedBox(height: 20),
                const _LocalDataNotice(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ModuleHeading extends StatelessWidget {
  const _ModuleHeading({
    required this.module,
    required this.count,
    required this.canAdd,
    required this.onAdd,
    required this.onNavigate,
    required this.role,
  });

  final ModuleSpec module;
  final int count;
  final bool canAdd;
  final VoidCallback onAdd;
  final ValueChanged<String> onNavigate;
  final UserRole role;

  @override
  Widget build(BuildContext context) {
    final patientAppointment =
        module.key == 'appointments' && role == UserRole.patient;
    final label = patientAppointment
        ? 'Book appointment'
        : 'Add ${module.singular}';
    final title = Row(
      children: [
        Flexible(
          child: Text(
            module.label,
            style: const TextStyle(
              color: _moduleNavy,
              fontSize: 21,
              fontWeight: FontWeight.w800,
              letterSpacing: -.4,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          decoration: BoxDecoration(
            color: const Color(0xFFF0F4F7),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: const TextStyle(
              color: _moduleMuted,
              fontSize: 10,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
    final description = Text(
      module.description,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: const TextStyle(color: _moduleMuted, fontSize: 11),
    );
    final addButton = FilledButton.icon(
      onPressed: onAdd,
      icon: const Icon(Icons.add_rounded, size: 18),
      label: Text(label),
      style: FilledButton.styleFrom(
        backgroundColor: _moduleAccent,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
    return LayoutBuilder(
      builder: (context, constraints) {
        final compact = constraints.maxWidth < 560;
        if (compact) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  _ModuleIcon(module: module),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [title, const SizedBox(height: 4), description],
                    ),
                  ),
                ],
              ),
              if (canAdd) ...[
                const SizedBox(height: 10),
                Align(alignment: Alignment.centerRight, child: addButton),
              ],
            ],
          );
        }
        return Row(
          children: [
            _ModuleIcon(module: module),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [title, const SizedBox(height: 4), description],
              ),
            ),
            if (canAdd) ...[const SizedBox(width: 12), addButton],
          ],
        );
      },
    );
  }
}

class _ModuleIcon extends StatelessWidget {
  const _ModuleIcon({required this.module});

  final ModuleSpec module;

  @override
  Widget build(BuildContext context) => Container(
    width: 48,
    height: 48,
    decoration: BoxDecoration(
      color: const Color(0xFFE5EFFA),
      borderRadius: BorderRadius.circular(15),
    ),
    child: Icon(module.icon, color: _moduleAccent, size: 23),
  );
}

class _RecordTable extends StatelessWidget {
  const _RecordTable({
    required this.module,
    required this.records,
    required this.role,
    required this.canEdit,
    required this.canDelete,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onStatus,
  });

  final ModuleSpec module;
  final List<Map<String, dynamic>> records;
  final UserRole role;
  final bool Function(Map<String, dynamic>) canEdit;
  final bool Function(Map<String, dynamic>) canDelete;
  final ValueChanged<Map<String, dynamic>> onTap;
  final ValueChanged<Map<String, dynamic>> onEdit;
  final ValueChanged<Map<String, dynamic>> onDelete;
  final void Function(Map<String, dynamic>, String) onStatus;

  List<String> get _columns => switch (module.key) {
    'doctors' => ['name', 'specialty', 'department', 'email', 'status'],
    'patients' => ['name', 'age', 'phone', 'bloodGroup', 'status'],
    'appointments' => [
      'patientName',
      'doctorName',
      'department',
      'date',
      'time',
      'status',
    ],
    'departments' => ['name', 'leadDoctor', 'location', 'patients', 'status'],
    'services' => ['name', 'department', 'duration', 'fee', 'status'],
    'staff' => ['name', 'role', 'department', 'shift', 'status'],
    'medicalRecords' => [
      'patientName',
      'doctorName',
      'date',
      'diagnosis',
      'status',
    ],
    _ => ['title', 'message', 'audience', 'date', 'read'],
  };

  @override
  Widget build(BuildContext context) {
    final columns = _columns;
    final specs = {for (final field in module.fields) field.key: field};
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _moduleLine),
        borderRadius: BorderRadius.circular(17),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: DataTable(
            headingRowHeight: 48,
            dataRowMinHeight: 62,
            dataRowMaxHeight: 72,
            horizontalMargin: 18,
            columnSpacing: 28,
            headingRowColor: WidgetStateProperty.all(const Color(0xFFF8FAFC)),
            columns: [
              for (final key in columns)
                DataColumn(
                  label: Text(
                    (specs[key]?.label ?? key)
                        .replaceAll('ID', '')
                        .toUpperCase(),
                    style: const TextStyle(
                      color: _moduleMuted,
                      fontSize: 9,
                      fontWeight: FontWeight.w800,
                      letterSpacing: .6,
                    ),
                  ),
                ),
              const DataColumn(
                label: Text(
                  'ACTIONS',
                  style: TextStyle(
                    color: _moduleMuted,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .6,
                  ),
                ),
              ),
            ],
            rows: records.map((record) {
              return DataRow(
                cells: [
                  for (final key in columns)
                    DataCell(
                      key == 'status' || key == 'read'
                          ? StatusPill(status: '${record[key] ?? '—'}')
                          : SizedBox(
                              width: key == 'diagnosis' || key == 'message'
                                  ? 155
                                  : null,
                              child: Text(
                                '${record[key] ?? '—'}',
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: _moduleNavy,
                                  fontSize: 11,
                                  fontWeight:
                                      key == 'name' ||
                                          key == 'patientName' ||
                                          key == 'title'
                                      ? FontWeight.w700
                                      : FontWeight.w500,
                                ),
                              ),
                            ),
                      onTap: () => onTap(record),
                    ),
                  DataCell(
                    PopupMenuButton<String>(
                      tooltip: 'Record actions',
                      icon: const Icon(
                        Icons.more_horiz_rounded,
                        color: _moduleMuted,
                      ),
                      onSelected: (action) {
                        switch (action) {
                          case 'view':
                            onTap(record);
                          case 'edit':
                            onEdit(record);
                          case 'confirm':
                            onStatus(record, 'Confirmed');
                          case 'complete':
                            onStatus(record, 'Completed');
                          case 'cancel':
                            onStatus(record, 'Cancelled');
                          case 'read':
                            onStatus(record, 'Read');
                          case 'unread':
                            onStatus(record, 'Unread');
                          case 'delete':
                            onDelete(record);
                        }
                      },
                      itemBuilder: (context) => _recordActions(
                        record: record,
                        module: module,
                        role: role,
                        canEdit: canEdit(record),
                        canDelete: canDelete(record),
                      ),
                    ),
                  ),
                ],
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

List<PopupMenuEntry<String>> _recordActions({
  required Map<String, dynamic> record,
  required ModuleSpec module,
  required UserRole role,
  required bool canEdit,
  required bool canDelete,
}) {
  final actions = <PopupMenuEntry<String>>[
    const PopupMenuItem(
      value: 'view',
      child: ListTile(
        dense: true,
        leading: Icon(Icons.visibility_outlined),
        title: Text('View details'),
      ),
    ),
  ];
  if (canEdit) {
    actions.add(
      const PopupMenuItem(
        value: 'edit',
        child: ListTile(
          dense: true,
          leading: Icon(Icons.edit_outlined),
          title: Text('Edit'),
        ),
      ),
    );
  }
  if (module.key == 'appointments' && role != UserRole.patient) {
    if (record['status'] != 'Confirmed') {
      actions.add(
        const PopupMenuItem(
          value: 'confirm',
          child: ListTile(
            dense: true,
            leading: Icon(Icons.check_circle_outline),
            title: Text('Confirm'),
          ),
        ),
      );
    }
    if (record['status'] != 'Completed') {
      actions.add(
        const PopupMenuItem(
          value: 'complete',
          child: ListTile(
            dense: true,
            leading: Icon(Icons.task_alt_rounded),
            title: Text('Mark completed'),
          ),
        ),
      );
    }
  }
  if (module.key == 'appointments' &&
      role == UserRole.patient &&
      record['status'] != 'Cancelled' &&
      record['status'] != 'Completed') {
    actions.add(
      const PopupMenuItem(
        value: 'cancel',
        child: ListTile(
          dense: true,
          leading: Icon(Icons.event_busy_outlined),
          title: Text('Cancel appointment'),
        ),
      ),
    );
  }
  if (module.key == 'notifications') {
    actions.add(
      PopupMenuItem(
        value: record['read'] == 'Read' ? 'unread' : 'read',
        child: ListTile(
          dense: true,
          leading: const Icon(Icons.mark_email_read_outlined),
          title: Text(record['read'] == 'Read' ? 'Mark unread' : 'Mark read'),
        ),
      ),
    );
  }
  if (canDelete) {
    actions.add(const PopupMenuDivider());
    actions.add(
      const PopupMenuItem(
        value: 'delete',
        child: ListTile(
          dense: true,
          leading: Icon(Icons.delete_outline, color: Colors.redAccent),
          title: Text('Delete', style: TextStyle(color: Colors.redAccent)),
        ),
      ),
    );
  }
  return actions;
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({
    required this.module,
    required this.record,
    required this.canEdit,
    required this.canDelete,
    required this.role,
    required this.onTap,
    required this.onEdit,
    required this.onDelete,
    required this.onStatus,
  });

  final ModuleSpec module;
  final Map<String, dynamic> record;
  final bool canEdit;
  final bool canDelete;
  final UserRole role;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final ValueChanged<String> onStatus;

  @override
  Widget build(BuildContext context) {
    final title =
        record['name'] ??
        record['patientName'] ??
        record['title'] ??
        record['serviceName'] ??
        module.singular;
    final subtitle =
        record['specialty'] ?? record['role'] ?? record['department'] ?? '';
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _moduleLine),
        borderRadius: BorderRadius.circular(16),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            children: [
              Row(
                children: [
                  _InitialAvatar(name: '$title', icon: module.icon),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$title',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _moduleNavy,
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '$subtitle',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: _moduleMuted,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (record['status'] != null)
                    StatusPill(status: '${record['status']}'),
                  PopupMenuButton<String>(
                    icon: const Icon(
                      Icons.more_vert_rounded,
                      size: 19,
                      color: _moduleMuted,
                    ),
                    onSelected: (action) {
                      switch (action) {
                        case 'view':
                          onTap();
                        case 'edit':
                          onEdit();
                        case 'delete':
                          onDelete();
                        case 'confirm':
                          onStatus('Confirmed');
                        case 'complete':
                          onStatus('Completed');
                        case 'cancel':
                          onStatus('Cancelled');
                        case 'read':
                          onStatus('Read');
                        case 'unread':
                          onStatus('Unread');
                      }
                    },
                    itemBuilder: (context) => _recordActions(
                      record: record,
                      module: module,
                      role: role,
                      canEdit: canEdit,
                      canDelete: canDelete,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              const Divider(height: 1, color: _moduleLine),
              const SizedBox(height: 11),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      _secondaryInfo(record, module),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(color: _moduleMuted, fontSize: 10),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 17,
                    color: _moduleMuted,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

String _secondaryInfo(Map<String, dynamic> record, ModuleSpec module) {
  final preferred = switch (module.key) {
    'appointments' => [
      record['doctorName'],
      record['date'],
      record['time'],
      record['type'],
    ],
    'medicalRecords' => [
      record['doctorName'],
      record['date'],
      record['diagnosis'],
    ],
    'patients' => [record['age'], record['gender'], record['phone']],
    'notifications' => [record['message'], record['audience'], record['date']],
    _ => [
      record['email'],
      record['phone'],
      record['shift'],
      record['location'],
      record['duration'],
      record['fee'],
    ],
  };
  return preferred
      .where((value) => value != null && value.toString().isNotEmpty)
      .join('  ·  ');
}

class _DoctorCards extends StatelessWidget {
  const _DoctorCards({
    required this.doctors,
    required this.canBook,
    required this.onBook,
  });

  final List<Map<String, dynamic>> doctors;
  final bool canBook;
  final VoidCallback onBook;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, constraints) {
      final columns = constraints.maxWidth > 1000
          ? 3
          : constraints.maxWidth > 650
          ? 2
          : 1;
      final width = (constraints.maxWidth - 16 * (columns - 1)) / columns;
      return Wrap(
        spacing: 16,
        runSpacing: 16,
        children: doctors.map((doctor) {
          final name = '${doctor['name'] ?? 'Doctor'}';
          final specialty = '${doctor['specialty'] ?? 'General practice'}';
          final photo = switch (doctor['id']) {
            'doc-2' => 'assets/images/doctor_chen.jpg',
            'doc-3' => 'assets/images/doctor_patel.jpg',
            'doc-4' => 'assets/images/doctor_rodriguez.jpg',
            _ => 'assets/images/doctor_wilson.jpg',
          };
          return SizedBox(
            width: width,
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border.all(color: _moduleLine),
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: Image.asset(
                          photo,
                          width: 62,
                          height: 62,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _InitialAvatar(
                            name: name,
                            icon: Icons.person_outline,
                          ),
                        ),
                      ),
                      const Spacer(),
                      StatusPill(status: '${doctor['status'] ?? 'Available'}'),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Text(
                    name,
                    style: const TextStyle(
                      color: _moduleNavy,
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    specialty,
                    style: const TextStyle(
                      color: _moduleAccent,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _DoctorDetail(
                    icon: Icons.domain_outlined,
                    text: '${doctor['department'] ?? 'General clinic'}',
                  ),
                  const SizedBox(height: 7),
                  _DoctorDetail(
                    icon: Icons.work_outline_rounded,
                    text: '${doctor['experience'] ?? 'Experienced clinician'}',
                  ),
                  const SizedBox(height: 7),
                  _DoctorDetail(
                    icon: Icons.mail_outline_rounded,
                    text: '${doctor['email'] ?? ''}',
                  ),
                  if (canBook) ...[
                    const SizedBox(height: 15),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: onBook,
                        icon: const Icon(
                          Icons.calendar_month_outlined,
                          size: 16,
                        ),
                        label: const Text('Book appointment'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: _moduleAccent,
                          side: const BorderSide(color: Color(0xFFC7D9EA)),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }).toList(),
      );
    },
  );
}

class _DoctorDetail extends StatelessWidget {
  const _DoctorDetail({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, size: 14, color: const Color(0xFF94A2AD)),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          text,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(color: _moduleMuted, fontSize: 10),
        ),
      ),
    ],
  );
}

class _InitialAvatar extends StatelessWidget {
  const _InitialAvatar({required this.name, required this.icon});

  final String name;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final initials = name
        .replaceFirst('Dr. ', '')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0])
        .join()
        .toUpperCase();
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: const Color(0xFFE5EFFA),
        borderRadius: BorderRadius.circular(13),
      ),
      alignment: Alignment.center,
      child: Text(
        initials.isEmpty ? '' : initials,
        style: const TextStyle(
          color: _moduleAccent,
          fontWeight: FontWeight.w800,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _EmptyResults extends StatelessWidget {
  const _EmptyResults({
    required this.module,
    required this.canAdd,
    required this.onAdd,
    required this.isFiltered,
  });

  final ModuleSpec module;
  final bool canAdd;
  final VoidCallback onAdd;
  final bool isFiltered;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    padding: const EdgeInsets.symmetric(vertical: 46, horizontal: 20),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _moduleLine),
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      children: [
        Container(
          width: 56,
          height: 56,
          decoration: const BoxDecoration(
            color: Color(0xFFE5EFFA),
            shape: BoxShape.circle,
          ),
          child: Icon(module.icon, color: _moduleAccent, size: 25),
        ),
        const SizedBox(height: 13),
        Text(
          isFiltered ? 'No matching records' : 'Nothing here yet',
          style: const TextStyle(
            color: _moduleNavy,
            fontSize: 15,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          isFiltered
              ? 'Try adjusting your search or filters.'
              : 'New ${module.label.toLowerCase()} will appear here.',
          style: const TextStyle(color: _moduleMuted, fontSize: 11),
        ),
        if (canAdd && !isFiltered) ...[
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: onAdd,
            icon: const Icon(Icons.add_rounded, size: 17),
            label: Text('Add ${module.singular}'),
          ),
        ],
      ],
    ),
  );
}

class _LocalDataNotice extends StatelessWidget {
  const _LocalDataNotice();

  @override
  Widget build(BuildContext context) => Row(
    children: [
      const Icon(
        Icons.lock_outline_rounded,
        size: 14,
        color: Color(0xFF8A9AA5),
      ),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          'Sensitive health information should only be entered in an approved, configured environment.',
          style: TextStyle(
            color: Colors.blueGrey.shade500,
            fontSize: 10,
            height: 1.4,
          ),
        ),
      ),
    ],
  );
}

class _RecordEditor extends StatefulWidget {
  const _RecordEditor({
    required this.store,
    required this.module,
    required this.existing,
  });

  final HospitalStore store;
  final ModuleSpec module;
  final Map<String, dynamic>? existing;

  @override
  State<_RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends State<_RecordEditor> {
  final _formKey = GlobalKey<FormState>();
  final Map<String, TextEditingController> _controllers = {};
  final Map<String, String> _selections = {};
  String? _error;

  SessionUser get _user => widget.store.currentUser!;
  bool get _isPatient => _user.role == UserRole.patient;
  bool get _isDoctor => _user.role == UserRole.doctor;

  @override
  void initState() {
    super.initState();
    for (final field in _visibleFields) {
      final initial = _initialValue(field);
      if (field.options.isNotEmpty) {
        _selections[field.key] = initial;
      } else {
        _controllers[field.key] = TextEditingController(text: initial);
      }
    }
  }

  List<FieldSpec> get _visibleFields {
    if (widget.module.key == 'appointments') {
      if (_isPatient) {
        return widget.module.fields.where((field) {
          return [
            'doctorName',
            'department',
            'date',
            'time',
            'type',
          ].contains(field.key);
        }).toList();
      }
      if (_isDoctor) {
        return widget.module.fields.where((field) {
          if (widget.existing != null && field.key == 'patientName') {
            return false;
          }
          return [
            'patientName',
            'department',
            'date',
            'time',
            'type',
            'status',
          ].contains(field.key);
        }).toList();
      }
      return widget.module.fields
          .where((field) => !['patientId', 'doctorId'].contains(field.key))
          .toList();
    }
    if (widget.module.key == 'medicalRecords') {
      if (_isDoctor) {
        return widget.module.fields.where((field) {
          if (['patientId', 'doctorId', 'doctorName'].contains(field.key)) {
            return false;
          }
          return widget.existing == null || field.key != 'patientName';
        }).toList();
      }
      if (_user.role == UserRole.patient) return [];
    }
    if (widget.module.key == 'patients' &&
        _user.role == UserRole.administrator) {
      return widget.module.fields;
    }
    return widget.module.fields;
  }

  String _initialValue(FieldSpec field) {
    final existing = widget.existing;
    if (existing != null && existing[field.key] != null) {
      return '${existing[field.key]}';
    }
    if (field.options.isNotEmpty) return field.options.first;
    if (widget.module.key == 'appointments' && field.key == 'patientName') {
      if (_isPatient) return _user.name;
      return '';
    }
    if (widget.module.key == 'appointments' && field.key == 'doctorName') {
      if (_isDoctor) return _user.name;
      final doctors = widget.store.visibleRecords('doctors');
      return doctors.isEmpty ? '' : '${doctors.first['name']}';
    }
    if (widget.module.key == 'medicalRecords' &&
        field.key == 'doctorName' &&
        _isDoctor) {
      return _user.name;
    }
    if (widget.module.key == 'medicalRecords' && field.key == 'date' ||
        widget.module.key == 'notifications' && field.key == 'date') {
      return 'Dec 16, 2026';
    }
    return '';
  }

  String? _selectionError(FieldSpec field) {
    if (!field.required) return null;
    if ((_selections[field.key] ?? '').trim().isEmpty) {
      return 'Choose ${field.label.toLowerCase()}';
    }
    return null;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selections.values.any((value) => value.trim().isEmpty)) return;
    final result = <String, dynamic>{
      for (final entry in _controllers.entries)
        entry.key: entry.value.text.trim(),
      ..._selections,
    };

    final moduleKey = widget.module.key;
    if (moduleKey == 'appointments') {
      if (_isPatient) {
        result
          ..['patientName'] = _user.name
          ..['patientId'] = _user.id
          ..['doctorName'] = _selectedDoctorName
          ..['doctorId'] = _selectedDoctorId
          ..['status'] = 'Pending'
          ..['type'] = _selections['type'] ?? 'In person';
      } else if (_isDoctor) {
        final patient = _selectedPatient;
        result
          ..['patientName'] =
              widget.existing?['patientName'] ?? patient?['name'] ?? ''
          ..['patientId'] =
              widget.existing?['patientId'] ??
              patient?['accountId'] ??
              patient?['id'] ??
              ''
          ..['doctorName'] = widget.existing?['doctorName'] ?? _user.name
          ..['doctorId'] = _user.id;
      } else {
        final patient = _matchingPerson(
          'patients',
          'name',
          result['patientName']?.toString(),
        );
        final doctor = _matchingPerson(
          'doctors',
          'name',
          result['doctorName']?.toString(),
        );
        result
          ..['patientId'] = patient?['accountId'] ?? patient?['id'] ?? ''
          ..['doctorId'] = doctor?['accountId'] ?? doctor?['id'] ?? '';
      }
    }
    if (moduleKey == 'medicalRecords') {
      if (_isDoctor) {
        final patient = _selectedPatient;
        result
          ..['patientName'] =
              widget.existing?['patientName'] ?? patient?['name'] ?? ''
          ..['doctorName'] = widget.existing?['doctorName'] ?? _user.name
          ..['doctorId'] = _user.id
          ..['patientId'] =
              widget.existing?['patientId'] ??
              patient?['accountId'] ??
              patient?['id'] ??
              '';
      } else if (_user.role == UserRole.administrator) {
        final patient = _matchingPerson(
          'patients',
          'name',
          result['patientName']?.toString(),
        );
        final doctor = _matchingPerson(
          'doctors',
          'name',
          result['doctorName']?.toString(),
        );
        result
          ..['patientId'] = patient?['accountId'] ?? patient?['id'] ?? ''
          ..['doctorId'] = doctor?['accountId'] ?? doctor?['id'] ?? '';
      }
    }
    if (moduleKey == 'patients') {
      final doctor = _matchingPerson(
        'doctors',
        'name',
        result['assignedDoctorId']?.toString(),
      );
      if (doctor != null) {
        result['assignedDoctorId'] = doctor['accountId'] ?? doctor['id'] ?? '';
      }
    }
    try {
      Navigator.pop(context, result);
    } catch (error) {
      setState(() => _error = error.toString());
    }
  }

  Map<String, dynamic>? get _selectedPatient {
    final name = _controllers['patientName']?.text;
    return _matchingPerson('patients', 'name', name);
  }

  Map<String, dynamic>? _matchingPerson(
    String collection,
    String key,
    String? value,
  ) {
    if (value == null || value.isEmpty) return null;
    for (final person in widget.store.visibleRecords(collection)) {
      if (person[key] == value) return person;
    }
    return null;
  }

  String get _selectedDoctorName {
    final doctors = _linkedDoctors;
    final chosen =
        doctors
            .where(
              (doctor) => doctor['name'] == _controllers['doctorName']?.text,
            )
            .firstOrNull ??
        doctors.firstOrNull;
    return chosen?['name']?.toString() ?? 'Care team';
  }

  String get _selectedDoctorId {
    final doctors = _linkedDoctors;
    final chosen =
        doctors
            .where(
              (doctor) => doctor['name'] == _controllers['doctorName']?.text,
            )
            .firstOrNull ??
        doctors.firstOrNull;
    return (chosen?['accountId'] ?? chosen?['id'])?.toString() ?? '';
  }

  List<Map<String, dynamic>> get _linkedDoctors {
    final doctors = widget.store.visibleRecords('doctors');
    if (!widget.store.firebaseEnabled) return doctors;
    return doctors
        .where(
          (doctor) => (doctor['accountId']?.toString().trim() ?? '').isNotEmpty,
        )
        .toList();
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.existing != null;
    return Dialog(
      insetPadding: const EdgeInsets.all(18),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 560, maxHeight: 750),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(25, 23, 25, 17),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  Container(
                    width: 39,
                    height: 39,
                    decoration: BoxDecoration(
                      color: const Color(0xFFE5EFFA),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      widget.module.icon,
                      color: _moduleAccent,
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${isEditing ? 'Edit' : 'Add'} ${widget.module.singular}',
                          style: const TextStyle(
                            color: _moduleNavy,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 3),
                        const Text(
                          'Fields marked with * are required.',
                          style: TextStyle(color: _moduleMuted, fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Flexible(
                child: Form(
                  key: _formKey,
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      for (final field in _visibleFields) ...[
                        _fieldWidget(field),
                        const SizedBox(height: 13),
                      ],
                      if (_error != null)
                        Text(
                          _error!,
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              Wrap(
                alignment: WrapAlignment.end,
                spacing: 9,
                runSpacing: 4,
                children: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: Icon(
                      isEditing ? Icons.check_rounded : Icons.add,
                      size: 17,
                    ),
                    label: Text(isEditing ? 'Save changes' : 'Save record'),
                    style: FilledButton.styleFrom(
                      backgroundColor: _moduleAccent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(11),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 17,
                        vertical: 12,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _fieldWidget(FieldSpec field) {
    if (field.key == 'patientName' &&
        (widget.module.key == 'appointments' ||
            widget.module.key == 'medicalRecords')) {
      return _personDropdown(
        field: field,
        options: widget.store.visibleRecords('patients'),
        keyName: 'name',
      );
    }
    if (field.key == 'doctorName' &&
        widget.module.key == 'appointments' &&
        !_isDoctor) {
      return _personDropdown(
        field: field,
        options: _linkedDoctors,
        keyName: 'name',
      );
    }
    if (field.key == 'department' &&
        (widget.module.key == 'appointments' ||
            widget.module.key == 'services')) {
      final departments = widget.store
          .visibleRecords('departments')
          .map((row) => row['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
      if (departments.isNotEmpty) {
        return _dropdown(
          field,
          [
            ...departments,
            if (!departments.contains(_initialValue(field)))
              _initialValue(field),
          ].where((value) => value.isNotEmpty).toSet().toList(),
        );
      }
    }
    if (field.key == 'assignedDoctorId') {
      final doctors = _linkedDoctors;
      if (doctors.isNotEmpty) {
        final current = widget.existing?['assignedDoctorId']?.toString();
        final names = doctors.map((row) => '${row['name']}').toList();
        final selection = doctors
            .where(
              (row) =>
                  row['id'] == current ||
                  row['accountId'] == current ||
                  row['name'] == current,
            )
            .firstOrNull?['name']
            ?.toString();
        return _dropdown(
          field,
          names,
          initialValue: selection ?? _selections[field.key],
        );
      }
    }
    if (field.options.isNotEmpty) return _dropdown(field, field.options);
    final controller = _controllers[field.key]!;
    return TextFormField(
      controller: controller,
      keyboardType: field.key == 'age' || field.key == 'experience'
          ? TextInputType.number
          : field.key == 'email'
          ? TextInputType.emailAddress
          : TextInputType.text,
      maxLines: field.multiline ? 3 : 1,
      decoration: InputDecoration(
        labelText: '${field.label}${field.required ? ' *' : ''}',
        alignLabelWithHint: field.multiline,
      ),
      validator: (value) {
        if (field.required && (value == null || value.trim().isEmpty)) {
          return '${field.label} is required';
        }
        if (field.key == 'email' &&
            value != null &&
            value.isNotEmpty &&
            !RegExp(r'^[^@]+@[^@]+\.[^@]+$').hasMatch(value.trim())) {
          return 'Enter a valid email address';
        }
        return null;
      },
    );
  }

  Widget _personDropdown({
    required FieldSpec field,
    required List<Map<String, dynamic>> options,
    required String keyName,
  }) {
    final names = options
        .map((record) => record[keyName]?.toString() ?? '')
        .where((name) => name.isNotEmpty)
        .toSet()
        .toList();
    if (names.isEmpty) {
      return TextFormField(
        controller: _controllers[field.key],
        decoration: InputDecoration(
          labelText: '${field.label} *',
          helperText: 'No linked records available yet.',
        ),
        validator: (value) =>
            value == null || value.trim().isEmpty ? 'Required' : null,
      );
    }
    if (_isDoctor && field.key == 'patientName') {
      final selected = _selections[field.key];
      if (selected == null || !names.contains(selected)) {
        _selections[field.key] = names.first;
      }
      return DropdownButtonFormField<String>(
        isExpanded: true,
        initialValue: _selections[field.key],
        decoration: InputDecoration(labelText: '${field.label} *'),
        items: names
            .map((name) => DropdownMenuItem(value: name, child: Text(name)))
            .toList(),
        onChanged: (value) {
          if (value != null) setState(() => _selections[field.key] = value);
        },
        validator: (_) =>
            _selections[field.key] == null ? 'Choose a patient' : null,
      );
    }
    if (_isPatient && field.key == 'patientName') {
      return TextFormField(
        initialValue: _user.name,
        readOnly: true,
        decoration: InputDecoration(
          labelText: field.label,
          prefixIcon: const Icon(Icons.person_outline_rounded),
        ),
      );
    }
    final controller = _controllers[field.key]!;
    if (controller.text.isEmpty && names.isNotEmpty) {
      controller.text = names.first;
    }
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: names.contains(controller.text) ? controller.text : null,
      decoration: InputDecoration(labelText: '${field.label} *'),
      items: names
          .map((name) => DropdownMenuItem(value: name, child: Text(name)))
          .toList(),
      onChanged: (value) {
        if (value != null) controller.text = value;
      },
      validator: (value) => value == null ? 'Choose ${field.label}' : null,
    );
  }

  Widget _dropdown(
    FieldSpec field,
    List<String> options, {
    String? initialValue,
  }) {
    var selected = initialValue ?? _selections[field.key] ?? '';
    if (!options.contains(selected)) {
      selected = options.isEmpty ? '' : options.first;
      _selections[field.key] = selected;
    }
    return DropdownButtonFormField<String>(
      isExpanded: true,
      initialValue: selected.isEmpty ? null : selected,
      decoration: InputDecoration(
        labelText: '${field.label}${field.required ? ' *' : ''}',
      ),
      items: options
          .map((option) => DropdownMenuItem(value: option, child: Text(option)))
          .toList(),
      onChanged: (value) {
        if (value != null) setState(() => _selections[field.key] = value);
      },
      validator: (_) => _selectionError(field),
    );
  }
}
