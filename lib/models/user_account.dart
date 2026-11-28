import 'task.dart';

// One registered user. Each user keeps their own tasks and settings.
class UserAccount {
  String name;
  final String email;
  String password;

  // Settings
  String defaultPriority;
  String defaultCategory;

  final List<Task> tasks = [];

  UserAccount({
    required this.name,
    required this.email,
    required this.password,
    this.defaultPriority = 'Medium',
    this.defaultCategory = 'Home',
  });
}