import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/user_account.dart';
import '../widgets/stat_card.dart';
import 'settings_page.dart';

class TodoHomePage extends StatefulWidget {
  final UserAccount user;
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;
  final VoidCallback onLogOut;
  final VoidCallback onDeleteAccount;

  const TodoHomePage({
    super.key,
    required this.user,
    required this.isDark,
    required this.onThemeChanged,
    required this.onLogOut,
    required this.onDeleteAccount,
  });

  @override
  State<TodoHomePage> createState() => _TodoHomePageState();
}

class _TodoHomePageState extends State<TodoHomePage> {
  // Tasks belong to the logged-in user
  List<Task> get tasks => widget.user.tasks;

  final TextEditingController taskController =
      TextEditingController();

  late String selectedPriority = widget.user.defaultPriority;
  late String selectedCategory = widget.user.defaultCategory;
  String selectedFilter = 'All';

  String? selectedDate;
  String? selectedTime;

  int get completedTasks =>
      tasks.where((task) => task.isCompleted).length;

  int get pendingTasks =>
      tasks.where((task) => !task.isCompleted).length;

  // ---------- Actions ----------
  void addTask() {
    if (taskController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a task!'),
        ),
      );
      return;
    }

    setState(() {
      tasks.add(
        Task(
          title: taskController.text.trim(),
          priority: selectedPriority,
          category: selectedCategory,
          dueDate: selectedDate,
          dueTime: selectedTime,
        ),
      );

      taskController.clear();
      selectedDate = null;
      selectedTime = null;
    });
  }

  void deleteTask(int index) {
    setState(() {
      tasks.removeAt(index);
    });
  }

  void toggleTask(int index, bool value) {
    setState(() {
      tasks[index].isCompleted = value;
    });
  }

  void clearCompleted() {
    setState(() {
      tasks.removeWhere((task) => task.isCompleted);
    });
  }

  Future<void> pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );

    if (picked == null || !mounted) return;

    final day = picked.day.toString().padLeft(2, '0');
    final month = picked.month.toString().padLeft(2, '0');
    setState(() => selectedDate = '$day/$month/${picked.year}');
  }

  Future<void> pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (picked == null || !mounted) return;

    setState(() => selectedTime = picked.format(context));
  }

  Future<void> openSettings() async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          user: widget.user,
          isDark: widget.isDark,
          onThemeChanged: widget.onThemeChanged,
          onLogOut: widget.onLogOut,
          onDeleteAccount: widget.onDeleteAccount,
        ),
      ),
    );

    // Back from settings: refresh name, task list and default values
    if (!mounted) return;
    setState(() {
      selectedPriority = widget.user.defaultPriority;
      selectedCategory = widget.user.defaultCategory;
    });
  }

  List<Task> get filteredTasks {
    if (selectedFilter == 'Pending') {
      return tasks.where((task) => !task.isCompleted).toList();
    }

    if (selectedFilter == 'Completed') {
      return tasks.where((task) => task.isCompleted).toList();
    }

    return tasks;
  }

  Color priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return const Color(0xFFD64545);
      case 'Medium':
        return const Color(0xFFE08A1E);
      default:
        return const Color(0xFF3E9B6A);
    }
  }

  @override
  void dispose() {
    taskController.dispose();
    super.dispose();
  }

  // ---------- Colors (light / dark) ----------
  bool get dark => widget.isDark;

  static const Color accent = Color(0xFFFF6F89);

  Color get cardColor =>
      dark ? const Color(0xFF26222B) : const Color(0xFFFFD6DB);

  Color get fieldFill =>
      dark ? const Color(0xFF312C37) : const Color(0xFFFFF1F3);

  Color get borderColor =>
      dark ? const Color(0xFF453F4D) : const Color(0xFFF4B6C0);

  Color get mainText =>
      dark ? const Color(0xFFF2EDF3) : const Color(0xFF4A2F36);

  Color get subText =>
      dark ? const Color(0xFFB9AEBB) : const Color(0xFF8A6A72);

  // ---------- UI helpers ----------
  InputDecoration fieldDecoration({String? label, String? hint}) {
    final normalBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: BorderSide(color: borderColor),
    );

    return InputDecoration(
      labelText: label,
      hintText: hint,
      labelStyle: TextStyle(color: subText),
      hintStyle: TextStyle(color: subText),
      isDense: true,
      filled: true,
      fillColor: fieldFill,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 14,
      ),
      border: normalBorder,
      enabledBorder: normalBorder,
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: accent, width: 1.5),
      ),
    );
  }

  // Looks like a text field, but opens the date / time picker when tapped
  Widget pickerField({
    required String text,
    required bool hasValue,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: InputDecorator(
        decoration: fieldDecoration(),
        child: Row(
          children: [
            Expanded(
              child: Text(
                text,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: hasValue ? mainText : subText,
                ),
              ),
            ),
            Icon(icon, size: 18, color: subText),
          ],
        ),
      ),
    );
  }

  Widget buildDropdown({
    required String label,
    required String value,
    required List<String> items,
    required ValueChanged<String> onChanged,
  }) {
    return DropdownButtonFormField<String>(
      key: ValueKey('$label-$value'),
      initialValue: value,
      isExpanded: true,
      dropdownColor: fieldFill,
      style: TextStyle(color: mainText, fontSize: 16),
      decoration: fieldDecoration(label: label),
      items: items
          .map((item) => DropdownMenuItem(
                value: item,
                child: Text(item),
              ))
          .toList(),
      onChanged: (newValue) {
        if (newValue != null) onChanged(newValue);
      },
    );
  }

  // Row on wide screens, stacked column on narrow screens (phones)
  Widget adaptiveRow(bool wide, List<Widget> children, List<int> flex) {
    if (!wide) {
      return Column(
        children: [
          for (int i = 0; i < children.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == children.length - 1 ? 0 : 10,
              ),
              child: SizedBox(
                width: double.infinity,
                child: children[i],
              ),
            ),
        ],
      );
    }

    return Row(
      children: [
        for (int i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(flex: flex[i], child: children[i]),
        ],
      ],
    );
  }

  Widget buildForm() {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth > 520;

        return Column(
          children: [
            adaptiveRow(
              wide,
              [
                TextField(
                  controller: taskController,
                  onSubmitted: (_) => addTask(),
                  style: TextStyle(color: mainText),
                  decoration: fieldDecoration(hint: 'Enter a task...'),
                ),
                pickerField(
                  text: selectedDate ?? 'dd/mm/yyyy',
                  hasValue: selectedDate != null,
                  icon: Icons.calendar_today_outlined,
                  onTap: pickDate,
                ),
                pickerField(
                  text: selectedTime ?? '--:-- --',
                  hasValue: selectedTime != null,
                  icon: Icons.access_time,
                  onTap: pickTime,
                ),
              ],
              [5, 3, 3],
            ),
            const SizedBox(height: 10),
            adaptiveRow(
              wide,
              [
                buildDropdown(
                  label: 'Priority',
                  value: selectedPriority,
                  items: const ['High', 'Medium', 'Low'],
                  onChanged: (value) {
                    setState(() => selectedPriority = value);
                  },
                ),
                buildDropdown(
                  label: 'Category',
                  value: selectedCategory,
                  items: const ['Home', 'School'],
                  onChanged: (value) {
                    setState(() => selectedCategory = value);
                  },
                ),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: addTask,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accent,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: const Text(
                      'Add Task',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
                ),
              ],
              [3, 3, 3],
            ),
          ],
        );
      },
    );
  }

  Widget filterButton(String label, String value) {
    final selected = selectedFilter == value;

    return SizedBox(
      height: 44,
      child: ElevatedButton(
        onPressed: () => setState(() => selectedFilter = value),
        style: ElevatedButton.styleFrom(
          backgroundColor: selected
              ? accent
              : (dark
                  ? const Color(0xFF3A3441)
                  : const Color(0xFFFFB8C4)),
          foregroundColor: selected
              ? Colors.white
              : (dark
                  ? const Color(0xFFFF9FB2)
                  : const Color(0xFFA63A55)),
          elevation: selected ? 3 : 1,
          padding: const EdgeInsets.symmetric(horizontal: 4),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  Widget buildTaskItem(Task task) {
    final index = tasks.indexOf(task);
    final due = [task.dueDate, task.dueTime].whereType<String>().join(' • ');

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: fieldFill,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Checkbox(
            value: task.isCompleted,
            activeColor: accent,
            onChanged: (value) => toggleTask(index, value ?? false),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 15,
                    color: task.isCompleted ? subText : mainText,
                    decoration: task.isCompleted
                        ? TextDecoration.lineThrough
                        : null,
                  ),
                ),
                const SizedBox(height: 4),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    Text(
                      task.category,
                      style: TextStyle(fontSize: 12, color: subText),
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: BoxDecoration(
                            color: priorityColor(task.priority),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          task.priority,
                          style: TextStyle(fontSize: 12, color: subText),
                        ),
                      ],
                    ),
                    if (due.isNotEmpty)
                      Text(
                        'Due: $due',
                        style: TextStyle(fontSize: 12, color: subText),
                      ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => deleteTask(index),
            icon: const Icon(Icons.delete_outline, size: 20),
            color: subText,
            tooltip: 'Delete',
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    double progress = tasks.isEmpty
        ? 0
        : completedTasks / tasks.length;

    final visibleTasks = filteredTasks;

    return Scaffold(
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 780),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(18),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      blurRadius: 14,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // GREETING + SETTINGS
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            'Hi, ${widget.user.name.split(' ').first}',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: subText),
                          ),
                        ),
                        IconButton(
                          onPressed: openSettings,
                          icon: const Icon(Icons.settings_outlined),
                          color: subText,
                          tooltip: 'Settings',
                        ),
                      ],
                    ),

                    // TITLE
                    const Text(
                      'To-Do List',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 34,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),

                    const SizedBox(height: 6),

                    // DARK MODE
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Switch(
                          value: widget.isDark,
                          onChanged: widget.onThemeChanged,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Dark Mode',
                          style: TextStyle(color: mainText),
                        ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // TASK STATISTICS
                    Row(
                      children: [
                        Expanded(
                          child: StatCard(
                            title: 'Total',
                            count: tasks.length,
                            color: accent,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatCard(
                            title: 'Completed',
                            count: completedTasks,
                            color: const Color(0xFF3E9B6A),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: StatCard(
                            title: 'Pending',
                            count: pendingTasks,
                            color: const Color(0xFFE08A1E),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // PROGRESS
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Overall progress',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: mainText,
                          ),
                        ),
                        Text(
                          '${(progress * 100).round()}%',
                          style: TextStyle(fontSize: 13, color: subText),
                        ),
                      ],
                    ),

                    const SizedBox(height: 8),

                    LinearProgressIndicator(
                      value: progress,
                      minHeight: 6,
                      backgroundColor: fieldFill,
                      color: accent,
                      borderRadius: BorderRadius.circular(6),
                    ),

                    const SizedBox(height: 20),

                    // ADD TASK FORM
                    buildForm(),

                    const SizedBox(height: 18),

                    // FILTER BUTTONS
                    Row(
                      children: [
                        Expanded(child: filterButton('All Tasks', 'All')),
                        const SizedBox(width: 10),
                        Expanded(
                          child: filterButton('Pending Tasks', 'Pending'),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child:
                              filterButton('Completed Tasks', 'Completed'),
                        ),
                      ],
                    ),

                    if (completedTasks > 0)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: clearCompleted,
                          child: const Text('Clear completed'),
                        ),
                      ),

                    const SizedBox(height: 12),

                    // TASK LIST
                    if (visibleTasks.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 28),
                        child: Center(
                          child: Text(
                            'No tasks found',
                            style: TextStyle(color: subText),
                          ),
                        ),
                      )
                    else
                      ...visibleTasks.map(buildTaskItem),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}