import 'dart:convert';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart'; // Required for debugPrint
import 'package:shared_preferences/shared_preferences.dart';

class ScheduleItem {
  final String subject;
  final String time;
  final String room;
  final String day;

  ScheduleItem({
    required this.subject,
    required this.time,
    required this.room,
    required this.day,
  });

  Map<String, dynamic> toMap() => {
        'subject': subject,
        'time': time,
        'room': room,
        'day': day,
      };

  factory ScheduleItem.fromMap(Map<String, dynamic> map) => ScheduleItem(
        subject: map['subject'] ?? '',
        time: map['time'] ?? '',
        room: map['room'] ?? '',
        day: map['day'] ?? '',
      );
}

class UserData {
  final String name;
  final String id;
  final String cgpa;
  final String status;
  final String creditHours;
  final String rank;
  final String currentSemester;
  final String profileImage;
  final String email;
  final String number;
  final String password;
  final String role;
  final List<ScheduleItem> schedule;

  UserData({
    required this.name,
    required this.id,
    required this.cgpa,
    required this.status,
    required this.creditHours,
    required this.rank,
    required this.currentSemester,
    required this.profileImage,
    required this.email,
    required this.number,
    required this.password,
    this.role = "student",
    required this.schedule,
  });

  bool get isAdmin => role == "admin";

  Map<String, dynamic> toMap() => {
        'name': name,
        'id': id,
        'cgpa': cgpa,
        'status': status,
        'creditHours': creditHours,
        'rank': rank,
        'currentSemester': currentSemester,
        'profileImage': profileImage,
        'email': email,
        'number': number,
        'password': password,
        'role': role,
        'schedule': schedule.map((x) => x.toMap()).toList(),
      };

  factory UserData.fromMap(Map<String, dynamic> map) => UserData(
        name: map['name'] ?? '',
        id: map['id'] ?? '',
        cgpa: map['cgpa'] ?? '',
        status: map['status'] ?? '',
        creditHours: map['creditHours'] ?? '',
        rank: map['rank'] ?? '',
        currentSemester: map['currentSemester'] ?? '',
        profileImage: map['profileImage'] ?? '',
        email: map['email'] ?? '',
        number: map['number'] ?? '',
        password: map['password'] ?? '',
        role: map['role'] ?? 'student',
        schedule: (map['schedule'] as List? ?? [])
            .map((x) => ScheduleItem.fromMap(x as Map<String, dynamic>))
            .toList(),
      );

  static List<UserData> _users = [
    UserData(
      name: "DR/ Mohammed Marei",
      id: "ADMIN1",
      cgpa: "N/A",
      status: "Staff",
      creditHours: "N/A",
      rank: "Professor",
      currentSemester: "Spring 2026",
      profileImage: "assets/DR.jpeg",
      email: "marei@must.edu.eg",
      number: "01234567891",
      password: "2026",
      role: "admin",
      schedule: [],
    ),

    UserData(
      name: "Omar Othman",
      id: "200030143",
      cgpa: "3.85",
      status: "Active",
      creditHours: "128 / 144",
      rank: "12th",
      currentSemester: "Spring 2026",
      profileImage: "assets/Batran.jpeg",
      email: "omarelbatran5@gmail.com",
      number: "01091545743",
      password: "123",
      role: "student",
      schedule: [
        ScheduleItem(
            subject: "Mobile Application",
            day: "Monday",
            time: "09:00 AM",
            room: "Lab 5"),
        ScheduleItem(
            subject: "Software Engineering",
            day: "Monday",
            time: "12:00 PM",
            room: "Hall 2"),
        ScheduleItem(
            subject: "Graduation Project",
            day: "Wednesday",
            time: "10:00 AM",
            room: "Meeting Room"),
        ScheduleItem(
            subject: "Data Mining",
            day: "Wednesday",
            time: "11:00 AM",
            room: "Lab 3"),
      ],
    ),
    UserData(
      name: "Mohamed Nagui",
      id: "202610880",
      cgpa: "3.92",
      status: "Active",
      creditHours: "130 / 144",
      rank: "3rd",
      currentSemester: "Spring 2026",
      profileImage: "assets/Bastamy.jpeg",
      email: "202610880",
      number: "01234567890",
      password: "123",
      role: "student",
      schedule: [
        ScheduleItem(
            subject: "Neural Networks",
            day: "Sunday",
            time: "08:30 AM",
            room: "Hall B"),
        ScheduleItem(
            subject: "Data Mining",
            day: "Tuesday",
            time: "11:00 AM",
            room: "Lab 3"),
      ],
    ),
    UserData(
      name: "Zeyad Sayed",
      id: "202610441",
      cgpa: "3.45",
      status: "Active",
      creditHours: "110 / 144",
      rank: "45th",
      currentSemester: "Spring 2026",
      profileImage: "assets/Zeyad.jpeg",
      email: "202610441",
      number: "01122334455",
      password: "123",
      role: "student",
      schedule: [
        ScheduleItem(
            subject: "Operating Systems",
            day: "Monday",
            time: "01:00 PM",
            room: "Hall A"),
        ScheduleItem(
            subject: "Algorithms",
            day: "Thursday",
            time: "10:00 AM",
            room: "Lab 1"),
      ],
    ),
    UserData(
      name: "Omar Mohamed",
      id: "202610229",
      cgpa: "3.70",
      status: "On Leave",
      creditHours: "90 / 144",
      rank: "20th",
      currentSemester: "Fall 2025",
      profileImage: "assets/3mera.jpeg",
      email: "202610229",
      number: "01555667788",
      password: "123",
      role: "student",
      schedule: [],
    ),
    UserData(
      name: "Hassan Kablawi",
      id: "202610667",
      cgpa: "2.80",
      status: "Probation",
      creditHours: "140 / 144",
      rank: "88th",
      currentSemester: "Spring 2026",
      profileImage: "assets/Hassan.jpeg",
      email: "202610667",
      number: "01000111222",
      password: "123",
      role: "student",
      schedule: [
        ScheduleItem(
            subject: "Network Security",
            day: "Saturday",
            time: "09:00 AM",
            room: "Lab 4"),
        ScheduleItem(
            subject: "Cloud Computing",
            day: "Wednesday",
            time: "12:00 PM",
            room: "Hall 5"),
      ],
    ),
    UserData(
      name: "Adham Mohamed",
      id: "200031260",
      cgpa: "4.00",
      status: "Active",
      creditHours: "135 / 144",
      rank: "1st",
      currentSemester: "Spring 2026",
      profileImage: "assets/Adham.jpeg",
      email: "adham@example.com",
      number: "01288990011",
      password: "123",
      role: "student",
      schedule: [
        ScheduleItem(
            subject: "Machine Learning",
            day: "Sunday",
            time: "10:00 AM",
            room: "AI Lab"),
        ScheduleItem(
            subject: "Embedded Systems",
            day: "Tuesday",
            time: "01:30 PM",
            room: "Lab 2"),
      ],
    ),
  ];

  static List<UserData> get allUsers => _users;
  static UserData? currentUser;

  static Future<void> init() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? usersJson = prefs.getString('users_data');
      if (usersJson != null) {
        final List<dynamic> decoded = jsonDecode(usersJson);
        _users = decoded
            .map((u) => UserData.fromMap(u as Map<String, dynamic>))
            .toList();
      }
    } catch (e) {
      // FIX: Changed print to debugPrint to satisfy avoid_print linting
      debugPrint("Error loading user data: $e");
    }
  }

  static Future<void> _saveToStorage() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_users.map((u) => u.toMap()).toList());
    await prefs.setString('users_data', encoded);
  }

  static Future<void> updateUser({
    required String originalId,
    required String newName,
    required String newId,
    required String newGpa,
    required String newStatus,
    required String newCredit,
    required String newRank,
    required String newSemester,
    required String newEmail,
    required String newNumber,
    required String newPass,
    required String newRole,
    required String newImage,
  }) async {
    int index = _users.indexWhere((u) => u.id == originalId);
    if (index != -1) {
      final updatedUser = UserData(
        name: newName,
        id: newId,
        cgpa: newGpa,
        status: newStatus,
        creditHours: newCredit,
        rank: newRank,
        currentSemester: newSemester,
        profileImage: newImage,
        email: newEmail,
        number: newNumber,
        password: newPass,
        role: newRole,
        schedule: _users[index].schedule,
      );

      _users[index] = updatedUser;
      await _saveToStorage();

      if (currentUser?.id == originalId) {
        currentUser = updatedUser;
      }
    }
  }

  static bool login(String input, String inputPassword) {
    final user = _users.firstWhereOrNull(
      (u) =>
          (u.email == input || u.id == input || u.number == input) &&
          u.password == inputPassword,
    );

    if (user != null) {
      currentUser = user;
      return true;
    }
    currentUser = null;
    return false;
  }
}