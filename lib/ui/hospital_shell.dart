import 'package:flutter/material.dart';

import '../data/hospital_store.dart';
import 'hospital_modules.dart';

const _navInk = Color(0xFF122C43);
const _navMuted = Color(0xFFA8BBC8);
const _brand = Color(0xFF2D65C8);

class HospitalShell extends StatefulWidget {
  const HospitalShell({super.key, required this.store});

  final HospitalStore store;

  @override
  State<HospitalShell> createState() => _HospitalShellState();
}

class _HospitalShellState extends State<HospitalShell> {
  String _selected = 'Dashboard';
  String _globalSearchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  SessionUser get _user => widget.store.currentUser!;

  List<ModuleSpec> get _availableModules {
    switch (_user.role) {
      case UserRole.administrator:
        return modules;
      case UserRole.doctor:
        return modules
            .where(
              (module) => [
                'patients',
                'appointments',
                'medicalRecords',
                'notifications',
              ].contains(module.key),
            )
            .toList();
      case UserRole.patient:
        return modules
            .where(
              (module) => [
                'doctors',
                'appointments',
                'medicalRecords',
                'notifications',
              ].contains(module.key),
            )
            .toList();
    }
  }

  String get _title {
    if (_selected == 'Dashboard' ||
        _selected == 'Profile' ||
        _selected == 'Settings') {
      return _selected;
    }
    return _availableModules
            .where((module) => module.key == _selected)
            .firstOrNull
            ?.label ??
        'Dashboard';
  }

  void _navigate(String destination) {
    setState(() {
      _selected = destination;
      _globalSearchQuery = '';
      _searchController.clear();
    });
    if (Navigator.of(context).canPop()) Navigator.of(context).pop();
  }

  void _searchRecords(String query) {
    final trimmed = query.trim().toLowerCase();
    if (trimmed.isEmpty) return;
    final matchingModule = _availableModules.where((module) {
      return widget.store
          .visibleRecords(module.key)
          .any(
            (record) => record.values.any(
              (value) => value.toString().toLowerCase().contains(trimmed),
            ),
          );
    }).firstOrNull;
    setState(() {
      _selected =
          matchingModule?.key ??
          (_user.role == UserRole.administrator ? 'patients' : 'appointments');
      _globalSearchQuery = query.trim();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Widget _page() {
    if (_selected == 'Dashboard') {
      return DashboardScreen(
        store: widget.store,
        onNavigate: (key) => setState(() => _selected = key),
      );
    }
    if (_selected == 'Profile') {
      return ProfileScreen(store: widget.store);
    }
    if (_selected == 'Settings') {
      return SettingsScreen(store: widget.store);
    }
    final module = _availableModules
        .where((item) => item.key == _selected)
        .firstOrNull;
    if (module != null) {
      return ModuleScreen(
        store: widget.store,
        module: module,
        initialSearch: _globalSearchQuery,
        onNavigate: (key) => setState(() => _selected = key),
      );
    }
    return DashboardScreen(
      store: widget.store,
      onNavigate: (key) => setState(() => _selected = key),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1000;
    final user = _user;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7FA),
      drawer: wide ? null : Drawer(width: 270, child: _navigationContent(user)),
      appBar: AppBar(
        toolbarHeight: 76,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        automaticallyImplyLeading: !wide,
        leading: wide
            ? null
            : Builder(
                builder: (context) => IconButton(
                  tooltip: 'Open navigation',
                  icon: const Icon(Icons.menu_rounded),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                ),
              ),
        titleSpacing: wide ? 30 : 4,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _title,
              style: const TextStyle(
                color: _navInk,
                fontWeight: FontWeight.w800,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'Home  /  $_title',
              style: const TextStyle(color: Color(0xFF657D8E), fontSize: 11),
            ),
          ],
        ),
        actions: [
          if (wide)
            Container(
              width: 265,
              height: 41,
              margin: const EdgeInsets.only(right: 15),
              child: TextField(
                controller: _searchController,
                decoration: const InputDecoration(
                  hintText: 'Search records, patients...',
                  prefixIcon: Icon(Icons.search_rounded, size: 19),
                  contentPadding: EdgeInsets.zero,
                ),
                onSubmitted: _searchRecords,
              ),
            ),
          IconButton(
            tooltip: 'Notifications',
            onPressed: () => setState(() => _selected = 'notifications'),
            icon: Badge(
              smallSize: 8,
              child: Icon(
                Icons.notifications_none_rounded,
                color: _navInk.withValues(alpha: .8),
              ),
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            tooltip: 'Account menu',
            onSelected: (value) async {
              if (value == 'profile') {
                setState(() => _selected = 'Profile');
              } else if (value == 'settings') {
                setState(() => _selected = 'Settings');
              } else if (value == 'logout') {
                await widget.store.signOut();
              }
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'profile', child: Text('My profile')),
              PopupMenuItem(value: 'settings', child: Text('Settings')),
              PopupMenuDivider(),
              PopupMenuItem(value: 'logout', child: Text('Sign out')),
            ],
            child: Padding(
              padding: const EdgeInsets.fromLTRB(5, 6, 18, 6),
              child: Row(
                children: [
                  _Avatar(name: user.name, size: 38),
                  if (wide) ...[
                    const SizedBox(width: 10),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.name,
                          style: const TextStyle(
                            color: _navInk,
                            fontWeight: FontWeight.w700,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          user.role.label,
                          style: const TextStyle(
                            color: Color(0xFF657D8E),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 6),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF657D8E),
                      size: 19,
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(width: 7),
        ],
      ),
      body: Row(
        children: [
          if (wide) SizedBox(width: 250, child: _navigationContent(user)),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: KeyedSubtree(key: ValueKey(_selected), child: _page()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _navigationContent(SessionUser user) {
    final items = _availableModules;
    return Container(
      color: const Color(0xFF10283D),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (MediaQuery.sizeOf(context).width >= 1000)
            Padding(
              padding: const EdgeInsets.fromLTRB(23, 24, 16, 24),
              child: Row(
                children: [
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2D65C8), Color(0xFF159C98)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.health_and_safety_rounded,
                      color: Colors.white,
                      size: 23,
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Flexible(
                    child: Text(
                      'lumacare',
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        fontSize: 21,
                        letterSpacing: -.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(23, 8, 20, 12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 9),
              decoration: BoxDecoration(
                color: const Color(0xFF193C54),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Row(
                children: [
                  const Icon(Icons.circle, color: Color(0xFF39B9A8), size: 8),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      widget.store.firebaseEnabled
                          ? 'LIVE · Firebase'
                          : 'DEMO · Sample data',
                      style: const TextStyle(
                        color: Color(0xFFD8E8EE),
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: .5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(23, 20, 16, 9),
            child: Text(
              'WORKSPACE',
              style: TextStyle(
                color: _navMuted.withValues(alpha: .8),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.15,
              ),
            ),
          ),
          _NavItem(
            title: 'Dashboard',
            icon: Icons.grid_view_rounded,
            selected: _selected == 'Dashboard',
            onTap: () => _navigate('Dashboard'),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(23, 22, 16, 9),
            child: Text(
              'CARE & OPERATIONS',
              style: TextStyle(
                color: _navMuted.withValues(alpha: .8),
                fontSize: 10,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.05,
              ),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final module in items)
                  _NavItem(
                    title:
                        user.role == UserRole.patient && module.key == 'doctors'
                        ? 'Browse doctors'
                        : module.label,
                    icon: module.icon,
                    selected: _selected == module.key,
                    onTap: () => _navigate(module.key),
                  ),
                const SizedBox(height: 14),
                Padding(
                  padding: const EdgeInsets.fromLTRB(23, 7, 16, 9),
                  child: Text(
                    'ACCOUNT',
                    style: TextStyle(
                      color: _navMuted.withValues(alpha: .8),
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.05,
                    ),
                  ),
                ),
                _NavItem(
                  title: 'My profile',
                  icon: Icons.account_circle_outlined,
                  selected: _selected == 'Profile',
                  onTap: () => _navigate('Profile'),
                ),
                _NavItem(
                  title: 'Settings',
                  icon: Icons.settings_outlined,
                  selected: _selected == 'Settings',
                  onTap: () => _navigate('Settings'),
                ),
              ],
            ),
          ),
          Container(
            margin: const EdgeInsets.fromLTRB(14, 8, 14, 16),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF193C54),
              borderRadius: BorderRadius.circular(15),
              border: Border.all(color: const Color(0xFF2A5167)),
            ),
            child: Row(
              children: [
                _Avatar(name: user.name, size: 36),
                const SizedBox(width: 9),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        user.role.label,
                        style: const TextStyle(color: _navMuted, fontSize: 10),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Sign out',
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.store.signOut,
                  icon: const Icon(
                    Icons.logout_rounded,
                    size: 17,
                    color: _navMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.title,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String title;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Material(
        color: selected ? const Color(0xFF285477) : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(11),
          child: SizedBox(
            height: 42,
            child: Row(
              children: [
                const SizedBox(width: 12),
                if (selected)
                  Container(
                    width: 3,
                    height: 22,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: _brand,
                      borderRadius: BorderRadius.circular(5),
                    ),
                  )
                else
                  const SizedBox(width: 13),
                Icon(
                  icon,
                  size: 19,
                  color: selected ? Colors.white : const Color(0xFFB8CDD9),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      color: selected ? Colors.white : const Color(0xFFE0EBF0),
                      fontSize: 12,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                    ),
                  ),
                ),
                if (title == 'Notifications')
                  Container(
                    width: 7,
                    height: 7,
                    margin: const EdgeInsets.only(right: 15),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: Color(0xFF159C98),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({required this.name, this.size = 38});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final parts = name
        .replaceFirst('Dr. ', '')
        .split(' ')
        .where((part) => part.isNotEmpty)
        .take(2)
        .toList();
    final initials = parts.map((part) => part[0]).join().toUpperCase();
    return CircleAvatar(
      radius: size / 2,
      backgroundColor: const Color(0xFFDDECEF),
      child: Text(
        initials,
        style: TextStyle(
          color: _brand,
          fontSize: size * .31,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

const _teal = Color(0xFF2D65C8);
const _navy = Color(0xFF122C43);
const _muted = Color(0xFF657D8E);
const _line = Color(0xFFDCE7EE);

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key, required this.store});

  final HospitalStore store;

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _email;
  late final TextEditingController _specialty;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final user = widget.store.currentUser!;
    _name = TextEditingController(text: user.name);
    _email = TextEditingController(text: user.email);
    _specialty = TextEditingController(text: user.specialty);
  }

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _specialty.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    try {
      final verificationPending = await widget.store.updateProfile(
        name: _name.text,
        email: _email.text,
        specialty: _specialty.text,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              verificationPending
                  ? 'Profile saved. Verify your new email address to complete the change.'
                  : 'Profile updated successfully.',
            ),
          ),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9F4038),
            content: Text(error.toString()),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Your profile',
                style: TextStyle(
                  color: _navy,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Manage your account details and how your team sees you.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 20),
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _line),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Container(
                      width: 76,
                      height: 76,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: LinearGradient(
                          colors: [Color(0xFF2D65C8), Color(0xFF159C98)],
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        _initials(user.name),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 17),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              color: _navy,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            user.role.label,
                            style: const TextStyle(
                              color: _teal,
                              fontSize: 11,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            user.email,
                            style: const TextStyle(color: _muted, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.verified_user_outlined,
                      color: Color(0xFF23B5B0),
                      size: 23,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(23),
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _line),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Personal information',
                        style: TextStyle(
                          color: _navy,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Your role is managed by hospital administrators.',
                        style: TextStyle(color: _muted, fontSize: 11),
                      ),
                      const SizedBox(height: 20),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final columns = constraints.maxWidth > 650 ? 2 : 1;
                          final cellWidth =
                              (constraints.maxWidth - 14 * (columns - 1)) /
                              columns;
                          return Wrap(
                            spacing: 14,
                            runSpacing: 14,
                            children: [
                              SizedBox(
                                width: cellWidth,
                                child: TextFormField(
                                  controller: _name,
                                  decoration: const InputDecoration(
                                    labelText: 'Full name',
                                    prefixIcon: Icon(
                                      Icons.person_outline_rounded,
                                    ),
                                  ),
                                  validator: (value) =>
                                      value == null || value.trim().isEmpty
                                      ? 'Name is required'
                                      : null,
                                ),
                              ),
                              SizedBox(
                                width: cellWidth,
                                child: TextFormField(
                                  controller: _email,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: const InputDecoration(
                                    labelText: 'Email address',
                                    prefixIcon: Icon(
                                      Icons.mail_outline_rounded,
                                    ),
                                  ),
                                  validator: (value) {
                                    if (value == null ||
                                        !RegExp(r'^[^@]+@[^@]+\.[^@]+$')
                                            .hasMatch(value.trim())) {
                                      return 'Enter a valid email address';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                              if (user.role == UserRole.doctor)
                                SizedBox(
                                  width: cellWidth,
                                  child: TextFormField(
                                    controller: _specialty,
                                    decoration: const InputDecoration(
                                      labelText: 'Specialty',
                                      prefixIcon: Icon(
                                        Icons.medical_services_outlined,
                                      ),
                                    ),
                                  ),
                                ),
                              SizedBox(
                                width: cellWidth,
                                child: InputDecorator(
                                  decoration: const InputDecoration(
                                    labelText: 'Workspace role',
                                    prefixIcon: Icon(Icons.badge_outlined),
                                  ),
                                  child: Text(
                                    user.role.label,
                                    style: const TextStyle(
                                      color: _navy,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: 20),
                      Align(
                        alignment: Alignment.centerRight,
                        child: FilledButton.icon(
                          onPressed: _saving ? null : _save,
                          icon: _saving
                              ? const SizedBox(
                                  width: 15,
                                  height: 15,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.save_outlined, size: 17),
                          label: Text(_saving ? 'Saving...' : 'Save changes'),
                          style: FilledButton.styleFrom(
                            backgroundColor: _teal,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 13,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 15),
              const _SafetyNotice(),
            ],
          ),
        ),
      ),
    );
  }
}

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.store});

  final HospitalStore store;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _appointmentUpdates = true;
  bool _careReminders = true;
  bool _weeklySummary = false;
  bool _compactView = false;

  Future<void> _passwordReset() async {
    try {
      await widget.store.sendPasswordReset(widget.store.currentUser!.email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Password reset email sent.')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF9F4038),
            content: Text(error.toString().replaceFirst('Bad state: ', '')),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = widget.store.currentUser!;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(26, 22, 26, 36),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1050),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Settings',
                style: TextStyle(
                  color: _navy,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              const Text(
                'Personalize your workspace and account security.',
                style: TextStyle(color: _muted, fontSize: 12),
              ),
              const SizedBox(height: 20),
              _SettingSection(
                title: 'Notifications',
                subtitle: 'Choose which updates you receive.',
                icon: Icons.notifications_none_rounded,
                children: [
                  _ToggleRow(
                    title: 'Appointment updates',
                    subtitle: 'Changes to upcoming care visits',
                    value: _appointmentUpdates,
                    onChanged: (value) =>
                        setState(() => _appointmentUpdates = value),
                  ),
                  _ToggleRow(
                    title: 'Care reminders',
                    subtitle: 'Helpful reminders about your care',
                    value: _careReminders,
                    onChanged: (value) =>
                        setState(() => _careReminders = value),
                  ),
                  _ToggleRow(
                    title: 'Weekly summary',
                    subtitle: 'A weekly email summary of account activity',
                    value: _weeklySummary,
                    onChanged: (value) =>
                        setState(() => _weeklySummary = value),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              _SettingSection(
                title: 'Display',
                subtitle: 'Adjust how information is presented.',
                icon: Icons.display_settings_outlined,
                children: [
                  _ToggleRow(
                    title: 'Compact tables',
                    subtitle: 'Reduce spacing in data tables',
                    value: _compactView,
                    onChanged: (value) => setState(() => _compactView = value),
                  ),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 2),
                    leading: const Icon(
                      Icons.language_rounded,
                      color: _teal,
                      size: 20,
                    ),
                    title: const Text(
                      'Language',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: const Text(
                      'English (United States)',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: _muted,
                    ),
                    onTap: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('English (United States) is selected.'),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              _SettingSection(
                title: 'Account security',
                subtitle: 'Keep your sign-in details secure.',
                icon: Icons.shield_outlined,
                children: [
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 2),
                    leading: const Icon(
                      Icons.lock_reset_rounded,
                      color: _teal,
                      size: 20,
                    ),
                    title: const Text(
                      'Reset password',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      'Send a secure link to ${user.email}',
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                    trailing: const Icon(
                      Icons.chevron_right_rounded,
                      color: _muted,
                    ),
                    onTap: _passwordReset,
                  ),
                  ListTile(
                    contentPadding: const EdgeInsets.symmetric(vertical: 2),
                    leading: Icon(
                      widget.store.firebaseEnabled
                          ? Icons.cloud_done_outlined
                          : Icons.info_outline_rounded,
                      color: widget.store.firebaseEnabled
                          ? const Color(0xFF3B9B7C)
                          : const Color(0xFF2D65C8),
                      size: 20,
                    ),
                    title: const Text(
                      'Data mode',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      widget.store.firebaseEnabled
                          ? 'Connected to your configured Firebase project'
                          : 'Demo data is held in memory and resets on refresh',
                      style: const TextStyle(color: _muted, fontSize: 10),
                    ),
                    trailing: _ModeChip(firebase: widget.store.firebaseEnabled),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              _SettingSection(
                title: 'About LumaCare',
                subtitle: 'Hospital care coordination workspace.',
                icon: Icons.health_and_safety_outlined,
                children: const [
                  ListTile(
                    contentPadding: EdgeInsets.symmetric(vertical: 2),
                    leading: Icon(
                      Icons.verified_outlined,
                      color: _teal,
                      size: 20,
                    ),
                    title: Text(
                      'Version',
                      style: TextStyle(
                        color: _navy,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    subtitle: Text(
                      '1.0.0 · Web-first',
                      style: TextStyle(color: _muted, fontSize: 10),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              const _SafetyNotice(),
            ],
          ),
        ),
      ),
    );
  }
}

class _SettingSection extends StatelessWidget {
  const _SettingSection({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.children,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.fromLTRB(19, 17, 19, 9),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: _line),
      borderRadius: BorderRadius.circular(17),
    ),
    child: Column(
      children: [
        Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFE5EFFA),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: _teal, size: 19),
            ),
            const SizedBox(width: 11),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: _navy,
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(color: _muted, fontSize: 10),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 10),
        const Divider(height: 1, color: _line),
        ...children,
      ],
    ),
  );
}

class _ToggleRow extends StatelessWidget {
  const _ToggleRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => SwitchListTile(
    contentPadding: const EdgeInsets.symmetric(vertical: 2),
    title: Text(
      title,
      style: const TextStyle(
        color: _navy,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
    ),
    subtitle: Text(
      subtitle,
      style: const TextStyle(color: _muted, fontSize: 10),
    ),
    value: value,
    activeThumbColor: Colors.white,
    activeTrackColor: _teal,
    onChanged: onChanged,
  );
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.firebase});

  final bool firebase;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
    decoration: BoxDecoration(
      color: firebase ? const Color(0xFFEAF7F2) : const Color(0xFFEAF2FA),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      firebase ? 'LIVE' : 'DEMO',
      style: TextStyle(
        color: firebase ? const Color(0xFF277A5F) : const Color(0xFF244F78),
        fontSize: 9,
        fontWeight: FontWeight.w800,
      ),
    ),
  );
}

class _SafetyNotice extends StatelessWidget {
  const _SafetyNotice();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(14),
    decoration: BoxDecoration(
      color: const Color(0xFFEAF3F6),
      border: Border.all(color: const Color(0xFFD4E5EA)),
      borderRadius: BorderRadius.circular(13),
    ),
    child: const Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(Icons.privacy_tip_outlined, size: 18, color: Color(0xFF26714F)),
        SizedBox(width: 10),
        Expanded(
          child: Text(
            'Demo mode contains fictional sample records. Do not enter real patient information until your Firebase project, security rules, access controls, and privacy requirements have been reviewed.',
            style: TextStyle(
              color: Color(0xFF35566E),
              fontSize: 10,
              height: 1.5,
            ),
          ),
        ),
      ],
    ),
  );
}

String _initials(String name) => name
    .replaceFirst('Dr. ', '')
    .split(' ')
    .where((part) => part.isNotEmpty)
    .take(2)
    .map((part) => part[0])
    .join()
    .toUpperCase();
