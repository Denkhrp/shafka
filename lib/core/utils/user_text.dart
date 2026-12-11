import 'package:firebase_auth/firebase_auth.dart';

/// Ім'я для відображення: displayName → частина e-mail до «@» → «Користувач».
String displayNameOf(User? user) {
  final name = user?.displayName?.trim();
  if (name != null && name.isNotEmpty) return name;
  final email = user?.email;
  if (email != null && email.contains('@')) return email.split('@').first;
  return 'Користувач';
}

/// Ініціали для аватара: «Олена Коваль» → «ОК».
String initialsOf(String name) {
  final parts =
      name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '?';
  if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
  return (parts[0].substring(0, 1) + parts[1].substring(0, 1)).toUpperCase();
}
