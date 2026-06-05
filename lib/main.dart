import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

void main() {
  runApp(const GetFitApp());
}

class GetFitApp extends StatelessWidget {
  const GetFitApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Get Fit by ROOT',
      theme: ThemeData.dark().copyWith(
        primaryColor: const Color(0xFF1E2A3E),
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFF6C63FF),
          secondary: Color(0xFF3A86FF),
          surface: Color(0xFF121826),
          background: Color(0xFF0A0E17),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A0E17),
          elevation: 0,
          centerTitle: true,
          titleTextStyle: TextStyle(
            color: Color(0xFF6C63FF),
            fontSize: 22,
            fontWeight: FontWeight.w600,
            letterSpacing: 1.5,
          ),
        ),
      ),
      home: const GenderSelectionScreen(),
    );
  }
}

// ========== GENDER SELECTION SCREEN ==========
class GenderSelectionScreen extends StatefulWidget {
  const GenderSelectionScreen({super.key});

  @override
  State<GenderSelectionScreen> createState() => _GenderSelectionScreenState();
}

class _GenderSelectionScreenState extends State<GenderSelectionScreen> {
  String? selectedGender;

  @override
  void initState() {
    super.initState();
    _checkSavedGender();
  }

  Future<void> _checkSavedGender() async {
    final prefs = await SharedPreferences.getInstance();
    final savedGender = prefs.getString('selected_gender');
    if (savedGender != null) {
      setState(() {
        selectedGender = savedGender;
      });
      // Auto-navigate if gender already selected
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted && selectedGender != null) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => MainTabView(gender: selectedGender!),
            ),
          );
        }
      });
    }
  }

  Future<void> _saveAndContinue(String gender) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_gender', gender);
    setState(() {
      selectedGender = gender;
    });
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => MainTabView(gender: gender),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text(
                'GET FIT',
                style: TextStyle(
                  color: Color(0xFF6C63FF),
                  fontSize: 42,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 3,
                ),
              ),
              const Text(
                'by ROOT',
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 18,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 60),
              const Text(
                'Select Your Gender',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildGenderCard(
                    'MALE',
                    Icons.fitness_center,
                    () => _saveAndContinue('male'),
                  ),
                  const SizedBox(width: 30),
                  _buildGenderCard(
                    'FEMALE',
                    Icons.self_improvement,
                    () => _saveAndContinue('female'),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              if (selectedGender != null)
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenderCard(String title, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        height: 140,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF121826), Color(0xFF1A1F2E)],
          ),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: const Color(0xFF6C63FF).withOpacity(0.3),
            width: 2,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: const Color(0xFF6C63FF)),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}// ========== MAIN TAB VIEW WITH GENDER SUPPORT ==========
class MainTabView extends StatefulWidget {
  final String gender;
  const MainTabView({super.key, required this.gender});

  @override
  State<MainTabView> createState() => _MainTabViewState();
}

class _MainTabViewState extends State<MainTabView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late String currentGender;

  @override
  void initState() {
    super.initState();
    currentGender = widget.gender;
    _tabController = TabController(length: 3, vsync: this);
  }

  Future<void> _changeGender() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('selected_gender');
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const GenderSelectionScreen()),
      );
    }
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      appBar: AppBar(
        title: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              currentGender.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFF6C63FF),
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 8),
            const Text(
              'GET FIT',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.swap_horiz, color: Color(0xFF6C63FF)),
            onPressed: _changeGender,
            tooltip: 'Change Gender',
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            margin: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF121826),
              borderRadius: BorderRadius.circular(16),
            ),
            child: TabBar(
              controller: _tabController,
              indicator: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF3A86FF)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              indicatorSize: TabBarIndicatorSize.tab,
              dividerColor: Colors.transparent,
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white54,
              labelStyle: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
              tabs: const [
                Tab(text: 'WORKOUT'),
                Tab(text: 'COMBAT'),
                Tab(text: 'PROGRESS'),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: [
                WorkoutPage(gender: currentGender),
                CombatPage(gender: currentGender),
                ProgressPage(gender: currentGender),
              ],
            ),
          ),
        ],
      ),
    );
  }
}// ========== WORKOUT PAGE (SUPPORTS BOTH GENDERS) ==========
class WorkoutPage extends StatefulWidget {
  final String gender;
  const WorkoutPage({super.key, required this.gender});

  @override
  State<WorkoutPage> createState() => _WorkoutPageState();
}

class _WorkoutPageState extends State<WorkoutPage> {
  List<Map<String, dynamic>> routine = [];
  bool isLoading = true;
  String? selectedDate;

  // MALE WORKOUT ROUTINE
  final List<Map<String, dynamic>> maleRoutine = [
    {
      "day": "DAY 1 — PULL",
      "subtitle": "Back + Biceps",
      "exercises": [
        {"name": "Pull-ups", "sets": "4 × max", "done": false},
        {"name": "Bent-over barbell rows", "sets": "4 × 10–15", "done": false},
        {"name": "Single-arm rows", "sets": "3 × 12 each side", "done": false},
        {"name": "Barbell curls", "sets": "4 × 10–12", "done": false},
        {"name": "Reverse curls (forearms)", "sets": "3 × 12–15", "done": false},
      ]
    },
    {
      "day": "DAY 2 — PUSH",
      "subtitle": "Chest + Shoulders + Triceps",
      "exercises": [
        {"name": "Decline push-ups", "sets": "4 × 12–15", "done": false},
        {"name": "Diamond push-ups", "sets": "3 × 10–12", "done": false},
        {"name": "Pike push-ups", "sets": "4 × 8–12", "done": false},
        {"name": "Plate shoulder raises", "sets": "3 × 12–15", "done": false},
        {"name": "Sphinx push-ups", "sets": "3 × 10–12", "done": false},
      ]
    },
    {
      "day": "DAY 3 — REST",
      "subtitle": "Eat and recover",
      "isRestDay": true,
      "exercises": [{"name": "Recovery Day", "sets": "Active rest", "done": true}]
    },
    {
      "day": "DAY 4 — LEGS + CORE",
      "subtitle": "Lower body + Core strength",
      "exercises": [
        {"name": "Barbell squats", "sets": "5 × 12–15", "done": false},
        {"name": "Bulgarian split squats", "sets": "3 × 10 each leg", "done": false},
        {"name": "Glute bridge", "sets": "4 × 15", "done": false},
        {"name": "Bicycle crunch", "sets": "20 reps", "done": false},
        {"name": "Russian twist", "sets": "30 reps", "done": false},
        {"name": "V-ups", "sets": "15 reps", "done": false},
        {"name": "Plank", "sets": "45 sec", "done": false},
      ]
    },
    {
      "day": "DAY 5 — UPPER BODY",
      "subtitle": "Full upper focus",
      "exercises": [
        {"name": "Pull-ups", "sets": "4 × max", "done": false},
        {"name": "Bent-over rows", "sets": "4 × 12", "done": false},
        {"name": "Incline push-ups", "sets": "3 × 15", "done": false},
        {"name": "Barbell curls", "sets": "3 × 12", "done": false},
        {"name": "Diamond push-ups", "sets": "3 × 12", "done": false},
        {"name": "Barbell shrugs", "sets": "3 × 15", "done": false},
      ]
    },
    {
      "day": "DAY 6 — REST",
      "subtitle": "Recovery",
      "isRestDay": true,
      "exercises": [{"name": "Active Recovery", "sets": "Stretch and rest", "done": true}]
    },
    {
      "day": "DAY 7 — POSTURE + MOBILITY",
      "subtitle": "20-25 min session",
      "exercises": [
        {"name": "Chin Tucks", "sets": "3×10 (hold 3-5 sec)", "done": false},
        {"name": "Wall Angels", "sets": "3×10", "done": false},
        {"name": "Doorway Chest Stretch", "sets": "3×30 sec", "done": false},
        {"name": "Cat-Cow Stretch", "sets": "3×10", "done": false},
        {"name": "Cobra Stretch", "sets": "3×30 sec", "done": false},
        {"name": "Plank", "sets": "3×30-60 sec", "done": false},
        {"name": "Dead Hang", "sets": "3×20-40 sec", "done": false},
      ]
    },
  ];

  // FEMALE WORKOUT ROUTINE
  final List<Map<String, dynamic>> femaleRoutine = [
    {
      "day": "DAY 1 — GLUTES & LEGS",
      "subtitle": "Foundation Strength",
      "exercises": [
        {"name": "Squats", "sets": "4 × 15", "done": false},
        {"name": "Glute Bridges", "sets": "4 × 20", "done": false},
        {"name": "Reverse Lunges", "sets": "3 × 12 each leg", "done": false},
        {"name": "Wall Sit", "sets": "3 × 45 sec", "done": false},
        {"name": "Calf Raises", "sets": "3 × 20", "done": false},
        {"name": "Plank", "sets": "3 × 30 sec", "done": false},
      ]
    },
    {
      "day": "DAY 2 — UPPER BODY + CORE",
      "subtitle": "Tone + stability",
      "exercises": [
        {"name": "Knee Push-ups", "sets": "4 × 10", "done": false},
        {"name": "Incline Push-ups", "sets": "3 × 10", "done": false},
        {"name": "Arm Circles", "sets": "3 × 20", "done": false},
        {"name": "Plank Shoulder Taps", "sets": "3 × 20", "done": false},
        {"name": "Superman Hold", "sets": "3 × 20 sec", "done": false},
        {"name": "Leg Raises", "sets": "3 × 12", "done": false},
      ]
    },
    {
      "day": "DAY 3 — GLUTES BURN + BALANCE",
      "subtitle": "Shape + control",
      "exercises": [
        {"name": "Donkey Kicks", "sets": "3 × 15 each leg", "done": false},
        {"name": "Fire Hydrants", "sets": "3 × 15 each leg", "done": false},
        {"name": "Bulgarian Split Squat", "sets": "3 × 10 each leg", "done": false},
        {"name": "Step-ups", "sets": "3 × 12", "done": false},
        {"name": "Bicycle Crunch", "sets": "3 × 20", "done": false},
      ]
    },
    {
      "day": "DAY 4 — ACTIVE RECOVERY",
      "subtitle": "Mobility + posture",
      "isRestDay": true,
      "exercises": [
        {"name": "Forward Fold", "sets": "30 sec", "done": false},
        {"name": "Hip Flexor Stretch", "sets": "30 sec each side", "done": false},
        {"name": "Cat-Cow Stretch", "sets": "10 reps", "done": false},
        {"name": "Child's Pose", "sets": "1 min", "done": false},
        {"name": "Shoulder Stretch", "sets": "30 sec", "done": false},
      ]
    },
    {
      "day": "DAY 5 — LOWER BODY STRENGTH",
      "subtitle": "Power",
      "exercises": [
        {"name": "Jump Squats", "sets": "3 × 10", "done": false},
        {"name": "Walking Lunges", "sets": "3 × 12 each leg", "done": false},
        {"name": "Single-Leg Glute Bridge", "sets": "3 × 12 each", "done": false},
        {"name": "Wall Sit", "sets": "3 × 1 min", "done": false},
        {"name": "Russian Twists", "sets": "3 × 20", "done": false},
      ]
    },
    {
      "day": "DAY 6 — FULL BODY + CORE",
      "subtitle": "Conditioning",
      "exercises": [
        {"name": "Burpees", "sets": "3 × 10", "done": false},
        {"name": "Mountain Climbers", "sets": "3 × 30 sec", "done": false},
        {"name": "Plank", "sets": "3 × 40 sec", "done": false},
        {"name": "Squats", "sets": "3 × 15", "done": false},
        {"name": "Push-ups", "sets": "3 × 10", "done": false},
      ]
    },
    {
      "day": "DAY 7 — RECOVERY + LIGHT MOVEMENT",
      "subtitle": "Reset",
      "isRestDay": true,
      "exercises": [
        {"name": "Light Yoga Flow", "sets": "10-15 min", "done": false},
        {"name": "Deep Stretching", "sets": "Full body", "done": false},
      ]
    },
  ];

  @override
  void initState() {
    super.initState();
    _setTodayDate();
    _loadWorkoutData();
  }

  void _setTodayDate() {
    final now = DateTime.now();
    selectedDate = "${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}";
  }

  Future<void> _loadWorkoutData() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${widget.gender}_workout_data_$selectedDate';
    final savedData = prefs.getString(key);
    
    if (savedData != null) {
      List<dynamic> decoded = jsonDecode(savedData);
      setState(() {
        routine = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
        isLoading = false;
      });
    } else {
      setState(() {
        routine = widget.gender == 'male' 
            ? List<Map<String, dynamic>>.from(maleRoutine)
            : List<Map<String, dynamic>>.from(femaleRoutine);
        isLoading = false;
      });
      _saveWorkoutData();
    }
  }

  Future<void> _saveWorkoutData() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${widget.gender}_workout_data_$selectedDate';
    final encoded = jsonEncode(routine);
    await prefs.setString(key, encoded);
  }

  double getProgress(Map day) {
    if (day["isRestDay"] == true) return 1.0;
    final list = day["exercises"] as List;
    if (list.isEmpty) return 0.0;
    final done = list.where((e) => e["done"] == true).length;
    return done / list.length;
  }

  void toggle(int dayIndex, int exIndex) {
    setState(() {
      routine[dayIndex]["exercises"][exIndex]["done"] =
          !routine[dayIndex]["exercises"][exIndex]["done"];
    });
    _saveWorkoutData();
  }

  int getTotalProgress() {
    int total = 0, completed = 0;
    for (var day in routine) {
      if (day["isRestDay"] != true) {
        for (var ex in day["exercises"]) {
          total++;
          if (ex["done"] == true) completed++;
        }
      }
    }
    return total == 0 ? 0 : ((completed / total) * 100).toInt();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                selectedDate ?? 'Today',
                style: const TextStyle(color: Colors.white54, fontSize: 13),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF6C63FF), Color(0xFF3A86FF)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '${getTotalProgress()}%',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: routine.length,
            itemBuilder: (context, i) {
              final day = routine[i];
              final progress = getProgress(day);
              final isRestDay = day["isRestDay"] == true;

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: const Color(0xFF121826),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isRestDay ? Colors.grey.withOpacity(0.2) : const Color(0xFF6C63FF).withOpacity(0.15),
                  ),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF6C63FF), Color(0xFF3A86FF)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Center(
                        child: Text('${i + 1}', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                      ),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(day["day"], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Text(day["subtitle"] ?? '', style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 60,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Colors.grey.shade800,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.expand_more, color: Colors.white54),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            ...List.generate(day["exercises"].length, (j) {
                              final ex = day["exercises"][j];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: ex["done"] ? const Color(0xFF6C63FF).withOpacity(0.1) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: ex["done"] ? const Color(0xFF6C63FF) : Colors.white.withOpacity(0.08),
                                  ),
                                ),
                                child: CheckboxListTile(
                                  value: ex["done"],
                                  onChanged: isRestDay ? null : (_) => toggle(i, j),
                                  activeColor: const Color(0xFF6C63FF),
                                  checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  title: Text(
                                    ex["name"],
                                    style: TextStyle(
                                      color: ex["done"] ? const Color(0xFF6C63FF) : Colors.white,
                                    ),
                                  ),
                                  subtitle: Text(ex["sets"], style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                ),
                              );
                            }),
                            if (isRestDay)
                              const Padding(
                                padding: EdgeInsets.only(top: 8),
                                child: Text(
                                  'Take time to recover and fuel your body',
                                  style: TextStyle(color: Colors.white38, fontSize: 12, fontStyle: FontStyle.italic),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}// ========== COMBAT PAGE (SUPPORTS BOTH GENDERS) ==========
class CombatPage extends StatefulWidget {
  final String gender;
  const CombatPage({super.key, required this.gender});

  @override
  State<CombatPage> createState() => _CombatPageState();
}

class _CombatPageState extends State<CombatPage> {
  List<Map<String, dynamic>> combatSessions = [];
  bool isLoading = true;

  // MALE COMBAT SESSIONS
  final List<Map<String, dynamic>> maleCombatSessions = [
    {
      "title": "BASIC STRIKING",
      "subtitle": "Fundamentals of striking",
      "duration": "15 min",
      "exercises": [
        {"name": "Jab-Cross Combination", "reps": "3 × 20", "done": false},
        {"name": "Hook-Uppercut Drills", "reps": "3 × 15 each", "done": false},
        {"name": "Footwork Shadow Boxing", "reps": "4 × 1 min", "done": false},
        {"name": "Heavy Bag Work", "reps": "3 × 2 min", "done": false},
      ]
    },
    {
      "title": "DEFENSE DRILLS",
      "subtitle": "Blocking and evading",
      "duration": "20 min",
      "exercises": [
        {"name": "Head Movement Drills", "reps": "3 × 20", "done": false},
        {"name": "Parry & Counter", "reps": "3 × 15 each side", "done": false},
        {"name": "Slip & Roll", "reps": "4 × 1 min", "done": false},
        {"name": "Clinch Defense", "reps": "3 × 30 sec", "done": false},
      ]
    },
    {
      "title": "GROUND DEFENSE",
      "subtitle": "Essential self-defense on ground",
      "duration": "20 min",
      "exercises": [
        {"name": "Shrimp Escape", "reps": "3 × 10 each side", "done": false},
        {"name": "Technical Stand-up", "reps": "3 × 10", "done": false},
        {"name": "Guard Retention", "reps": "3 × 1 min", "done": false},
        {"name": "Trap & Roll", "reps": "3 × 5", "done": false},
      ]
    },
    {
      "title": "REAL-WORLD SCENARIOS",
      "subtitle": "Practical self-defense",
      "duration": "25 min",
      "exercises": [
        {"name": "Wrist Grab Escape", "reps": "3 × 10 each", "done": false},
        {"name": "Choke Defense", "reps": "3 × 8", "done": false},
        {"name": "Bear Hug Escape", "reps": "3 × 6", "done": false},
        {"name": "Multiple Attacker Awareness", "reps": "3 × 1 min", "done": false},
      ]
    },
    {
      "title": "CONDITIONING",
      "subtitle": "Fight-specific endurance",
      "duration": "15 min",
      "exercises": [
        {"name": "Burpee Sprawl", "reps": "3 × 15", "done": false},
        {"name": "Shadow Boxing with Weights", "reps": "3 × 1 min", "done": false},
        {"name": "Explosive Push-ups", "reps": "3 × 12", "done": false},
        {"name": "Skipping Rope", "reps": "4 × 45 sec", "done": false},
      ]
    },
  ];

  // FEMALE COMBAT SESSIONS
  final List<Map<String, dynamic>> femaleCombatSessions = [
    {
      "title": "ESCAPES & RELEASES",
      "subtitle": "Break free from grabs",
      "duration": "15 min",
      "exercises": [
        {"name": "Wrist Grab Escape", "reps": "3 × 10 each side", "done": false},
        {"name": "Hair Grab Defense", "reps": "3 × 8 each", "done": false},
        {"name": "Clothing Grab Escape", "reps": "3 × 10", "done": false},
        {"name": "Collar Grab Defense", "reps": "3 × 8", "done": false},
      ]
    },
    {
      "title": "STRIKING FUNDAMENTALS",
      "subtitle": "Effective striking for self-defense",
      "duration": "20 min",
      "exercises": [
        {"name": "Palm Strike", "reps": "3 × 20", "done": false},
        {"name": "Knee Strike (Groin)", "reps": "3 × 15 each leg", "done": false},
        {"name": "Elbow Strike", "reps": "3 × 12 each arm", "done": false},
        {"name": "Heel Palm Strike", "reps": "3 × 15", "done": false},
      ]
    },
    {
      "title": "GROUND DEFENSE",
      "subtitle": "Survive and escape from ground",
      "duration": "20 min",
      "exercises": [
        {"name": "Leg Kicks to Create Distance", "reps": "3 × 15", "done": false},
        {"name": "Head Protection Roll", "reps": "3 × 10", "done": false},
        {"name": "Technical Stand-up", "reps": "3 × 10", "done": false},
        {"name": "Shrimp Escape", "reps": "3 × 8 each side", "done": false},
      ]
    },
    {
      "title": "SITUATIONAL AWARENESS",
      "subtitle": "Prevention is the best defense",
      "duration": "15 min",
      "exercises": [
        {"name": "Scanning Surroundings Drill", "reps": "4 × 30 sec", "done": false},
        {"name": "Exit Identification Practice", "reps": "3 × 1 min", "done": false},
        {"name": "Distance Management", "reps": "3 × 1 min", "done": false},
        {"name": "Verbal Boundary Setting", "reps": "3 × scenarios", "done": false},
      ]
    },
    {
      "title": "COMPLETE DEFENSE FLOW",
      "subtitle": "Awareness → Escape → Strike → Run",
      "duration": "25 min",
      "exercises": [
        {"name": "Scenario 1: Wrist Grab Flow", "reps": "3 × complete sequence", "done": false},
        {"name": "Scenario 2: Hair Grab Flow", "reps": "3 × complete sequence", "done": false},
        {"name": "Scenario 3: Ground Defense Flow", "reps": "3 × complete sequence", "done": false},
        {"name": "Confidence Drills", "reps": "3 × 1 min", "done": false},
      ]
    },
  ];

  @override
  void initState() {
    super.initState();
    _loadCombatData();
  }

  Future<void> _loadCombatData() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${widget.gender}_combat_data';
    final savedData = prefs.getString(key);
    
    if (savedData != null) {
      List<dynamic> decoded = jsonDecode(savedData);
      setState(() {
        combatSessions = decoded.map((e) => Map<String, dynamic>.from(e)).toList();
        isLoading = false;
      });
    } else {
      setState(() {
        combatSessions = widget.gender == 'male'
            ? List<Map<String, dynamic>>.from(maleCombatSessions)
            : List<Map<String, dynamic>>.from(femaleCombatSessions);
        isLoading = false;
      });
      _saveCombatData();
    }
  }

  Future<void> _saveCombatData() async {
    final prefs = await SharedPreferences.getInstance();
    final key = '${widget.gender}_combat_data';
    final encoded = jsonEncode(combatSessions);
    await prefs.setString(key, encoded);
  }

  double getProgress(Map session) {
    final list = session["exercises"] as List;
    if (list.isEmpty) return 0.0;
    final done = list.where((e) => e["done"] == true).length;
    return done / list.length;
  }

  void toggle(int sessionIndex, int exIndex) {
    setState(() {
      combatSessions[sessionIndex]["exercises"][exIndex]["done"] =
          !combatSessions[sessionIndex]["exercises"][exIndex]["done"];
    });
    _saveCombatData();
  }

  int getTotalCombatProgress() {
    int total = 0, completed = 0;
    for (var session in combatSessions) {
      for (var ex in session["exercises"]) {
        total++;
        if (ex["done"] == true) completed++;
      }
    }
    return total == 0 ? 0 : ((completed / total) * 100).toInt();
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
        ),
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                widget.gender == 'male' ? 'MALE COMBAT' : 'FEMALE SELF-DEFENSE',
                style: const TextStyle(color: Colors.white54, fontSize: 12, letterSpacing: 1),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFFFF4757), Color(0xFFFF6B6B)],
                  ),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: Text(
                  '${getTotalCombatProgress()}%',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            itemCount: combatSessions.length,
            itemBuilder: (context, i) {
              final session = combatSessions[i];
              final progress = getProgress(session);

              return Container(
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0xFF121826), Color(0xFF0F1119)],
                  ),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFFF4757).withOpacity(0.2)),
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                  child: ExpansionTile(
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFFF4757), Color(0xFFFF6B6B)],
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Icon(Icons.shield, color: Colors.white, size: 20),
                      ),
                    ),
                    title: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(session["title"], style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                        Text(session["subtitle"], style: TextStyle(color: Colors.white54, fontSize: 12)),
                      ],
                    ),
                    subtitle: Text(
                      session["duration"],
                      style: const TextStyle(color: Color(0xFFFF4757), fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SizedBox(
                          width: 60,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: progress,
                              backgroundColor: Colors.grey.shade800,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFFFF4757)),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Icon(Icons.expand_more, color: Colors.white54),
                      ],
                    ),
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            ...List.generate(session["exercises"].length, (j) {
                              final ex = session["exercises"][j];
                              return Container(
                                margin: const EdgeInsets.only(bottom: 8),
                                decoration: BoxDecoration(
                                  color: ex["done"] ? const Color(0xFFFF4757).withOpacity(0.1) : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: ex["done"] ? const Color(0xFFFF4757) : Colors.white.withOpacity(0.08),
                                  ),
                                ),
                                child: CheckboxListTile(
                                  value: ex["done"],
                                  onChanged: (_) => toggle(i, j),
                                  activeColor: const Color(0xFFFF4757),
                                  checkboxShape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                                  title: Text(
                                    ex["name"],
                                    style: TextStyle(
                                      color: ex["done"] ? const Color(0xFFFF4757) : Colors.white,
                                    ),
                                  ),
                                  subtitle: Text(ex["reps"], style: const TextStyle(color: Colors.white54, fontSize: 12)),
                                ),
                              );
                            }),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}// ========== PROGRESS PAGE (SUPPORTS BOTH GENDERS) ==========
class ProgressPage extends StatefulWidget {
  final String gender;
  const ProgressPage({super.key, required this.gender});

  @override
  State<ProgressPage> createState() => _ProgressPageState();
}

class _ProgressPageState extends State<ProgressPage> {
  Map<String, dynamic>? stats;
  List<Map<String, dynamic>> history = [];

  @override
  void initState() {
    super.initState();
    _loadAllProgress();
  }

  Future<void> _loadAllProgress() async {
    final prefs = await SharedPreferences.getInstance();
    final allKeys = prefs.getKeys();
    final workoutDataList = <Map<String, dynamic>>[];
    
    for (var key in allKeys) {
      if (key.startsWith('${widget.gender}_workout_data_')) {
        final date = key.replaceFirst('${widget.gender}_workout_data_', '');
        final data = prefs.getString(key);
        if (data != null) {
          final routine = jsonDecode(data) as List;
          int total = 0, completed = 0;
          for (var day in routine) {
            if (day["isRestDay"] != true) {
              for (var ex in day["exercises"]) {
                total++;
                if (ex["done"] == true) completed++;
              }
            }
          }
          final percent = total == 0 ? 0 : ((completed / total) * 100).toInt();
          workoutDataList.add({
            'date': date,
            'percent': percent,
            'completed': completed,
            'total': total,
          });
        }
      }
    }
    
    workoutDataList.sort((a, b) => b['date'].compareTo(a['date']));
    
    final combatKey = '${widget.gender}_combat_data';
    final combatData = prefs.getString(combatKey);
    int combatTotal = 0, combatCompleted = 0;
    if (combatData != null) {
      final sessions = jsonDecode(combatData) as List;
      for (var session in sessions) {
        for (var ex in session["exercises"]) {
          combatTotal++;
          if (ex["done"] == true) combatCompleted++;
        }
      }
    }
    
    setState(() {
      history = workoutDataList;
      stats = {
        'totalWorkouts': history.length,
        'avgProgress': history.isEmpty ? 0 : history.map((e) => e['percent'] as int).reduce((a, b) => a + b) ~/ history.length,
        'bestDay': history.isEmpty ? 0 : history.map((e) => e['percent'] as int).reduce((a, b) => a > b ? a : b),
        'combatProgress': combatTotal == 0 ? 0 : ((combatCompleted / combatTotal) * 100).toInt(),
        'combatCompleted': combatCompleted,
        'combatTotal': combatTotal,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    if (stats == null) {
      return const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
        ),
      );
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF6C63FF), Color(0xFF3A86FF)],
              ),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                Text(
                  widget.gender.toUpperCase(),
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 14,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatColumn('DAYS', '${stats!['totalWorkouts']}'),
                    _buildStatColumn('AVG', '${stats!['avgProgress']}%'),
                    _buildStatColumn('BEST', '${stats!['bestDay']}%'),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF121826),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFF4757), Color(0xFFFF6B6B)],
                    ),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Center(
                    child: Icon(Icons.shield, color: Colors.white, size: 24),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.gender == 'male' ? 'COMBAT READINESS' : 'SELF-DEFENSE PROGRESS',
                        style: const TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          letterSpacing: 1,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${stats!['combatCompleted']}/${stats!['combatTotal']} Completed',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFF4757).withOpacity(0.2),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Text(
                    '${stats!['combatProgress']}%',
                    style: const TextStyle(
                      color: Color(0xFFFF4757),
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: const Color(0xFF121826),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RECENT ACTIVITY',
                  style: TextStyle(
                    color: Colors.white54,
                    fontSize: 12,
                    letterSpacing: 1,
                  ),
                ),
                const SizedBox(height: 16),
                if (history.isEmpty)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(32),
                      child: Text(
                        'No workout history yet.\nStart your first workout!',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white38),
                      ),
                    ),
                  )
                else
                  ...history.take(7).map((day) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Text(
                          day['date'].split('-').skip(1).join('/'),
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: LinearProgressIndicator(
                              value: day['percent'] / 100,
                              backgroundColor: Colors.grey.shade800,
                              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF6C63FF)),
                              minHeight: 6,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Text(
                          '${day['percent']}%',
                          style: const TextStyle(
                            color: Color(0xFF6C63FF),
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  )),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatColumn(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            letterSpacing: 1,
          ),
        ),
      ],
    );
  }
}
