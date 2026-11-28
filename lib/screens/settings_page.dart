import 'package:flutter/material.dart';
import '../models/user_account.dart';
import '../widgets/app_colors.dart';

class SettingsPage extends StatefulWidget {
  final UserAccount user;
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogOut;
  final VoidCallback onDeleteAccount;

  const SettingsPage({
    super.key,
    required this.user,
    required this.isDark,
    required this.onThemeChanged,
    required this.onLogOut,
    required this.onDeleteAccount,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late bool darkMode = widget.isDark;

  UserAccount get user => widget.user;

  void showMessage(String text) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(text)),
    );
  }

  Future<bool> confirm(String title, String message, String action) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(action),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // ---------- Actions ----------
  Future<void> editName() async {
    final controller = TextEditingController(text: user.name);

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Edit name'),
        content: TextField(
          controller: controller,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Full name'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (newName != null && newName.isNotEmpty) {
      setState(() => user.name = newName);
    }
  }

  Future<void> changePassword() async {
    final current = TextEditingController();
    final newPassword = TextEditingController();
    final confirmPassword = TextEditingController();
    String? error;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Change password'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: current,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'Current password'),
              ),
              TextField(
                controller: newPassword,
                obscureText: true,
                decoration:
                    const InputDecoration(labelText: 'New password'),
              ),
              TextField(
                controller: confirmPassword,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm new password',
                ),
              ),
              if (error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 12),
                  child: Text(
                    error!,
                    style: const TextStyle(
                      color: Color(0xFFD64545),
                      fontSize: 13,
                    ),
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () {
                if (current.text != user.password) {
                  setDialogState(
                      () => error = 'Current password is incorrect.');
                } else if (newPassword.text.length < 6) {
                  setDialogState(
                      () => error = 'Use at least 6 characters.');
                } else if (newPassword.text != confirmPassword.text) {
                  setDialogState(() => error = 'Passwords do not match.');
                } else {
                  Navigator.pop(dialogContext, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );

    if (saved == true) {
      user.password = newPassword.text;
      if (mounted) showMessage('Password updated');
    }
  }

  Future<void> clearCompleted() async {
    final done = user.tasks.where((task) => task.isCompleted).length;

    if (done == 0) {
      showMessage('No completed tasks to clear');
      return;
    }

    final ok = await confirm(
      'Clear completed tasks',
      'Remove $done completed task(s)?',
      'Clear',
    );

    if (ok) {
      setState(() => user.tasks.removeWhere((task) => task.isCompleted));
      if (mounted) showMessage('Completed tasks cleared');
    }
  }

  Future<void> deleteAllTasks() async {
    if (user.tasks.isEmpty) {
      showMessage('You have no tasks');
      return;
    }

    final ok = await confirm(
      'Delete all tasks',
      'This will remove all ${user.tasks.length} task(s). This cannot be undone.',
      'Delete',
    );

    if (ok) {
      setState(() => user.tasks.clear());
      if (mounted) showMessage('All tasks deleted');
    }
  }

  Future<void> logOut() async {
    final ok = await confirm('Log out', 'Log out of your account?', 'Log out');

    if (ok && mounted) {
      Navigator.pop(context);
      widget.onLogOut();
    }
  }

  Future<void> deleteAccount() async {
    final ok = await confirm(
      'Delete account',
      'Your account and all of its tasks will be removed permanently.',
      'Delete',
    );

    if (ok && mounted) {
      Navigator.pop(context);
      widget.onDeleteAccount();
    }
  }

  // ---------- UI helpers ----------
  Widget section(String title, List<Widget> tiles) {
    final children = <Widget>[];

    for (int i = 0; i < tiles.length; i++) {
      if (i > 0) {
        children.add(Divider(
          height: 1,
          indent: 16,
          endIndent: 16,
          color: AppColors.border(context),
        ));
      }
      children.add(tiles[i]);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 4, bottom: 8),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 12,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w600,
                color: AppColors.subText(context),
              ),
            ),
          ),
          Material(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(14),
            clipBehavior: Clip.antiAlias,
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget optionDropdown({
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButton<String>(
      value: value,
      underline: const SizedBox.shrink(),
      dropdownColor: AppColors.field(context),
      style: TextStyle(color: AppColors.mainText(context), fontSize: 15),
      items: items
          .map((item) => DropdownMenuItem(value: item, child: Text(item)))
          .toList(),
      onChanged: (newValue) {
        if (newValue != null) onChanged(newValue);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final mainText = AppColors.mainText(context);
    final subText = AppColors.subText(context);
    const danger = Color(0xFFD64545);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Settings',
          style: TextStyle(fontWeight: FontWeight.w600),
        ),
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: mainText,
        elevation: 0,
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              section('Profile', [
                ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    child: Text(user.name.isEmpty
                        ? '?'
                        : user.name[0].toUpperCase()),
                  ),
                  title: Text(user.name, style: TextStyle(color: mainText)),
                  subtitle:
                      Text(user.email, style: TextStyle(color: subText)),
                  trailing: Icon(Icons.edit_outlined, color: subText),
                  onTap: editName,
                ),
              ]),

              section('Appearance', [
                SwitchListTile(
                  title: Text('Dark mode', style: TextStyle(color: mainText)),
                  value: darkMode,
                  onChanged: (value) {
                    setState(() => darkMode = value);
                    widget.onThemeChanged(value);
                  },
                ),
              ]),

              section('Tasks', [
                ListTile(
                  title: Text('Default priority',
                      style: TextStyle(color: mainText)),
                  trailing: optionDropdown(
                    value: user.defaultPriority,
                    items: const ['High', 'Medium', 'Low'],
                    onChanged: (value) =>
                        setState(() => user.defaultPriority = value),
                  ),
                ),
                ListTile(
                  title: Text('Default category',
                      style: TextStyle(color: mainText)),
                  trailing: optionDropdown(
                    value: user.defaultCategory,
                    items: const ['Home', 'School'],
                    onChanged: (value) =>
                        setState(() => user.defaultCategory = value),
                  ),
                ),
                ListTile(
                  title: Text('Clear completed tasks',
                      style: TextStyle(color: mainText)),
                  trailing: Icon(Icons.chevron_right, color: subText),
                  onTap: clearCompleted,
                ),
                ListTile(
                  title: const Text('Delete all tasks',
                      style: TextStyle(color: danger)),
                  onTap: deleteAllTasks,
                ),
              ]),

              section('Account', [
                ListTile(
                  title: Text('Change password',
                      style: TextStyle(color: mainText)),
                  trailing: Icon(Icons.chevron_right, color: subText),
                  onTap: changePassword,
                ),
                ListTile(
                  title: Text('Log out', style: TextStyle(color: mainText)),
                  trailing: Icon(Icons.logout, color: subText, size: 20),
                  onTap: logOut,
                ),
                ListTile(
                  title: const Text('Delete account',
                      style: TextStyle(color: danger)),
                  onTap: deleteAccount,
                ),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}