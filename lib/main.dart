// ======================= IMPORTS =======================

import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:firebase_core/firebase_core.dart';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:painter/painter.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:cloud_firestore/cloud_firestore.dart';

import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

// ======================= MAIN =======================

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  final prefs = await SharedPreferences.getInstance();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => AuthProvider(prefs)),
        ChangeNotifierProvider(create: (context) => NoteProvider(prefs)),
      ],
      child: const MyApp(),
    ),
  );
}
// ======================= THEME =======================

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.light;

  ThemeMode get themeMode => _themeMode;

  void toggleTheme() {
    _themeMode = _themeMode == ThemeMode.light
        ? ThemeMode.dark
        : ThemeMode.light;

    notifyListeners();
  }
}

// ======================= APP ROOT =======================

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const Color primarySeedColor = Color(0xFF2E86C1);

    final ThemeData lightTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.light,
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );

    final ThemeData darkTheme = ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(
        seedColor: primarySeedColor,
        brightness: Brightness.dark,
      ),
      appBarTheme: const AppBarTheme(centerTitle: true),
    );

    return Consumer2<ThemeProvider, AuthProvider>(
      builder: (context, themeProvider, authProvider, child) {
        return MaterialApp(
          title: 'Smart Notes',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: themeProvider.themeMode,
          home: authProvider.isAuthenticated
              ? const MyHomePage()
              : const LoginScreen(),
        );
      },
    );
  }
}

// ======================= MODELS =======================

class User {
  final String id;
  final String name;
  final String email;
  final String bio;
  final String occupation;
  final String joinDate;

  User({
    required this.id,
    required this.name,
    required this.email,
    this.bio = 'Hello! I am using Smart Notes.',
    this.occupation = 'Enthusiast',
    required this.joinDate,
  });

  User copyWith({String? name, String? bio, String? occupation}) {
    return User(
      id: id,
      name: name ?? this.name,
      email: email,
      bio: bio ?? this.bio,
      occupation: occupation ?? this.occupation,
      joinDate: joinDate,
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'name': name,
    'email': email,
    'bio': bio,
    'occupation': occupation,
    'joinDate': joinDate,
  };

  factory User.fromMap(Map<String, dynamic> map) {
    return User(
      id: map['id'] ?? '',
      name: map['name'] ?? '',
      email: map['email'] ?? '',
      bio: map['bio'] ?? '',
      occupation: map['occupation'] ?? '',
      joinDate: map['joinDate'] ?? '',
    );
  }

  String toJson() => json.encode(toMap());

  factory User.fromJson(String source) => User.fromMap(json.decode(source));
}

// ======================= TODO MODEL =======================

class TodoItem {
  String title;
  bool isDone;

  TodoItem({required this.title, this.isDone = false});

  Map<String, dynamic> toMap() => {'title': title, 'isDone': isDone};

  factory TodoItem.fromMap(Map<String, dynamic> map) {
    return TodoItem(title: map['title'], isDone: map['isDone']);
  }
}

// ======================= NOTE MODEL =======================

class Note {
  final String id;
  final String userId;
  final String title;
  final String content;
  final String date;
  final bool isPinned;
  final String priority;
  final String type;

  final List<TodoItem>? todoItems;

  final String? imageUrl;
  final String? drawingBase64;

  Note({
    required this.id,
    required this.userId,
    required this.title,
    required this.content,
    required this.date,
    this.isPinned = false,
    this.priority = 'Low',
    this.type = 'text',
    this.todoItems,
    this.imageUrl,
    this.drawingBase64,
  });

  Note copyWith({
    String? title,
    String? content,
    bool? isPinned,
    String? priority,
    List<TodoItem>? todoItems,
    String? imageUrl,
    String? drawingBase64,
  }) {
    return Note(
      id: id,
      userId: userId,
      title: title ?? this.title,
      content: content ?? this.content,
      date: date,
      isPinned: isPinned ?? this.isPinned,
      priority: priority ?? this.priority,
      type: type,
      todoItems: todoItems ?? this.todoItems,
      imageUrl: imageUrl ?? this.imageUrl,
      drawingBase64: drawingBase64 ?? this.drawingBase64,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'title': title,
      'content': content,
      'date': date,
      'isPinned': isPinned,
      'priority': priority,
      'type': type,
      'todoItems': todoItems?.map((x) => x.toMap()).toList(),
      'imageUrl': imageUrl,
      'drawingBase64': drawingBase64,
    };
  }

  factory Note.fromMap(Map<String, dynamic> map) {
    return Note(
      id: map['id'] ?? const Uuid().v4(),
      userId: map['userId'] ?? '',
      title: map['title'] ?? '',
      content: map['content'] ?? '',
      date: map['date'] ?? DateTime.now().toIso8601String(),
      isPinned: map['isPinned'] ?? false,
      priority: map['priority'] ?? 'Low',
      type: map['type'] ?? 'text',
      todoItems: map['todoItems'] != null
          ? List<TodoItem>.from(
              map['todoItems']?.map((x) => TodoItem.fromMap(x)),
            )
          : null,
      imageUrl: map['imageUrl'],
      drawingBase64: map['drawingBase64'],
    );
  }

  String toJson() => json.encode(toMap());

  factory Note.fromJson(String source) => Note.fromMap(json.decode(source));
}

// ======================= AUTH PROVIDER =======================

class AuthProvider with ChangeNotifier {
  final SharedPreferences _prefs;

  User? _currentUser;

  final firebase_auth.FirebaseAuth _auth = firebase_auth.FirebaseAuth.instance;

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  AuthProvider(this._prefs) {
    _loadUser();
  }

  bool get isAuthenticated => _currentUser != null;

  User? get currentUser => _currentUser;

  void _loadUser() async {
    final firebaseUser = _auth.currentUser;

    if (firebaseUser != null && firebaseUser.emailVerified) {
      final doc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (doc.exists) {
        _currentUser = User.fromMap(doc.data()!);
        notifyListeners();
      }
    }
  }

  Future<bool> register(String name, String email, String password) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await credential.user!.sendEmailVerification();

      final user = User(
        id: credential.user!.uid,
        name: name,
        email: email,
        joinDate: DateTime.now().toIso8601String().split('T')[0],
      );

      await _firestore.collection('users').doc(user.id).set({
        ...user.toMap(),
        'emailVerified': false,
      });

      print("REGISTER SUCCESS");

      return true;
    } on firebase_auth.FirebaseAuthException catch (e) {
      debugPrint("================================");
      debugPrint("FIREBASE ERROR CODE: ${e.code}");
      debugPrint("FIREBASE ERROR MESSAGE: ${e.message}");
      debugPrint("================================");

      rethrow;
    } catch (e) {
      print("GENERAL ERROR: $e");

      rethrow;
    }
  }

  Future<bool> login(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      await credential.user!.reload();

      final firebaseUser = _auth.currentUser;

      if (firebaseUser == null) {
        return false;
      }

      if (!firebaseUser.emailVerified) {
        await _auth.signOut();
        return false;
      }

      final doc = await _firestore
          .collection('users')
          .doc(firebaseUser.uid)
          .get();

      if (doc.exists) {
        _currentUser = User.fromMap(doc.data()!);

        await _firestore.collection('users').doc(firebaseUser.uid).update({
          'emailVerified': true,
        });

        notifyListeners();

        return true;
      }

      return false;
    } on firebase_auth.FirebaseAuthException catch (e) {
      print(e.message);
      return false;
    }
  }

  Future<void> updateUserProfile(
    String name,
    String occupation,
    String bio,
  ) async {
    if (_currentUser != null) {
      _currentUser = _currentUser!.copyWith(
        name: name,
        occupation: occupation,
        bio: bio,
      );

      await _firestore.collection('users').doc(_currentUser!.id).update({
        'name': name,
        'occupation': occupation,
        'bio': bio,
      });

      notifyListeners();
    }
  }

  Future<void> sendPasswordResetEmail(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  Future<void> resendVerificationEmail() async {
    final user = _auth.currentUser;

    if (user != null) {
      await user.sendEmailVerification();
    }
  }

  void logout() async {
    _currentUser = null;

    await _auth.signOut();

    notifyListeners();
  }
}

// ======================= NOTE PROVIDER =======================

class NoteProvider with ChangeNotifier {
  List<Note> _notes = [];
  final SharedPreferences _prefs;
  String _searchQuery = '';

  NoteProvider(this._prefs) {
    loadNotes();
  }

  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    notifyListeners();
  }

  List<Note> getNotesForUser(String userId) {
    var userNotes = _notes.where((note) => note.userId == userId).toList();
    if (_searchQuery.isNotEmpty) {
      userNotes = userNotes
          .where(
            (note) =>
                note.title.toLowerCase().contains(_searchQuery) ||
                note.content.toLowerCase().contains(_searchQuery),
          )
          .toList();
    }
    return userNotes;
  }

  Note? getNoteById(String id) {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  void loadNotes() {
    final notesData = _prefs.getStringList('notes_v3') ?? [];
    _notes = notesData
        .map((noteData) {
          try {
            return Note.fromJson(noteData);
          } catch (e) {
            print("Error loading a note: $e");
            return null;
          }
        })
        .whereType<Note>()
        .toList(); // Filter out nulls
    notifyListeners();
  }

  void addNote(Note note) {
    _notes.add(note);
    _saveNotes();
  }

  void updateNote(Note note) {
    final index = _notes.indexWhere((n) => n.id == note.id);
    if (index != -1) {
      _notes[index] = note;
      _saveNotes();
    }
  }

  void deleteNote(String id) {
    _notes.removeWhere((n) => n.id == id);
    _saveNotes();
  }

  void _saveNotes() {
    final notesData = _notes.map((note) => note.toJson()).toList();
    _prefs.setStringList('notes_v3', notesData);
    notifyListeners();
  }
}

// --- Auth Screens ---
class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final emailCtrl = TextEditingController();
    final passCtrl = TextEditingController();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(32.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.auto_awesome_mosaic_rounded,
                  size: 80,
                  color: Colors.blue,
                ),
                const SizedBox(height: 24),
                const Text(
                  'Smart Notes',
                  style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
                ),
                const Text(
                  'Your thoughts, organized.',
                  style: TextStyle(color: Colors.grey),
                ),
                const SizedBox(height: 48),
                TextField(
                  controller: emailCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.email),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: passCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Password',
                    prefixIcon: Icon(Icons.lock),
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () async {
                      final success = await context.read<AuthProvider>().login(
                        emailCtrl.text,
                        passCtrl.text,
                      );
                      if (!success && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invalid credentials')),
                        );
                      }
                    },
                    child: const Text('Login', style: TextStyle(fontSize: 16)),
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const RegisterScreen()),
                  ),
                  child: const Text('Create a new account'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final nameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passCtrl = TextEditingController();
  final confirmPassCtrl = TextEditingController();

  @override
  void dispose() {
    nameCtrl.dispose();
    emailCtrl.dispose();
    passCtrl.dispose();
    confirmPassCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register'), elevation: 0),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(32.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: nameCtrl,
                decoration: const InputDecoration(
                  labelText: 'Full Name',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your full name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: emailCtrl,
                decoration: const InputDecoration(
                  labelText: 'Email',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your email';
                  }
                  final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+');
                  if (!emailRegex.hasMatch(value)) {
                    return 'Please enter a valid email address';
                  }
                  if (!value.endsWith('@gmail.com')) {
                    return 'Only Gmail addresses are allowed';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: passCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter a password';
                  }
                  if (value.length < 8) {
                    return 'Password must be at least 8 characters long';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: confirmPassCtrl,
                obscureText: true,
                decoration: const InputDecoration(
                  labelText: 'Confirm Password',
                  prefixIcon: Icon(Icons.lock),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value != passCtrl.text) {
                    return 'Passwords do not match';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: () async {
                    if (!_formKey.currentState!.validate()) {
                      return;
                    }

                    try {
                      final authProvider = context.read<AuthProvider>();

                      final success = await authProvider.register(
                        nameCtrl.text.trim(),
                        emailCtrl.text.trim(),
                        passCtrl.text.trim(),
                      );

                      if (success && mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Verification email sent'),
                          ),
                        );

                        Navigator.pop(context);
                      }
                    } on firebase_auth.FirebaseAuthException catch (e) {
                      String message = "Registration failed";

                      if (e.code == 'email-already-in-use') {
                        message = "Email already exists";
                      } else if (e.code == 'invalid-email') {
                        message = "Invalid email";
                      } else if (e.code == 'weak-password') {
                        message = "Weak password";
                      }

                      if (mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(message)));
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(
                          context,
                        ).showSnackBar(SnackBar(content: Text(e.toString())));
                      }
                    }
                  },
                  child: const Text(
                    'Create Account',
                    style: TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Home Screen ---
class MyHomePage extends StatelessWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthProvider>().currentUser;
    final noteProvider = context.watch<NoteProvider>();
    if (user == null) return const SizedBox();

    final userNotes = noteProvider.getNotesForUser(user.id);
    final pinnedNotes = userNotes.where((n) => n.isPinned).toList();
    final otherNotes = userNotes.where((n) => !n.isPinned).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Smart Notes',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const CircleAvatar(
              radius: 14,
              child: Icon(Icons.person, size: 18),
            ),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ProfileScreen()),
            ),
          ),
          const SizedBox(width: 8),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: TextField(
              onChanged: (val) =>
                  context.read<NoteProvider>().setSearchQuery(val),
              decoration: InputDecoration(
                hintText: 'Search notes...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Theme.of(
                  context,
                ).colorScheme.surfaceContainerHighest.withAlpha(128),
                contentPadding: const EdgeInsets.all(0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      body: userNotes.isEmpty
          ? const Center(
              child: Text(
                'No notes found. Create one!',
                style: TextStyle(color: Colors.grey),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (pinnedNotes.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'PINNED',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  ...pinnedNotes.map((note) => NoteCard(note: note)),
                  const SizedBox(height: 16),
                ],
                if (otherNotes.isNotEmpty) ...[
                  const Padding(
                    padding: EdgeInsets.only(left: 4, bottom: 8),
                    child: Text(
                      'ALL NOTES',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: Colors.grey,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  ...otherNotes.map((note) => NoteCard(note: note)),
                ],
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddNoteMenu(context),
        icon: const Icon(Icons.add),
        label: const Text('New Note'),
      ),
    );
  }

  void _showAddNoteMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Wrap(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'Create New',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.blueAccent,
              child: Icon(Icons.text_fields, color: Colors.white),
            ),
            title: const Text('Text Note'),
            subtitle: const Text('Write down your thoughts'),
            onTap: () {
              Navigator.pop(context);
              _navToAdd(context, 'text');
            },
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.orangeAccent,
              child: Icon(Icons.check_box, color: Colors.white),
            ),
            title: const Text('Todo List'),
            subtitle: const Text('Create a checklist'),
            onTap: () {
              Navigator.pop(context);
              _navToAdd(context, 'todo');
            },
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.green,
              child: Icon(Icons.image, color: Colors.white),
            ),
            title: const Text('Image Note'),
            subtitle: const Text('Save a picture with notes'),
            onTap: () {
              Navigator.pop(context);
              _navToAdd(context, 'image');
            },
          ),
          ListTile(
            leading: const CircleAvatar(
              backgroundColor: Colors.purple,
              child: Icon(Icons.brush, color: Colors.white),
            ),
            title: const Text('Drawing'),
            subtitle: const Text('Create a drawing'),
            onTap: () {
              Navigator.pop(context);
              _navToAdd(context, 'drawing');
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  void _navToAdd(BuildContext context, String type) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AddEditNoteScreen(noteType: type)),
    );
  }
}

class NoteCard extends StatelessWidget {
  final Note note;
  const NoteCard({super.key, required this.note});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => NoteDetailScreen(noteId: note.id)),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    note.type == 'todo'
                        ? Icons.check_box
                        : (note.type == 'image'
                              ? Icons.image
                              : (note.type == 'drawing'
                                    ? Icons.brush
                                    : Icons.note)),
                    size: 20,
                    color: _getPriorityColor(),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      note.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  if (note.isPinned)
                    const Icon(Icons.push_pin, size: 16, color: Colors.blue),
                ],
              ),
              const SizedBox(height: 8),
              _buildSubtitle(context),
              const SizedBox(height: 12),
              Text(
                note.date.split('T')[0],
                style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSubtitle(BuildContext context) {
    if (note.type == 'todo') {
      int done = note.todoItems?.where((i) => i.isDone).length ?? 0;
      int total = note.todoItems?.length ?? 0;
      return Text(
        '$done/$total items completed',
        style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
      );
    }
    if (note.type == 'image') {
      return Row(
        children: [
          const Icon(
            Icons.photo_size_select_actual_outlined,
            size: 14,
            color: Colors.grey,
          ),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              note.content.isEmpty ? 'Image attached' : note.content,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      );
    }
    if (note.type == 'drawing') {
      return const Text(
        'Drawing note',
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
      );
    }
    return Text(
      note.content,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant),
    );
  }

  Color _getPriorityColor() {
    if (note.priority == 'High') return Colors.redAccent;
    if (note.priority == 'Medium') return Colors.orangeAccent;
    return Colors.green;
  }
}

// --- FULL VIEW: Note Detail Screen ---
class NoteDetailScreen extends StatelessWidget {
  final String noteId;
  const NoteDetailScreen({super.key, required this.noteId});

  @override
  Widget build(BuildContext context) {
    // Watch the specific note by ID so if we edit it and come back, it updates.
    final note = context.watch<NoteProvider>().getNoteById(noteId);

    if (note == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Note not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Note'),
        actions: [
          IconButton(
            icon: Icon(
              note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            ),
            onPressed: () => context.read<NoteProvider>().updateNote(
              note.copyWith(isPinned: !note.isPinned),
            ),
            tooltip: 'Pin/Unpin',
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
            onPressed: () {
              context.read<NoteProvider>().deleteNote(note.id);
              Navigator.pop(context);
            },
            tooltip: 'Delete',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Priority & Date Row
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: _getPriorityColor(note.priority).withAlpha(51),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${note.priority} Priority',
                    style: TextStyle(
                      color: _getPriorityColor(note.priority),
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ),
                Text(
                  note.date.split('T')[0],
                  style: const TextStyle(color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Title
            Text(
              note.title,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                height: 1.2,
              ),
            ),
            const SizedBox(height: 24),

            // Dynamic Content
            if (note.type == 'text')
              Text(
                note.content,
                style: const TextStyle(fontSize: 16, height: 1.6),
              ),

            if (note.type == 'image' && note.imageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  note.imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              if (note.content.isNotEmpty)
                Text(
                  note.content,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],
            if (note.type == 'drawing' && note.drawingBase64 != null) ...[
              SizedBox(
                height: 300,
                width: double.infinity,
                child: Image.memory(base64Decode(note.drawingBase64!)),
              ),
              const SizedBox(height: 16),
              if (note.content.isNotEmpty)
                Text(
                  note.content,
                  style: const TextStyle(
                    fontSize: 16,
                    height: 1.6,
                    fontStyle: FontStyle.italic,
                  ),
                ),
            ],

            if (note.type == 'todo' && note.todoItems != null) ...[
              const Divider(),
              const SizedBox(height: 8),
              ...note.todoItems!.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4.0),
                  child: Row(
                    children: [
                      Icon(
                        item.isDone
                            ? Icons.check_circle
                            : Icons.radio_button_unchecked,
                        color: item.isDone ? Colors.green : Colors.grey,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          item.title,
                          style: TextStyle(
                            fontSize: 16,
                            decoration: item.isDone
                                ? TextDecoration.lineThrough
                                : null,
                            color: item.isDone ? Colors.grey : null,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => AddEditNoteScreen(note: note, noteType: note.type),
          ),
        ),
        child: const Icon(Icons.edit),
      ),
    );
  }

  Color _getPriorityColor(String priority) {
    if (priority == 'High') return Colors.red;
    if (priority == 'Medium') return Colors.orange;
    return Colors.green;
  }
}

// --- ADD / EDIT Form Screen ---
class AddEditNoteScreen extends StatefulWidget {
  final Note? note;
  final String noteType;
  const AddEditNoteScreen({super.key, this.note, required this.noteType});

  @override
  State<AddEditNoteScreen> createState() => _AddEditNoteScreenState();
}

class _AddEditNoteScreenState extends State<AddEditNoteScreen> {
  final _globalKey = GlobalKey();
  final _titleController = TextEditingController();
  final _contentController = TextEditingController();
  final _todoController = TextEditingController();
  late PainterController _painterController;

  String _priority = 'Low';
  bool _isPinned = false;
  List<TodoItem> _todoItems = [];
  String? _imageUrl;

  @override
  void initState() {
    super.initState();
    _painterController = PainterController();
    _painterController.thickness = 5.0;
    _painterController.drawColor = Colors.black;

    if (widget.note != null) {
      _titleController.text = widget.note!.title;
      _contentController.text = widget.note!.content;
      _priority = widget.note!.priority;
      _isPinned = widget.note!.isPinned;
      _todoItems =
          widget.note!.todoItems
              ?.map((e) => TodoItem(title: e.title, isDone: e.isDone))
              .toList() ??
          [];
      _imageUrl = widget.note!.imageUrl;
      // When editing a drawing, we start with a blank canvas for simplicity.
    } else if (widget.noteType == 'image') {
      _imageUrl = 'https://picsum.photos/seed/${const Uuid().v4()}/600/400';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.note == null ? 'Draft ${widget.noteType}' : 'Editing Mode',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.check),
            onPressed: _saveNote,
            tooltip: 'Save',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Title',
                border: InputBorder.none,
              ),
            ),
            const Divider(),

            if (widget.noteType == 'text')
              TextField(
                controller: _contentController,
                maxLines: null,
                keyboardType: TextInputType.multiline,
                decoration: const InputDecoration(
                  hintText: 'Start typing...',
                  border: InputBorder.none,
                ),
              ),

            if (widget.noteType == 'todo') ...[
              ..._todoItems.asMap().entries.map((entry) {
                int idx = entry.key;
                TodoItem item = entry.value;
                return Row(
                  children: [
                    Checkbox(
                      value: item.isDone,
                      onChanged: (val) =>
                          setState(() => _todoItems[idx].isDone = val!),
                    ),
                    Expanded(
                      child: TextFormField(
                        initialValue: item.title,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                        onChanged: (val) => _todoItems[idx].title = val,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.grey),
                      onPressed: () => setState(() => _todoItems.removeAt(idx)),
                    ),
                  ],
                );
              }),
              Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: Icon(Icons.add, color: Colors.grey),
                  ),
                  Expanded(
                    child: TextField(
                      controller: _todoController,
                      decoration: const InputDecoration(
                        hintText: 'Add list item...',
                        border: InputBorder.none,
                      ),
                      onSubmitted: (val) {
                        if (val.isNotEmpty) {
                          setState(() {
                            _todoItems.add(TodoItem(title: val));
                            _todoController.clear();
                          });
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],

            if (widget.noteType == 'image' && _imageUrl != null) ...[
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  _imageUrl!,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contentController,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Add an optional caption...',
                  border: InputBorder.none,
                ),
              ),
            ],
            if (widget.noteType == 'drawing') ...[
              RepaintBoundary(
                key: _globalKey,
                child: SizedBox(
                  height: 300,
                  child: Painter(_painterController),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _contentController,
                maxLines: null,
                decoration: const InputDecoration(
                  hintText: 'Add an optional caption...',
                  border: InputBorder.none,
                ),
              ),
            ],

            const SizedBox(height: 40),
            const Text(
              'SETTINGS',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: Colors.grey,
              ),
            ),
            const SizedBox(height: 8),
            Card(
              elevation: 0,
              color: Theme.of(
                context,
              ).colorScheme.surfaceContainerHighest.withAlpha(128),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16.0,
                  vertical: 8.0,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('Priority'),
                    DropdownButton<String>(
                      value: _priority,
                      underline: const SizedBox(),
                      items: ['Low', 'Medium', 'High']
                          .map(
                            (p) => DropdownMenuItem(value: p, child: Text(p)),
                          )
                          .toList(),
                      onChanged: (val) => setState(() => _priority = val!),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _saveNote() async {
    if (_titleController.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Title cannot be empty')));
      return;
    }

    final userId = context.read<AuthProvider>().currentUser!.id;
    final noteProvider = context.read<NoteProvider>();

    String? drawingBase64;
    if (widget.noteType == 'drawing') {
      try {
        RenderRepaintBoundary boundary =
            _globalKey.currentContext!.findRenderObject()
                as RenderRepaintBoundary;
        ui.Image image = await boundary.toImage(pixelRatio: 3.0);
        ByteData? byteData = await image.toByteData(
          format: ui.ImageByteFormat.png,
        );
        Uint8List pngBytes = byteData!.buffer.asUint8List();
        drawingBase64 = base64Encode(pngBytes);
      } catch (e) {
        print("Error saving drawing: $e");
      }
    }

    if (widget.note == null) {
      noteProvider.addNote(
        Note(
          id: const Uuid().v4(),
          userId: userId,
          title: _titleController.text,
          content: _contentController.text,
          date: DateTime.now().toIso8601String(),
          priority: _priority,
          isPinned: _isPinned,
          type: widget.noteType,
          todoItems: widget.noteType == 'todo' ? _todoItems : null,
          imageUrl: _imageUrl,
          drawingBase64: drawingBase64,
        ),
      );
    } else {
      noteProvider.updateNote(
        widget.note!.copyWith(
          title: _titleController.text,
          content: _contentController.text,
          priority: _priority,
          todoItems: widget.noteType == 'todo' ? _todoItems : null,
          drawingBase64: drawingBase64,
        ),
      );
    }
    Navigator.pop(context);
  }
}

// --- Detailed Professional Profile Dashboard ---
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final theme = context.watch<ThemeProvider>();
    final noteProvider = context.watch<NoteProvider>();
    final user = auth.currentUser;

    if (user == null) return const SizedBox();

    final userNotes = noteProvider.getNotesForUser(user.id);
    final textNotesCount = userNotes.where((n) => n.type == 'text').length;
    final todoNotesCount = userNotes.where((n) => n.type == 'todo').length;
    final imageNotesCount = userNotes.where((n) => n.type == 'image').length;
    final drawingNotesCount = userNotes
        .where((n) => n.type == 'drawing')
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => _showEditProfileDialog(context, user),
            tooltip: 'Edit Profile',
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header Section
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(12),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Column(
                children: [
                  const CircleAvatar(
                    radius: 50,
                    backgroundColor: Colors.blueAccent,
                    child: Icon(Icons.person, size: 50, color: Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 26,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.occupation,
                    style: TextStyle(
                      fontSize: 16,
                      color: Theme.of(context).colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(user.email, style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 16),
                  Text(
                    user.bio,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontStyle: FontStyle.italic),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.calendar_today,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        'Joined ${user.joinDate}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Statistics Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'YOUR ACTIVITY',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildStatCard(
                        context,
                        'Text Notes',
                        textNotesCount.toString(),
                        Icons.text_snippet,
                        Colors.blue,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        context,
                        'To-Dos',
                        todoNotesCount.toString(),
                        Icons.check_box,
                        Colors.orange,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        context,
                        'Images',
                        imageNotesCount.toString(),
                        Icons.image,
                        Colors.green,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        context,
                        'Drawings',
                        drawingNotesCount.toString(),
                        Icons.brush,
                        Colors.purple,
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 32),

            // Settings Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PREFERENCES',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        SwitchListTile(
                          secondary: const Icon(Icons.dark_mode),
                          title: const Text('Dark Mode'),
                          value: theme.themeMode == ThemeMode.dark,
                          onChanged: (val) => theme.toggleTheme(),
                        ),
                        const Divider(height: 1),
                        ListTile(
                          leading: const Icon(
                            Icons.logout,
                            color: Colors.redAccent,
                          ),
                          title: const Text(
                            'Sign Out',
                            style: TextStyle(
                              color: Colors.redAccent,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            auth.logout();
                            Navigator.pop(context); // Go back to login screen
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildStatCard(
    BuildContext context,
    String title,
    String count,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(76), width: 1),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 12),
            Text(
              count,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: TextStyle(
                fontSize: 12,
                color: Theme.of(context).colorScheme.onSurface,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  void _showEditProfileDialog(BuildContext context, User user) {
    final nameCtrl = TextEditingController(text: user.name);
    final occCtrl = TextEditingController(text: user.occupation);
    final bioCtrl = TextEditingController(text: user.bio);

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Edit Profile'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameCtrl,
                decoration: const InputDecoration(labelText: 'Name'),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: occCtrl,
                decoration: const InputDecoration(
                  labelText: 'Occupation/Title',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: bioCtrl,
                decoration: const InputDecoration(labelText: 'Bio'),
                maxLines: 3,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              context.read<AuthProvider>().updateUserProfile(
                nameCtrl.text,
                occCtrl.text,
                bioCtrl.text,
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}
