// virtual_beats_app/pubspec.yaml
// This section describes the Flutter project and its dependencies.
// To run this code, you'll need to create a Flutter project and replace its
// pubspec.yaml and lib/main.dart with the content provided here.
/*
name: virtual_beats_app
description: A comprehensive and enhanced health monitoring app with simulated data and features (No Firebase).
publish_to: 'none' # Remove this line if you wish to publish to pub.dev

version: 1.0.0+3

environment:
  sdk: '>=3.0.0 <4.0.0'

dependencies:
  flutter:
    sdk: flutter
  
  # UI/UX & Styling
  google_fonts: ^6.1.0 # For custom typography (Inter)
  cupertino_icons: ^1.0.2 # Default Flutter icons

  # Charts
  fl_chart: ^0.65.0 # For line graphs

  # Emergency & Location
  url_launcher: ^6.2.2 # For making simulated phone calls
  flutter_map: ^6.1.0 # For OpenStreetMap integration
  latlong2: ^0.9.0 # For map coordinates

  # File Handling
  file_picker: ^6.1.1 # For medical report upload (simulated)

  # Permissions (Conceptual for BLE/Location)
  permission_handler: ^11.1.0 # For requesting permissions

dev_dependencies:
  flutter_test:
    sdk: flutter
  flutter_lints: ^3.0.1

flutter:
  uses-material-design: true
  assets:
    # IMPORTANT: Ensure these image paths are correct and the files exist!
    - assets/images/placeholder.png 
    - assets/images/banner_dashboard.png
    - assets/images/profile_banner.png

  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Regular.ttf
        - asset: assets/fonts/Inter-Medium.ttf
          weight: 500
        - asset: assets/fonts/Inter-SemiBold.ttf
          weight: 600
        - asset: assets/fonts/Inter-Bold.ttf
          weight: 700
*/

// virtual_beats_app/lib/main.dart
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:file_picker/file_picker.dart';
import 'package:permission_handler/permission_handler.dart'; // For permissions
import 'dart:async'; // For Timer
import 'dart:math';

// --- Global Simulated Authentication State & User Profile ---
// This class manages the app's 'authentication' state and 'user profile' in memory.
// It uses ChangeNotifier to notify widgets when its state changes.
class SimulatedAuthService extends ChangeNotifier {
  bool _isAuthenticated = false;
  Map<String, dynamic>? _userProfile; // In-memory profile data

  bool get isAuthenticated => _isAuthenticated;
  Map<String, dynamic>? get userProfile => _userProfile;
  String? get currentUserId => _userProfile != null
      ? 'simulated_user_id_${_userProfile!["email"].hashCode}'
      : null;

  // Constructor to set an initial authenticated state for demo purposes
  SimulatedAuthService() {
    // Optionally, start as authenticated for quicker testing of main app flow
    // For a real app, this would be based on stored tokens/sessions.
    _isAuthenticated = false; // Start unauthenticated for onboarding flow
  }

  // Simulates user sign-in
  Future<void> signIn(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    if (email.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true;
      _userProfile = {
        'email': email,
        'name': email.split('@')[0], // Derive name from email for simplicity
        'createdAt': DateTime.now().toIso8601String(),
        'uid': 'simulated_user_id_${email.hashCode}',
        'gender': 'Not set',
        'age': 'Not set',
        'height': 'Not set',
        'weight': 'Not set',
        'activityLevel': 'Not set',
        'healthConditions': 'None',
        'emergencyContacts': [],
      };
      notifyListeners(); // Update widgets listening to this service
    } else {
      throw Exception(
          'Invalid credentials provided. Please enter any email/password.');
    }
  }

  // Simulates user registration
  Future<void> signUp(String email, String password) async {
    await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
    if (email.isNotEmpty && password.isNotEmpty) {
      _isAuthenticated = true;
      _userProfile = {
        'email': email,
        'name': email.split('@')[0],
        'createdAt': DateTime.now().toIso8601String(),
        'uid': 'simulated_user_id_${email.hashCode}',
        'gender': 'Not set',
        'age': 'Not set',
        'height': 'Not set',
        'weight': 'Not set',
        'activityLevel': 'Not set',
        'healthConditions': 'None',
        'emergencyContacts': [],
      };
      notifyListeners();
    } else {
      throw Exception(
          'Failed to sign up with provided details. Please enter any email/password.');
    }
  }

  // Simulates user logout
  Future<void> signOut() async {
    await Future.delayed(const Duration(milliseconds: 500));
    _isAuthenticated = false;
    _userProfile = null;
    notifyListeners();
  }

  // Updates the simulated user profile
  void updateProfile(
      {String? name,
      String? gender,
      String? age,
      String? height,
      String? weight,
      String? activityLevel,
      String? healthConditions}) {
    if (_userProfile != null) {
      _userProfile!['name'] = name ?? _userProfile!['name'];
      _userProfile!['gender'] = gender ?? _userProfile!['gender'];
      _userProfile!['age'] = age ?? _userProfile!['age'];
      _userProfile!['height'] = height ?? _userProfile!['height'];
      _userProfile!['weight'] = weight ?? _userProfile!['weight'];
      _userProfile!['activityLevel'] =
          activityLevel ?? _userProfile!['activityLevel'];
      _userProfile!['healthConditions'] =
          healthConditions ?? _userProfile!['healthConditions'];
      notifyListeners();
    }
  }
}

final SimulatedAuthService simulatedAuthService = SimulatedAuthService();

// --- App Color Palette ---
// Centralized color definitions for consistency.
class AppColors {
  static const Color primaryDark =
      Color(0xFF1E1E2E); // Darker blue/purple-ish background
  static const Color secondaryDark =
      Color(0xFF28283B); // Slightly lighter for cards
  static const Color accentPurple =
      Color(0xFF8A2BE2); // Brighter purple (main accent)
  static const Color lightPurple =
      Color(0xFFB064EC); // Lighter purple for titles/highlights
  static const Color tealAccent =
      Color(0xFF00CBA7); // Brighter teal for active elements
  static const Color redAccent =
      Color(0xFFE53935); // Stronger red for warnings/critical
  static const Color blueAccent = Color(0xFF2196F3); // Clearer blue
  static const Color greenAccent =
      Color(0xFF4CAF50); // Fresh green for positive states
  static const Color orangeAccent =
      Color(0xFFFF9800); // Clear orange for alerts
  static const Color textLight =
      Color(0xFFE0E0E0); // Light gray for general text
  static const Color textMuted =
      Color(0xFFB0B0B0); // Muted gray for secondary text
  static const Color borderDark = Color(0xFF3A3A4D); // Dark border for elements

  static const Color notificationAlert = Color(0xFFEF4444);
  static const Color notificationReminder = Color(0xFFFACC15);
  static const Color notificationReport = Color(0xFF3B82F6);
  static const Color notificationActivity = Color(0xFF10B981);
  static const Color notificationInfo = Color(0xFF6D28D9);
}

// --- Utility Functions ---
// Provides helper methods for generating simulated data and other common tasks.
class AppUtils {
  // Generates simulated data points for charts with some random variation.
  static List<FlSpot> generateSimulatedChartData(
      int count, double min, double max) {
    List<FlSpot> data = [];
    for (int i = 0; i < count; i++) {
      // More dynamic sine wave-like data generation for better visualization
      double value =
          min + (max - min) * (0.5 + 0.4 * sin(0.5 + 0.5 * (i / (count - 1))));
      value = value +
          (0.1 * (max - min)) * (0.5 - (i % 7) / 6); // Add some random noise
      data.add(FlSpot(i.toDouble(), value.clamp(min, max)));
    }
    return data;
  }

  // Generates a single simulated vital value that changes over time.
  static double generateCurrentVital(double min, double max) {
    return min + (max - min) * (0.5 + 0.4 * sin(DateTime.now().second * 0.1));
  }
}

// --- Custom Dialogs ---
// A reusable widget for showing custom, branded dialogs instead of native alerts.
Future<void> showCustomDialog({
  required BuildContext context,
  required String title,
  required String message,
  bool showCancel = false,
  VoidCallback? onConfirm,
  VoidCallback? onCancel,
}) async {
  return showDialog<void>(
    context: context,
    barrierDismissible: false, // User must tap a button to close
    builder: (BuildContext dialogContext) {
      return Dialog(
        backgroundColor: AppColors.secondaryDark,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16.0),
          side: const BorderSide(color: AppColors.borderDark),
        ),
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(
                title,
                style: GoogleFonts.inter(
                  color: AppColors.lightPurple,
                  fontSize: 20.0,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16.0),
              Text(
                message,
                textAlign: TextAlign.center,
                style: GoogleFonts.inter(
                  color: AppColors.textLight,
                  fontSize: 16.0,
                ),
              ),
              const SizedBox(height: 24.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: <Widget>[
                  if (showCancel)
                    TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0),
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 10),
                      ),
                      onPressed: () {
                        Navigator.of(dialogContext).pop();
                        onCancel?.call();
                      },
                      child: Text(
                        'Cancel',
                        style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  const SizedBox(width: 12.0),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.accentPurple,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10.0),
                      ),
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 12),
                      elevation: 8,
                      shadowColor: AppColors.accentPurple.withOpacity(0.5),
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext).pop();
                      onConfirm?.call();
                    },
                    child: Text(
                      'OK',
                      style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

// --- Main App Entry Point ---
void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const VirtualBeatsApp());
}

// --- Root Application Widget ---
class VirtualBeatsApp extends StatefulWidget {
  const VirtualBeatsApp({super.key});

  @override
  State<VirtualBeatsApp> createState() => _VirtualBeatsAppState();
}

class _VirtualBeatsAppState extends State<VirtualBeatsApp> {
  late VoidCallback _authListener;

  @override
  void initState() {
    super.initState();
    _authListener = () => setState(() {}); // Rebuild UI when auth state changes
    simulatedAuthService.addListener(_authListener);
  }

  @override
  void dispose() {
    simulatedAuthService.removeListener(_authListener);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VirtualBeats',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: AppColors.accentPurple,
        scaffoldBackgroundColor: AppColors.primaryDark,
        cardColor: AppColors.secondaryDark,
        appBarTheme: AppBarTheme(
          backgroundColor: AppColors.primaryDark,
          elevation: 0,
          titleTextStyle: GoogleFonts.inter(
            color: AppColors.lightPurple,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          iconTheme: const IconThemeData(color: AppColors.textLight),
        ),
        textTheme: GoogleFonts.interTextTheme(
          Theme.of(context).textTheme.apply(
                bodyColor: AppColors.textLight,
                displayColor: AppColors.textLight,
              ),
        ),
        buttonTheme: const ButtonThemeData(
          buttonColor: AppColors.accentPurple,
          textTheme: ButtonTextTheme.primary,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.accentPurple,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
            textStyle: GoogleFonts.inter(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
            elevation: 8,
          ),
        ),
        textButtonTheme: TextButtonThemeData(
          style: TextButton.styleFrom(
            foregroundColor: AppColors.tealAccent,
            textStyle: GoogleFonts.inter(
              fontWeight: FontWeight.w600,
              fontSize: 15,
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: AppColors.borderDark.withOpacity(0.4),
          labelStyle: GoogleFonts.inter(color: AppColors.textMuted),
          hintStyle: GoogleFonts.inter(color: AppColors.textMuted),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide:
                const BorderSide(color: AppColors.borderDark, width: 1.0),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide:
                const BorderSide(color: AppColors.tealAccent, width: 2.0),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide:
                const BorderSide(color: AppColors.redAccent, width: 1.0),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10.0),
            borderSide:
                const BorderSide(color: AppColors.redAccent, width: 2.0),
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.textLight),
        colorScheme: ColorScheme.dark(
          primary: AppColors.accentPurple,
          secondary: AppColors.tealAccent,
          surface: AppColors.secondaryDark,
          background: AppColors.primaryDark,
          error: AppColors.redAccent,
          onPrimary: Colors.white,
          onSecondary: Colors.black,
          onSurface: AppColors.textLight,
          onBackground: AppColors.textLight,
          onError: Colors.white,
        ),
      ),
      // Determine initial route based on authentication status
      initialRoute: simulatedAuthService.isAuthenticated ? '/dashboard' : '/',
      routes: {
        '/': (context) => const SplashScreen(), // New splash screen
        '/login': (context) => const AuthScreen(),
        '/profile_setup': (context) =>
            const UserProfileSetupScreen(), // New profile setup
        '/dashboard': (context) => const DashboardScreen(),
        '/health_analytics': (context) =>
            const HealthAnalyticsScreen(), // New analytics screen
        '/ai_insights': (context) =>
            const AIHealthInsightsScreen(), // New AI insights screen
        '/medical_records': (context) => const MedicalRecordsScreen(),
        '/emergency': (context) => const EmergencyScreen(),
        '/doctor_connect': (context) =>
            const DoctorConnectScreen(), // New telemedicine screen
        '/settings': (context) => const SettingsScreen(),
        '/notifications': (context) => const NotificationsScreen(),
        '/about': (context) => const AboutUsScreen(),
        '/ble_simulation': (context) => const BLESimulationScreen(),
      },
    );
  }
}

// --- Widgets ---

// AnimatedMetricCard: Displays a single health metric with an icon, value, and a mini-chart.
class AnimatedMetricCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color iconColor;
  final List<FlSpot> chartData;
  final Color chartColor;
  final double minChartY;
  final double maxChartY;

  const AnimatedMetricCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.iconColor,
    required this.chartData,
    required this.chartColor,
    this.minChartY = 0,
    this.maxChartY = 100,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: const BorderSide(color: AppColors.borderDark),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 48, color: iconColor),
            const SizedBox(height: 12),
            Text(
              title,
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.w600,
                color: AppColors.textLight,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 500),
              transitionBuilder: (Widget child, Animation<double> animation) {
                return ScaleTransition(scale: animation, child: child);
              },
              child: Text(
                value,
                key: ValueKey<String>(value), // Key for animation
                style: GoogleFonts.inter(
                  fontSize: 56,
                  fontWeight: FontWeight.bold,
                  color: AppColors.tealAccent,
                ),
              ),
            ),
            Text(
              unit,
              style: GoogleFonts.inter(
                fontSize: 24,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 120,
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  minX: 0,
                  maxX: chartData.length.toDouble() - 1,
                  minY: minChartY,
                  maxY: maxChartY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartData,
                      isCurved: true,
                      color: chartColor,
                      barWidth: 4,
                      isStrokeCapRound: true,
                      dotData: const FlDotData(show: false),
                      belowBarData: BarAreaData(show: false),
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
}

// ChartCard: A reusable card for displaying line charts with axes and tooltips.
class ChartCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<FlSpot> chartData;
  final Color chartColor;
  final double minY;
  final double maxY;
  final double yInterval;
  final String unit;

  const ChartCard({
    super.key,
    required this.title,
    required this.icon,
    required this.chartData,
    required this.chartColor,
    required this.minY,
    required this.maxY,
    required this.yInterval,
    required this.unit,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: const BorderSide(color: AppColors.borderDark),
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.lightPurple, size: 28),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.w600,
                    color: AppColors.lightPurple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 250,
              width: double.infinity,
              child: LineChart(
                LineChartData(
                  gridData: FlGridData(
                    show: true,
                    drawVerticalLine: false,
                    getDrawingHorizontalLine: (value) => FlLine(
                      color: AppColors.borderDark.withOpacity(0.5),
                      strokeWidth: 1,
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 30,
                        getTitlesWidget: (value, meta) {
                          if (value == 0 ||
                              value.toInt() == chartData.length ~/ 2 ||
                              value.toInt() == chartData.length - 1) {
                            return SideTitleWidget(
                              axisSide: meta.axisSide,
                              child: Text(
                                '${value.toInt() + 1}', // Day number
                                style: GoogleFonts.inter(
                                    color: AppColors.textMuted, fontSize: 12),
                              ),
                            );
                          }
                          return const SizedBox();
                        },
                      ),
                    ),
                    leftTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        reservedSize: 40,
                        interval: yInterval,
                        getTitlesWidget: (value, meta) {
                          return Text(
                            value.toInt().toString(),
                            style: GoogleFonts.inter(
                                color: AppColors.textMuted, fontSize: 12),
                          );
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(
                    show: true,
                    border: Border.all(color: AppColors.borderDark, width: 1),
                  ),
                  minX: 0,
                  maxX: chartData.length.toDouble() - 1,
                  minY: minY,
                  maxY: maxY,
                  lineBarsData: [
                    LineChartBarData(
                      spots: chartData,
                      isCurved: true,
                      color: chartColor,
                      barWidth: 3,
                      dotData: FlDotData(
                        show: true,
                        getDotPainter: (spot, percent, barData, index) =>
                            FlDotCirclePainter(
                          radius: 4,
                          color: chartColor.withOpacity(0.8),
                          strokeWidth: 1.5,
                          strokeColor: chartColor.withOpacity(0.5),
                        ),
                      ),
                      belowBarData: BarAreaData(
                        show: true,
                        color: chartColor.withOpacity(0.2),
                      ),
                    ),
                  ],
                  lineTouchData: LineTouchData(
                    touchTooltipData: LineTouchTooltipData(
                      tooltipBgColor: AppColors.secondaryDark.withOpacity(0.9),
                      getTooltipItems: (touchedSpots) {
                        return touchedSpots.map((LineBarSpot touchedSpot) {
                          return LineTooltipItem(
                            'Day ${touchedSpot.x.toInt() + 1}\n${touchedSpot.y.toStringAsFixed(1)} $unit',
                            GoogleFonts.inter(
                                color: AppColors.textLight,
                                fontWeight: FontWeight.bold),
                          );
                        }).toList();
                      },
                    ),
                    handleBuiltInTouches: true,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Center(
              child: Text(
                "Simulated daily data over time.",
                style: GoogleFonts.inter(
                  fontSize: 14,
                  color: AppColors.textMuted,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// PulsingHeartIcon: A custom animated widget for a pulsing heart.
class PulsingHeartIcon extends StatefulWidget {
  final double size;
  final Color color;

  const PulsingHeartIcon(
      {super.key, this.size = 24.0, this.color = AppColors.redAccent});

  @override
  State<PulsingHeartIcon> createState() => _PulsingHeartIconState();
}

class _PulsingHeartIconState extends State<PulsingHeartIcon>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..repeat(reverse: true);
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeOut,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _animation,
      child: Icon(
        Icons.favorite,
        size: widget.size,
        color: widget.color,
      ),
    );
  }
}

// --- Screens ---

// 1. SplashScreen: The initial screen with app logo and animation.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _opacityAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    );

    _opacityAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.0, 0.7, curve: Curves.easeIn)),
    );

    _slideAnimation =
        Tween<Offset>(begin: const Offset(0, 0.5), end: Offset.zero).animate(
      CurvedAnimation(
          parent: _controller,
          curve: const Interval(0.3, 1.0, curve: Curves.easeOutCubic)),
    );

    _controller.forward();

    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) {
        // After animation, navigate to login or dashboard
        if (simulatedAuthService.isAuthenticated) {
          Navigator.of(context).pushReplacementNamed('/dashboard');
        } else {
          Navigator.of(context).pushReplacementNamed('/login');
        }
      }
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryDark,
              AppColors.secondaryDark.withOpacity(0.8)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FadeTransition(
                opacity: _opacityAnimation,
                child: ScaleTransition(
                  scale: _controller.drive(Tween<double>(begin: 0.5, end: 1.0)
                      .chain(CurveTween(curve: Curves.easeOutCubic))),
                  child: Icon(
                    Icons.monitor_heart,
                    size: 120,
                    color: AppColors.tealAccent,
                  ),
                ),
              ),
              const SizedBox(height: 24),
              SlideTransition(
                position: _slideAnimation,
                child: FadeTransition(
                  opacity: _opacityAnimation,
                  child: Column(
                    children: [
                      Text(
                        'VirtualBeats',
                        style: GoogleFonts.inter(
                          fontSize: 48,
                          fontWeight: FontWeight.bold,
                          color: AppColors.lightPurple,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Track. Predict. Prevent.',
                        style: GoogleFonts.inter(
                          fontSize: 20,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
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

// 2. AuthScreen: Handles user login and registration.
class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen>
    with SingleTickerProviderStateMixin {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  bool _isLogin = true;
  bool _isLoading = false;
  String? _errorMessage;
  late AnimationController _controller;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.5),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutCubic,
    ));
    _controller.forward();
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleAuth() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isLogin) {
        await simulatedAuthService.signIn(
          _emailController.text,
          _passwordController.text,
        );
      } else {
        await simulatedAuthService.signUp(
          _emailController.text,
          _passwordController.text,
        );
      }
      if (mounted) {
        // After auth, navigate to profile setup if new user, else dashboard
        if (_isLogin) {
          Navigator.of(context).pushReplacementNamed('/dashboard');
        } else {
          Navigator.of(context).pushReplacementNamed('/profile_setup');
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = e.toString().replaceFirst('Exception: ', '');
      });
      await showCustomDialog(
        context: context,
        title: "Authentication Error",
        message: _errorMessage!,
        onConfirm: () {},
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
      _controller.reset();
      _controller.forward();
      _errorMessage = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.primaryDark,
              AppColors.secondaryDark.withOpacity(0.8)
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: SlideTransition(
              position: _slideAnimation,
              child: FadeTransition(
                opacity: _controller,
                child: Card(
                  elevation: 12,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24.0),
                    side: const BorderSide(color: AppColors.borderDark),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _isLogin ? 'Welcome Back!' : 'Join VirtualBeats!',
                          style: GoogleFonts.inter(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: AppColors.lightPurple,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _isLogin
                              ? 'Login to your account'
                              : 'Create a new account',
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 32),
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email',
                            prefixIcon:
                                Icon(Icons.email, color: AppColors.tealAccent),
                          ),
                          style: GoogleFonts.inter(color: AppColors.textLight),
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon:
                                Icon(Icons.lock, color: AppColors.tealAccent),
                          ),
                          style: GoogleFonts.inter(color: AppColors.textLight),
                        ),
                        const SizedBox(height: 24),
                        if (_errorMessage != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 16.0),
                            child: Text(
                              _errorMessage!,
                              style:
                                  GoogleFonts.inter(color: AppColors.redAccent),
                              textAlign: TextAlign.center,
                            ),
                          ),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isLoading ? null : _handleAuth,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.accentPurple,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12)),
                              elevation: 8,
                              shadowColor:
                                  AppColors.accentPurple.withOpacity(0.6),
                            ),
                            child: _isLoading
                                ? const CircularProgressIndicator(
                                    color: Colors.white)
                                : Text(
                                    _isLogin ? 'LOGIN' : 'SIGN UP',
                                    style: GoogleFonts.inter(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        TextButton(
                          onPressed: _isLoading ? null : _toggleAuthMode,
                          child: Text(
                            _isLogin
                                ? "Don't have an account? Sign Up"
                                : "Already have an account? Login",
                            style: GoogleFonts.inter(
                              color: AppColors.tealAccent,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        if (_isLogin)
                          TextButton(
                            onPressed: () {
                              showCustomDialog(
                                context: context,
                                title: "Forgot Password",
                                message:
                                    "Password recovery is a placeholder. Please contact support.",
                              );
                            },
                            child: Text(
                              'Forgot Password?',
                              style:
                                  GoogleFonts.inter(color: AppColors.textMuted),
                            ),
                          ),
                        const SizedBox(height: 20),
                        // Simulated OAuth Buttons
                        Text(
                          'Or continue with',
                          style: GoogleFonts.inter(
                              color: AppColors.textMuted, fontSize: 14),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _buildSocialLoginButton(context, Icons.g_mobiledata,
                                'Google'), // Google icon
                            const SizedBox(width: 20),
                            _buildSocialLoginButton(context, Icons.watch,
                                'Fitbit'), // Placeholder for Fitbit
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSocialLoginButton(
      BuildContext context, IconData icon, String label) {
    return InkWell(
      onTap: () {
        showCustomDialog(
          context: context,
          title: "Social Login (Simulated)",
          message: "$label login is a placeholder for demonstration.",
        );
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        decoration: BoxDecoration(
          color: AppColors.primaryDark,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.borderDark),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: AppColors.textLight, size: 24),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.inter(
                  color: AppColors.textLight, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

// 3. UserProfileSetupScreen: For new users to input initial health data.
class UserProfileSetupScreen extends StatefulWidget {
  const UserProfileSetupScreen({super.key});

  @override
  State<UserProfileSetupScreen> createState() => _UserProfileSetupScreenState();
}

class _UserProfileSetupScreenState extends State<UserProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String? _gender;
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _heightController = TextEditingController();
  final TextEditingController _weightController = TextEditingController();
  String? _activityLevel;
  final TextEditingController _healthConditionsController =
      TextEditingController();

  final List<String> _genders = ['Male', 'Female', 'Other'];
  final List<String> _activityLevels = [
    'Sedentary',
    'Lightly Active',
    'Moderately Active',
    'Very Active'
  ];

  @override
  void dispose() {
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    _healthConditionsController.dispose();
    super.dispose();
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      simulatedAuthService.updateProfile(
        gender: _gender,
        age: _ageController.text,
        height: _heightController.text,
        weight: _weightController.text,
        activityLevel: _activityLevel,
        healthConditions: _healthConditionsController.text.isEmpty
            ? 'None'
            : _healthConditionsController.text,
      );
      showCustomDialog(
        context: context,
        title: "Profile Saved!",
        message:
            "Your profile details have been updated. Welcome to VirtualBeats!",
        onConfirm: () {
          Navigator.of(context).pushReplacementNamed('/dashboard');
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Complete Your Profile', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Tell us a bit about yourself for personalized insights.',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  color: AppColors.textMuted,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 32),
              // Gender
              _buildDropdownField(
                context,
                'Gender',
                _gender,
                _genders,
                Icons.person_outline,
                (value) => setState(() => _gender = value),
              ),
              const SizedBox(height: 20),
              // Age
              TextFormField(
                controller: _ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  hintText: 'e.g., 30',
                  prefixIcon:
                      Icon(Icons.calendar_today, color: AppColors.tealAccent),
                ),
                style: GoogleFonts.inter(color: AppColors.textLight),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your age';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'Please enter a valid age';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Height
              TextFormField(
                controller: _heightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Height (cm)',
                  hintText: 'e.g., 175',
                  prefixIcon: Icon(Icons.height, color: AppColors.tealAccent),
                ),
                style: GoogleFonts.inter(color: AppColors.textLight),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your height';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Weight
              TextFormField(
                controller: _weightController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Weight (kg)',
                  hintText: 'e.g., 70',
                  prefixIcon: Icon(Icons.scale, color: AppColors.tealAccent),
                ),
                style: GoogleFonts.inter(color: AppColors.textLight),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Please enter your weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              // Activity Level
              _buildDropdownField(
                context,
                'Activity Level',
                _activityLevel,
                _activityLevels,
                Icons.fitness_center,
                (value) => setState(() => _activityLevel = value),
              ),
              const SizedBox(height: 20),
              // Health Conditions
              TextFormField(
                controller: _healthConditionsController,
                keyboardType: TextInputType.multiline,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Known Health Conditions (Optional)',
                  hintText: 'e.g., Diabetes, Hypertension',
                  prefixIcon:
                      Icon(Icons.medical_services, color: AppColors.tealAccent),
                ),
                style: GoogleFonts.inter(color: AppColors.textLight),
              ),
              const SizedBox(height: 32),
              // Add Emergency Contacts (Placeholder)
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                color: AppColors.secondaryDark,
                child: ListTile(
                  leading:
                      const Icon(Icons.contacts, color: AppColors.lightPurple),
                  title: Text('Add Emergency Contacts (Simulated)',
                      style: GoogleFonts.inter(color: AppColors.textLight)),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      color: AppColors.textMuted, size: 16),
                  onTap: () {
                    showCustomDialog(
                      context: context,
                      title: "Emergency Contacts",
                      message:
                          "Emergency contact management is a placeholder. You can conceptually add contacts here.",
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),
              // Smartwatch Sync Status (Placeholder)
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16)),
                color: AppColors.secondaryDark,
                child: ListTile(
                  leading:
                      const Icon(Icons.watch, color: AppColors.lightPurple),
                  title: Text('Smartwatch Sync Status (Simulated)',
                      style: GoogleFonts.inter(color: AppColors.textLight)),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      color: AppColors.textMuted, size: 16),
                  onTap: () {
                    showCustomDialog(
                      context: context,
                      title: "Smartwatch Sync",
                      message:
                          "Smartwatch sync integration is a placeholder. You can simulate connection in BLE Simulation.",
                    );
                  },
                ),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saveProfile,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    elevation: 8,
                  ),
                  child: Text(
                    'Save Profile',
                    style: GoogleFonts.inter(
                        fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDropdownField(
      BuildContext context,
      String label,
      String? currentValue,
      List<String> items,
      IconData icon,
      Function(String?) onChanged) {
    return DropdownButtonFormField<String>(
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.tealAccent),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
          borderSide: const BorderSide(color: AppColors.borderDark, width: 1.0),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10.0),
          borderSide: const BorderSide(color: AppColors.tealAccent, width: 2.0),
        ),
        filled: true,
        fillColor: AppColors.borderDark.withOpacity(0.4),
      ),
      value: currentValue,
      dropdownColor: AppColors.secondaryDark,
      style: GoogleFonts.inter(color: AppColors.textLight, fontSize: 16),
      iconEnabledColor: AppColors.tealAccent,
      items: items.map((String item) {
        return DropdownMenuItem<String>(
          value: item,
          child:
              Text(item, style: GoogleFonts.inter(color: AppColors.textLight)),
        );
      }).toList(),
      onChanged: onChanged,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please select your $label';
        }
        return null;
      },
    );
  }
}

// 4. DashboardScreen: Real-time health overview with quick actions and reports.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late List<FlSpot> _heartRateData;
  late List<FlSpot> _spo2Data;
  late double _currentHeartRate;
  late double _currentSpO2;
  late String _currentBloodPressure;
  Timer? _vitalsTimer;
  String _heartHealthScore = "Calculating...";
  String _healthStatus = "Normal"; // Normal, Caution, Critical

  @override
  void initState() {
    super.initState();
    _generateData();
    _updateVitalsAndScore(); // Initial update
    _vitalsTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
      if (mounted) {
        _updateVitalsAndScore();
      }
    });
  }

  @override
  void dispose() {
    _vitalsTimer?.cancel();
    super.dispose();
  }

  void _generateData() {
    _heartRateData = AppUtils.generateSimulatedChartData(30, 60, 100);
    _spo2Data = AppUtils.generateSimulatedChartData(30, 95, 100);
  }

  void _updateVitalsAndScore() {
    setState(() {
      _currentHeartRate = AppUtils.generateCurrentVital(65, 95);
      _currentSpO2 = AppUtils.generateCurrentVital(96, 99);
      final systolic = AppUtils.generateCurrentVital(110, 130).toInt();
      final diastolic = AppUtils.generateCurrentVital(70, 85).toInt();
      _currentBloodPressure = '$systolic/$diastolic';

      // Simulate Heart Health Score and Status
      if (_currentHeartRate > 90 ||
          _currentSpO2 < 96 ||
          systolic > 130 ||
          diastolic > 85) {
        _heartHealthScore = "65 (Caution)";
        _healthStatus = "Caution";
      } else if (_currentHeartRate < 60 ||
          _currentSpO2 < 90 ||
          systolic > 140 ||
          diastolic > 90) {
        _heartHealthScore = "40 (Critical)";
        _healthStatus = "Critical";
      } else {
        _heartHealthScore = "85 (Normal)";
        _healthStatus = "Normal";
      }
    });
  }

  final List<Map<String, dynamic>> _healthTips = [
    {
      "title": "Hydration Reminder",
      "subtitle": "Drink 8 glasses of water.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Mindful Eating",
      "subtitle": "Focus on whole foods.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Daily Walk",
      "subtitle": "Aim for 30 min brisk walk.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Stretch Break",
      "subtitle": "Relieve muscle tension.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Quality Sleep",
      "subtitle": "Prioritize 7-8 hours.",
      "image": "assets/images/placeholder.png"
    },
  ];

  final List<Map<String, dynamic>> _dailyReports = [
    {
      "title": "Yesterday's Summary",
      "subtitle": "Excellent activity, good sleep.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Weekly Trends",
      "subtitle": "Consistent HR, improved SpO2.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Blood Pressure Log",
      "subtitle": "Stable readings this week.",
      "image": "assets/images/placeholder.png"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Dashboard', style: GoogleFonts.inter()),
        leading: Builder(
          builder: (context) => IconButton(
            icon: const Icon(Icons.menu),
            onPressed: () => Scaffold.of(context).openDrawer(),
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_active,
                color: AppColors.lightPurple),
            onPressed: () => Navigator.of(context).pushNamed('/notifications'),
            tooltip: "Notifications",
          ),
          IconButton(
            icon: const Icon(Icons.settings, color: AppColors.tealAccent),
            onPressed: () => Navigator.of(context).pushNamed('/settings'),
            tooltip: "Settings",
          ),
        ],
      ),
      //drawer: _buildAppDrawer(context), // Extracted drawer build
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Decorative Banner
            Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              clipBehavior: Clip.antiAlias,
              child: Container(
                height: 180,
                width: double.infinity,
                decoration: BoxDecoration(
                  image: const DecorationImage(
                    image: AssetImage('assets/images/banner_dashboard.png'),
                    fit: BoxFit.cover,
                    opacity: 0.7,
                  ),
                  gradient: LinearGradient(
                    colors: [
                      AppColors.accentPurple.withOpacity(0.7),
                      AppColors.tealAccent.withOpacity(0.7)
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Your Health at a Glance',
                        style: GoogleFonts.inter(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          shadows: [
                            Shadow(
                              blurRadius: 4.0,
                              color: Colors.black.withOpacity(0.3),
                              offset: const Offset(2.0, 2.0),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Monitor your vital signs and get personalized insights.',
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Heart Health Score
            _buildHeartHealthScoreCard(context),
            const SizedBox(height: 24),

            // Health Metrics Overview
            GridView.count(
              crossAxisCount: MediaQuery.of(context).size.width > 700 ? 3 : 1,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                AnimatedMetricCard(
                  title: "Heart Rate",
                  value: _currentHeartRate.toInt().toString(),
                  unit: "bpm",
                  icon: Icons.favorite,
                  iconColor: AppColors.redAccent,
                  chartData: _heartRateData,
                  chartColor: AppColors.redAccent,
                  minChartY: 50,
                  maxChartY: 110,
                ),
                AnimatedMetricCard(
                  title: "SpO2",
                  value: "${_currentSpO2.toStringAsFixed(1)}%",
                  unit: "",
                  icon: Icons.water_drop,
                  iconColor: AppColors.blueAccent,
                  chartData: _spo2Data,
                  chartColor: AppColors.blueAccent,
                  minChartY: 90,
                  maxChartY: 100,
                ),
                AnimatedMetricCard(
                  title: "Blood Pressure",
                  value: _currentBloodPressure,
                  unit: "mmHg",
                  icon: Icons.monitor_heart,
                  iconColor: AppColors.lightPurple,
                  chartData: [], // Static for BP, no trend chart here
                  chartColor: AppColors.lightPurple,
                  minChartY: 0,
                  maxChartY: 1, // Dummy values
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Quick Actions
            Text(
              "Quick Actions",
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 16),
            Wrap(
              spacing: 12.0, // horizontal spacing
              runSpacing: 12.0, // vertical spacing
              children: [
                _buildQuickActionButton(context, Icons.share, 'Share Report',
                    () {
                  showCustomDialog(
                      context: context,
                      title: "Share Report",
                      message: "Report sharing is simulated.");
                }),
                _buildQuickActionButton(
                    context, Icons.local_hospital, 'Call Doctor', () {
                  Navigator.of(context).pushNamed('/doctor_connect');
                }),
                _buildQuickActionButton(
                    context, Icons.analytics, 'View Analytics', () {
                  Navigator.of(context).pushNamed('/health_analytics');
                }),
                _buildQuickActionButton(context, Icons.lightbulb, 'AI Insights',
                    () {
                  Navigator.of(context).pushNamed('/ai_insights');
                }),
              ],
            ),
            const SizedBox(height: 24),

            // Health Tips
            Text(
              "Health Tips",
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _healthTips.length,
                itemBuilder: (context, index) {
                  final tip = _healthTips[index];
                  return AnimatedOpacity(
                    opacity: 1.0, // Always visible
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    child: Container(
                      width: 180,
                      margin: const EdgeInsets.only(right: 16.0),
                      child: Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          side: const BorderSide(color: AppColors.borderDark),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Image.asset(
                                tip["image"],
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      tip["title"],
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textLight,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      tip["subtitle"],
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 24),

            // Daily Reports
            Text(
              "Daily Reports",
              style: GoogleFonts.inter(
                fontSize: 26,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _dailyReports.length,
                itemBuilder: (context, index) {
                  final report = _dailyReports[index];
                  return AnimatedOpacity(
                    opacity: 1.0,
                    duration: const Duration(milliseconds: 500),
                    curve: Curves.easeOut,
                    child: Container(
                      width: 180,
                      margin: const EdgeInsets.only(right: 16.0),
                      child: Card(
                        elevation: 8,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16.0),
                          side: const BorderSide(color: AppColors.borderDark),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 3,
                              child: Image.asset(
                                report["image"],
                                fit: BoxFit.cover,
                                width: double.infinity,
                              ),
                            ),
                            Expanded(
                              flex: 2,
                              child: Padding(
                                padding: const EdgeInsets.all(12.0),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      report["title"],
                                      style: GoogleFonts.inter(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textLight,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      report["subtitle"],
                                      style: GoogleFonts.inter(
                                        fontSize: 12,
                                        color: AppColors.textMuted,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 80), // Space for FAB
          ],
        ),
      ),
      floatingActionButton: ScaleTransition(
        scale: Tween<double>(begin: 0.0, end: 1.0).animate(
          CurvedAnimation(
            parent: AlwaysStoppedAnimation(
                1), // Can be replaced by a real controller for more complex animation
            curve: Curves.elasticOut,
          ),
        ),
        child: FloatingActionButton.extended(
          onPressed: () {
            showCustomDialog(
              context: context,
              title: "Emergency Call",
              message:
                  "Are you sure you want to make an emergency call to 911? (This is simulated)",
              showCancel: true,
              onConfirm: () async {
                final Uri launchUri = Uri(scheme: 'tel', path: '911');
                if (await canLaunchUrl(launchUri)) {
                  await launchUrl(launchUri);
                } else {
                  showCustomDialog(
                    context: context,
                    title: "Call Failed",
                    message:
                        "Could not launch call. Device may not support calling or this is a simulator.",
                  );
                }
              },
            );
          },
          label: Text(
            'SOS',
            style: GoogleFonts.inter(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          icon: const Icon(Icons.phone, color: Colors.white),
          backgroundColor: AppColors.redAccent,
          elevation: 12,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  // Helper method to build drawer items
  Widget _buildDrawerItem(
      BuildContext context, IconData icon, String title, String? route,
      {VoidCallback? onTap}) {
    return ListTile(
      leading: Icon(icon, color: AppColors.textLight),
      title: Text(
        title,
        style: GoogleFonts.inter(
          color: AppColors.textLight,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: () {
        Navigator.of(context).pop(); // Close the drawer
        if (onTap != null) {
          onTap();
        } else if (route != null) {
          Navigator.of(context).pushNamed(route);
        }
      },
    );
  }

  // Helper method to build quick action buttons
  Widget _buildQuickActionButton(
      BuildContext context, IconData icon, String label, VoidCallback onTap) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, color: Colors.white),
      label: Text(
        label,
        style:
            GoogleFonts.inter(color: Colors.white, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColors.secondaryDark.withOpacity(0.6),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        elevation: 5,
        shadowColor: Colors.black.withOpacity(0.3),
      ),
    );
  }

  // Helper method for Heart Health Score Card
  Widget _buildHeartHealthScoreCard(BuildContext context) {
    Color statusColor;
    switch (_healthStatus) {
      case "Normal":
        statusColor = AppColors.greenAccent;
        break;
      case "Caution":
        statusColor = AppColors.orangeAccent;
        break;
      case "Critical":
        statusColor = AppColors.redAccent;
        break;
      default:
        statusColor = AppColors.textMuted;
    }

    return Card(
      elevation: 10,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: BorderSide(color: statusColor.withOpacity(0.5), width: 2),
      ),
      color: AppColors.secondaryDark,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Heart Health Score",
                  style: GoogleFonts.inter(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightPurple,
                  ),
                ),
                Text(
                  "Status: $_healthStatus",
                  style: GoogleFonts.inter(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    PulsingHeartIcon(
                        size: 40, color: statusColor), // Animated heart
                    const SizedBox(width: 12),
                    AnimatedCounter(
                      value: double.parse(_heartHealthScore.split(' ')[0]),
                      duration: const Duration(seconds: 1),
                      textStyle: GoogleFonts.inter(
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                        color: AppColors.tealAccent,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "AI Interpreted",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                    Text(
                      "Last Sync: ${DateTime.now().hour}:${DateTime.now().minute.toString().padLeft(2, '0')}",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 20),
            Center(
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () =>
                      Navigator.of(context).pushNamed('/emergency'),
                  icon: const Icon(Icons.warning_amber, color: Colors.white),
                  label: Text(
                    'SOS Emergency',
                    style: GoogleFonts.inter(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.white),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.redAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    elevation: 8,
                    shadowColor: AppColors.redAccent.withOpacity(0.6),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// AnimatedCounter: A widget that animates a numerical value.
class AnimatedCounter extends StatefulWidget {
  final double value;
  final Duration duration;
  final TextStyle textStyle;

  const AnimatedCounter({
    super.key,
    required this.value,
    required this.duration,
    required this.textStyle,
  });

  @override
  State<AnimatedCounter> createState() => _AnimatedCounterState();
}

class _AnimatedCounterState extends State<AnimatedCounter>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  double _currentValue = 0;

  @override
  void initState() {
    super.initState();
    _currentValue =
        widget.value; // Initialize with the actual value for the first build
    _controller = AnimationController(
      vsync: this,
      duration: widget.duration,
    );
    _animation = Tween<double>(begin: _currentValue, end: widget.value)
        .animate(_controller)
      ..addListener(() {
        setState(() {
          _currentValue = _animation.value;
        });
      });
    _controller.forward();
  }

  @override
  void didUpdateWidget(covariant AnimatedCounter oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) {
      _animation = Tween<double>(begin: oldWidget.value, end: widget.value)
          .animate(_controller);
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Text(
      _currentValue.toInt().toString(),
      style: widget.textStyle,
    );
  }
}

// 5. HealthAnalyticsScreen: Displays detailed health trends and anomalies.
class HealthAnalyticsScreen extends StatefulWidget {
  const HealthAnalyticsScreen({super.key});

  @override
  State<HealthAnalyticsScreen> createState() => _HealthAnalyticsScreenState();
}

class _HealthAnalyticsScreenState extends State<HealthAnalyticsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  late List<FlSpot> _heartRateDaily;
  late List<FlSpot> _heartRateWeekly;
  late List<FlSpot> _heartRateMonthly;
  late List<FlSpot> _spo2Daily;
  late List<FlSpot> _spo2Weekly;
  late List<FlSpot> _spo2Monthly;
  late List<FlSpot> _bpSystolicDaily;
  late List<FlSpot> _bpDiastolicDaily;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _generateChartData();
  }

  void _generateChartData() {
    _heartRateDaily =
        AppUtils.generateSimulatedChartData(24, 60, 90); // 24 hours
    _heartRateWeekly = AppUtils.generateSimulatedChartData(7, 60, 90); // 7 days
    _heartRateMonthly =
        AppUtils.generateSimulatedChartData(30, 60, 90); // 30 days

    _spo2Daily = AppUtils.generateSimulatedChartData(24, 96, 99);
    _spo2Weekly = AppUtils.generateSimulatedChartData(7, 96, 99);
    _spo2Monthly = AppUtils.generateSimulatedChartData(30, 96, 99);

    _bpSystolicDaily = AppUtils.generateSimulatedChartData(24, 110, 130);
    _bpDiastolicDaily = AppUtils.generateSimulatedChartData(24, 70, 85);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Health Analytics', style: GoogleFonts.inter()),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.tealAccent,
          labelColor: AppColors.tealAccent,
          unselectedLabelColor: AppColors.textMuted,
          labelStyle:
              GoogleFonts.inter(fontWeight: FontWeight.bold, fontSize: 16),
          unselectedLabelStyle:
              GoogleFonts.inter(fontWeight: FontWeight.normal),
          tabs: const [
            Tab(text: 'Daily'),
            Tab(text: 'Weekly'),
            Tab(text: 'Monthly'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAnalyticsView('Daily', _heartRateDaily, _spo2Daily,
              _bpSystolicDaily, _bpDiastolicDaily),
          _buildAnalyticsView('Weekly', _heartRateWeekly, _spo2Weekly,
              _bpSystolicDaily, _bpDiastolicDaily), // Re-using daily for BP
          _buildAnalyticsView('Monthly', _heartRateMonthly, _spo2Monthly,
              _bpSystolicDaily, _bpDiastolicDaily), // Re-using daily for BP
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          showCustomDialog(
            context: context,
            title: "Export Report",
            message:
                "This function would export your health data as a PDF. (Simulated)",
            onConfirm: () {},
          );
        },
        label: Text('Export as PDF',
            style: GoogleFonts.inter(color: Colors.white)),
        icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
        backgroundColor: AppColors.tealAccent,
        elevation: 8,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }

  Widget _buildAnalyticsView(String period, List<FlSpot> hrData,
      List<FlSpot> spo2Data, List<FlSpot> bpSysData, List<FlSpot> bpDiaData) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          ChartCard(
            title: "Heart Rate ($period) (bpm)",
            icon: Icons.favorite,
            chartData: hrData,
            chartColor: AppColors.redAccent,
            minY: 50,
            maxY: 110,
            yInterval: 20,
            unit: 'bpm',
          ),
          const SizedBox(height: 24),
          ChartCard(
            title: "SpO2 ($period) (%)",
            icon: Icons.water_drop,
            chartData: spo2Data,
            chartColor: AppColors.blueAccent,
            minY: 90,
            maxY: 100,
            yInterval: 2,
            unit: '%',
          ),
          const SizedBox(height: 24),
          Card(
            elevation: 10,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20.0),
              side: const BorderSide(color: AppColors.borderDark),
            ),
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(Icons.monitor_heart,
                          color: AppColors.lightPurple, size: 28),
                      const SizedBox(width: 12),
                      Text(
                        "Blood Pressure ($period) (mmHg)",
                        style: GoogleFonts.inter(
                          fontSize: 22,
                          fontWeight: FontWeight.w600,
                          color: AppColors.lightPurple,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 250,
                    width: double.infinity,
                    child: LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: AppColors.borderDark.withOpacity(0.5),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          show: true,
                          rightTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          topTitles: const AxisTitles(
                              sideTitles: SideTitles(showTitles: false)),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                if (value == 0 ||
                                    value.toInt() == hrData.length ~/ 2 ||
                                    value.toInt() == hrData.length - 1) {
                                  return SideTitleWidget(
                                    axisSide: meta.axisSide,
                                    child: Text('${value.toInt() + 1}',
                                        style: GoogleFonts.inter(
                                            color: AppColors.textMuted,
                                            fontSize: 12)),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 40,
                              interval: 20,
                              getTitlesWidget: (value, meta) {
                                return Text(value.toInt().toString(),
                                    style: GoogleFonts.inter(
                                        color: AppColors.textMuted,
                                        fontSize: 12));
                              },
                            ),
                          ),
                        ),
                        borderData: FlBorderData(
                          show: true,
                          border:
                              Border.all(color: AppColors.borderDark, width: 1),
                        ),
                        minX: 0,
                        maxX: hrData.length.toDouble() - 1,
                        minY: 60,
                        maxY: 150,
                        lineBarsData: [
                          LineChartBarData(
                            spots: bpSysData,
                            isCurved: true,
                            color: AppColors.greenAccent, // Systolic
                            barWidth: 3,
                            dotData: FlDotData(
                                show: true,
                                getDotPainter:
                                    (spot, percent, barData, index) =>
                                        FlDotCirclePainter(
                                            radius: 4,
                                            color: AppColors.greenAccent
                                                .withOpacity(0.8),
                                            strokeWidth: 1.5,
                                            strokeColor: AppColors.greenAccent
                                                .withOpacity(0.5))),
                            belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.greenAccent.withOpacity(0.1)),
                          ),
                          LineChartBarData(
                            spots: bpDiaData,
                            isCurved: true,
                            color: AppColors.redAccent, // Diastolic
                            barWidth: 3,
                            dotData: FlDotData(
                                show: true,
                                getDotPainter:
                                    (spot, percent, barData, index) =>
                                        FlDotCirclePainter(
                                            radius: 4,
                                            color: AppColors.redAccent
                                                .withOpacity(0.8),
                                            strokeWidth: 1.5,
                                            strokeColor: AppColors.redAccent
                                                .withOpacity(0.5))),
                            belowBarData: BarAreaData(
                                show: true,
                                color: AppColors.redAccent.withOpacity(0.1)),
                          ),
                        ],
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            tooltipBgColor:
                                AppColors.secondaryDark.withOpacity(0.9),
                            getTooltipItems: (touchedSpots) {
                              return touchedSpots
                                  .map((LineBarSpot touchedSpot) {
                                String label =
                                    'Day ${touchedSpot.x.toInt() + 1}\n';
                                if (touchedSpot.bar.color ==
                                    AppColors.greenAccent) {
                                  label +=
                                      'Sys: ${touchedSpot.y.toStringAsFixed(1)} mmHg';
                                } else {
                                  label +=
                                      'Dia: ${touchedSpot.y.toStringAsFixed(1)} mmHg';
                                }
                                return LineTooltipItem(
                                    label,
                                    GoogleFonts.inter(
                                        color: AppColors.textLight,
                                        fontWeight: FontWeight.bold));
                              }).toList();
                            },
                          ),
                          handleBuiltInTouches: true,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Center(
                    child: Text(
                      "Systolic (Green) & Diastolic (Red) Blood Pressure Trends.",
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppColors.textMuted),
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    "AI-Predicted Risk Zones:",
                    style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.lightPurple),
                  ),
                  const SizedBox(height: 10),
                  _buildRiskZoneItem(
                      context,
                      'High Blood Pressure Risk',
                      'Detected frequent spikes above 140/90. Consider lifestyle changes.',
                      AppColors.redAccent),
                  _buildRiskZoneItem(
                      context,
                      'Low SpO2 Episodes',
                      'Slight drops in oxygen saturation during sleep. Further monitoring advised.',
                      AppColors.orangeAccent),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRiskZoneItem(
      BuildContext context, String title, String description, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Card(
        color: color.withOpacity(0.1),
        elevation: 2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: color)),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.warning, color: color, size: 28),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                          color: color),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      description,
                      style: GoogleFonts.inter(
                          fontSize: 14, color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// 6. AIHealthInsightsScreen: Provides personalized AI-powered health suggestions.
class AIHealthInsightsScreen extends StatelessWidget {
  const AIHealthInsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('AI Health Insights', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Personalized Suggestions for a Healthier You!',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 24),
            _buildInsightCard(
              context,
              Icons.trending_up,
              'Predicted Arrhythmia Risk',
              'Based on your recent HRV and irregular heart rate patterns, there\'s a moderate risk of arrhythmia. Regular monitoring and consultation are advised.',
              AppColors.redAccent,
              buttonText: 'Consult a Doctor',
              onPressed: () =>
                  Navigator.of(context).pushNamed('/doctor_connect'),
            ),
            const SizedBox(height: 16),
            _buildInsightCard(
              context,
              Icons.monitor_heart,
              'Hypertension Precaution',
              'Your blood pressure readings are consistently at the higher end of normal. Focus on a low-sodium diet and stress management.',
              AppColors.orangeAccent,
              buttonText: 'View Diet Tips',
              onPressed: () => showCustomDialog(
                  context: context,
                  title: "Diet Tips",
                  message: "Placeholder for specific diet recommendations."),
            ),
            const SizedBox(height: 24),
            Text(
              'Daily Health Tips',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.tealAccent,
              ),
            ),
            const SizedBox(height: 16),
            _buildDailyTipCard(context, Icons.restaurant, 'Diet Tip',
                'Incorporate more leafy greens and lean proteins into your meals.'),
            _buildDailyTipCard(context, Icons.directions_walk, 'Exercise Tip',
                'Aim for 10,000 steps daily. A brisk walk can significantly improve cardiovascular health.'),
            _buildDailyTipCard(context, Icons.self_improvement, 'Lifestyle Tip',
                'Practice deep breathing exercises for 10 minutes daily to reduce stress.'),
            const SizedBox(height: 24),
            Text(
              'Impact from Smartwatch Data',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 16),
            _buildInsightCard(
              context,
              Icons.bedtime,
              'Sleep Impact',
              'Your recent sleep cycles show fragmented sleep. Poor sleep can impact heart health. Try to maintain a consistent sleep schedule.',
              AppColors.blueAccent,
            ),
            const SizedBox(height: 16),
            _buildInsightCard(
              context,
              Icons.sentiment_dissatisfied,
              'Stress Impact',
              'Higher stress levels are correlated with elevated heart rate. Consider relaxation techniques.',
              AppColors.orangeAccent,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  showCustomDialog(
                    context: context,
                    title: "Doctor Consultation Alert",
                    message:
                        "It is highly recommended to consult a doctor regarding detected risks. This is a simulated alert.",
                    onConfirm: () {},
                  );
                },
                icon:
                    const Icon(Icons.medical_information, color: Colors.white),
                label: Text('Alert for Doctor Consultation',
                    style: GoogleFonts.inter(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.redAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 8,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInsightCard(BuildContext context, IconData icon, String title,
      String description, Color color,
      {String? buttonText, VoidCallback? onPressed}) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: AppColors.secondaryDark,
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 32),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textLight),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style:
                  GoogleFonts.inter(fontSize: 15, color: AppColors.textMuted),
            ),
            if (buttonText != null && onPressed != null) ...[
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: onPressed,
                  icon: Icon(Icons.arrow_forward, color: AppColors.tealAccent),
                  label: Text(
                    buttonText,
                    style: GoogleFonts.inter(
                        color: AppColors.tealAccent,
                        fontWeight: FontWeight.w600),
                  ),
                ),
              ),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildDailyTipCard(
      BuildContext context, IconData icon, String title, String description) {
    return Card(
      elevation: 5,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      color: AppColors.primaryDark.withOpacity(0.7),
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: AppColors.greenAccent, size: 28),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.inter(
                        fontSize: 14, color: AppColors.textMuted),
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

// 7. MedicalRecordsScreen: Manages user's health documents.
class MedicalRecordsScreen extends StatefulWidget {
  const MedicalRecordsScreen({super.key});

  @override
  State<MedicalRecordsScreen> createState() => _MedicalRecordsScreenState();
}

class _MedicalRecordsScreenState extends State<MedicalRecordsScreen> {
  final List<Map<String, String>> _uploadedReports = [
    {"name": "ECG_Report_2024_01.pdf", "date": "Jan 15, 2024", "type": "ECG"},
    {
      "name": "BloodTest_Mar_2024.pdf",
      "date": "Mar 10, 2024",
      "type": "Lab Test"
    },
    {
      "name": "Consultation_Summary_Apr_2024.docx",
      "date": "Apr 05, 2024",
      "type": "Doctor Notes"
    },
  ];

  Future<void> _pickMedicalReport() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'doc', 'docx', 'jpg', 'png'],
    );

    if (result != null) {
      PlatformFile file = result.files.first;
      if (mounted) {
        setState(() {
          _uploadedReports.add({
            "name": file.name,
            "date": DateTime.now()
                .toIso8601String()
                .substring(0, 10), // Simple date
            "type": "Other", // Default type
          });
        });
        showCustomDialog(
          context: context,
          title: "File Upload (Simulated)",
          message:
              "Successfully \"uploaded\" file: ${file.name} (${(file.size / 1024).toStringAsFixed(2)} KB). No actual server upload.",
        );
      }
    } else {
      if (mounted) {
        showCustomDialog(
          context: context,
          title: "Upload Canceled",
          message: "No file was selected.",
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Medical Records', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Your Personal Health Document Hub.',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Securely store and manage all your medical reports and history.',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: _pickMedicalReport,
                icon: const Icon(Icons.cloud_upload, color: Colors.white),
                label: Text('Upload New Report',
                    style: GoogleFonts.inter(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.tealAccent,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 8,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Your Reports',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 16),
            _uploadedReports.isEmpty
                ? Center(
                    child: Padding(
                      padding: const EdgeInsets.all(24.0),
                      child: Text(
                        'No reports uploaded yet. Click "Upload New Report" to add your first document.',
                        textAlign: TextAlign.center,
                        style: GoogleFonts.inter(
                            color: AppColors.textMuted, fontSize: 16),
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _uploadedReports.length,
                    itemBuilder: (context, index) {
                      final report = _uploadedReports[index];
                      return Card(
                        elevation: 5,
                        margin: const EdgeInsets.only(bottom: 12),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16)),
                        color: AppColors.secondaryDark,
                        child: ListTile(
                          leading: Icon(_getIconForReportType(report['type']!),
                              color: AppColors.accentPurple),
                          title: Text(
                            report['name']!,
                            style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                color: AppColors.textLight),
                          ),
                          subtitle: Text(
                            '${report['type']} - ${report['date']}',
                            style:
                                GoogleFonts.inter(color: AppColors.textMuted),
                          ),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              showCustomDialog(
                                context: context,
                                title: "$value (Simulated)",
                                message:
                                    "This action for '${report['name']}' is simulated.",
                              );
                            },
                            itemBuilder: (BuildContext context) =>
                                <PopupMenuEntry<String>>[
                              const PopupMenuItem<String>(
                                value: 'View',
                                child: Text('View Report'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Edit Notes',
                                child: Text('Add/Edit Notes'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Share',
                                child: Text('Share with Provider'),
                              ),
                              const PopupMenuItem<String>(
                                value: 'Delete',
                                child: Text('Delete Report',
                                    style:
                                        TextStyle(color: AppColors.redAccent)),
                              ),
                            ],
                            icon: const Icon(Icons.more_vert,
                                color: AppColors.textMuted),
                          ),
                          onTap: () {
                            showCustomDialog(
                              context: context,
                              title: "View Report (Simulated)",
                              message:
                                  "Viewing '${report['name']}' is simulated. In a real app, this would open the document.",
                            );
                          },
                        ),
                      );
                    },
                  ),
            const SizedBox(height: 24),
            Text(
              'Smart Categorization & Notes (Conceptual)',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Reports would be automatically categorized (e.g., ECG, Lab Test) and a notes field would be available for each document for user or doctor annotations.',
              style:
                  GoogleFonts.inter(fontSize: 14, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForReportType(String type) {
    switch (type) {
      case 'ECG':
        return Icons.monitor_heart;
      case 'Lab Test':
        return Icons.science;
      case 'Doctor Notes':
        return Icons.notes;
      default:
        return Icons.description;
    }
  }
}

// 8. EmergencyScreen: Critical help and nearby services.
class EmergencyScreen extends StatelessWidget {
  const EmergencyScreen({super.key});

  final String _emergencyContact = "123-456-7890"; // Placeholder

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Emergency Services', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Emergency Contact
            Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
                side: const BorderSide(color: AppColors.borderDark),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const Icon(Icons.phone_in_talk,
                        size: 60, color: AppColors.redAccent),
                    const SizedBox(height: 16),
                    Text(
                      "Emergency Contact",
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      _emergencyContact,
                      style: GoogleFonts.inter(
                        fontSize: 48,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          showCustomDialog(
                            context: context,
                            title: "Emergency Call",
                            message:
                                "Are you sure you want to make an emergency call to $_emergencyContact? (This is simulated)",
                            showCancel: true,
                            onConfirm: () async {
                              final Uri launchUri =
                                  Uri(scheme: 'tel', path: _emergencyContact);
                              if (await canLaunchUrl(launchUri)) {
                                await launchUrl(launchUri);
                              } else {
                                showCustomDialog(
                                  context: context,
                                  title: "Call Failed",
                                  message:
                                      "Could not launch call. Device may not support calling or this is a simulator.",
                                );
                              }
                            },
                          );
                        },
                        icon: const Icon(Icons.phone_forwarded,
                            color: Colors.white),
                        label: Text(
                          'Call Emergency',
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.redAccent,
                          shadowColor: AppColors.redAccent.withOpacity(0.5),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "(This is a simulated call. Always dial real emergency numbers in a true emergency.)",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Nearby Hospitals & Pharmacies Map
            Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
                side: const BorderSide(color: AppColors.borderDark),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.location_on,
                            size: 32, color: AppColors.tealAccent),
                        const SizedBox(width: 12),
                        Text(
                          "Nearby Help",
                          style: GoogleFonts.inter(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: AppColors.lightPurple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16.0),
                      child: SizedBox(
                        height: 300,
                        width: double.infinity,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter:
                                LatLng(40.75, -73.98), // Near Times Square, NYC
                            initialZoom: 13.0,
                            interactionOptions: const InteractionOptions(
                              flags: InteractiveFlag.all &
                                  ~InteractiveFlag.rotate, // Disable rotation
                            ),
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
                              userAgentPackageName:
                                  'com.example.virtual_beats_app',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  width: 80.0,
                                  height: 80.0,
                                  point: LatLng(40.7672,
                                      -73.9645), // New York-Presbyterian Hospital
                                  child: Tooltip(
                                    message: 'New York-Presbyterian Hospital',
                                    child: Icon(
                                      Icons.local_hospital,
                                      color: AppColors.redAccent,
                                      size: 40,
                                    ),
                                  ),
                                ),
                                Marker(
                                  width: 80.0,
                                  height: 80.0,
                                  point: LatLng(
                                      40.758, -73.985), // Simulated Pharmacy
                                  child: Tooltip(
                                    message: 'Simulated Pharmacy',
                                    child: Icon(
                                      Icons.local_pharmacy,
                                      color: AppColors.blueAccent,
                                      size: 40,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Map shows predefined simulated locations for hospitals and pharmacies.",
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        color: AppColors.textMuted,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 20),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          showCustomDialog(
                            context: context,
                            title: "Auto-Alert System",
                            message:
                                "Auto-alerts for dangerously abnormal vitals would trigger emergency notifications and location sharing to contacts. (Simulated)",
                          );
                        },
                        icon: const Icon(Icons.notifications_active,
                            color: Colors.white),
                        label: Text('Test Auto-Alerts',
                            style: GoogleFonts.inter(
                                color: Colors.white,
                                fontWeight: FontWeight.bold)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.orangeAccent,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          elevation: 8,
                        ),
                      ),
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
}

// 9. DoctorConnectScreen: Telemedicine and doctor interaction.
class DoctorConnectScreen extends StatelessWidget {
  const DoctorConnectScreen({super.key});

  final List<Map<String, String>> _doctors = const [
    {
      "name": "Dr. Sarah Chen",
      "specialty": "Cardiologist",
      "image": "assets/images/placeholder.png"
    },
    {
      "name": "Dr. David Lee",
      "specialty": "General Physician",
      "image": "assets/images/placeholder.png"
    },
    {
      "name": "Dr. Emily White",
      "specialty": "Internal Medicine",
      "image": "assets/images/placeholder.png"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Doctor Connect', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Connect with Healthcare Professionals.',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Find and consult with doctors, share your health data securely.',
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'Connected Doctors',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.tealAccent,
              ),
            ),
            const SizedBox(height: 16),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _doctors.length,
              itemBuilder: (context, index) {
                final doctor = _doctors[index];
                return Card(
                  elevation: 5,
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16)),
                  color: AppColors.secondaryDark,
                  child: ListTile(
                    leading: CircleAvatar(
                      radius: 28,
                      backgroundImage: AssetImage(doctor['image']!),
                      backgroundColor: AppColors.primaryDark,
                    ),
                    title: Text(
                      doctor['name']!,
                      style: GoogleFonts.inter(
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight),
                    ),
                    subtitle: Text(
                      doctor['specialty']!,
                      style: GoogleFonts.inter(color: AppColors.textMuted),
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.video_call,
                              color: AppColors.greenAccent),
                          tooltip: 'Video Call (Simulated)',
                          onPressed: () {
                            showCustomDialog(
                              context: context,
                              title: "Video Consultation (Simulated)",
                              message:
                                  "Starting a video call with ${doctor['name']}. Your real-time vitals would be shared during the call.",
                            );
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.chat,
                              color: AppColors.blueAccent),
                          tooltip: 'Chat (Simulated)',
                          onPressed: () {
                            showCustomDialog(
                              context: context,
                              title: "Chat with Doctor (Simulated)",
                              message:
                                  "Opening chat with ${doctor['name']}. You can upload diagnostic reports here.",
                            );
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      showCustomDialog(
                        context: context,
                        title: "Doctor Details (Simulated)",
                        message:
                            "Details for ${doctor['name']}. You can book appointments or manage consultation history.",
                      );
                    },
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            Text(
              'Book New Consultation',
              style: GoogleFonts.inter(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.lightPurple,
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  showCustomDialog(
                    context: context,
                    title: "Book Consultation (Simulated)",
                    message: "Booking a video consultation is a placeholder.",
                  );
                },
                icon: const Icon(Icons.calendar_month, color: Colors.white),
                label: Text('Book Video Consultation',
                    style: GoogleFonts.inter(
                        color: Colors.white, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.accentPurple,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  elevation: 8,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'Share Real-time Vitals During Call (Conceptual)',
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.w600,
                color: AppColors.textMuted,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'During a live video call, the app would stream your current heart rate, SpO2, and BP to the doctor for immediate assessment.',
              style:
                  GoogleFonts.inter(fontSize: 14, color: AppColors.textMuted),
            ),
          ],
        ),
      ),
    );
  }
}

// 10. SettingsScreen: Customize app behavior.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Settings', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            _buildSettingsCategory(
              context,
              "Account",
              Icons.person,
              [
                _buildSettingItem(context, "Edit Profile", Icons.edit,
                    onTap: () => Navigator.of(context).pushNamed('/profile')),
                _buildSettingItem(context, "Change Password", Icons.lock),
                _buildSettingItem(context, "Change Email", Icons.mail),
                _buildSettingItem(context, "Logout", Icons.logout,
                    isDestructive: true, onTap: () async {
                  await showCustomDialog(
                    context: context,
                    title: "Logout",
                    message: "Are you sure you want to log out?",
                    showCancel: true,
                    onConfirm: () async {
                      await simulatedAuthService.signOut();
                      if (context.mounted) {
                        Navigator.of(context)
                            .pushNamedAndRemoveUntil('/', (route) => false);
                      }
                    },
                  );
                }),
              ],
            ),
            const SizedBox(height: 24),
            _buildSettingsCategory(
              context,
              "Notifications",
              Icons.notifications,
              [
                _buildSwitchSettingItem(context, "Push Notifications", true),
                _buildSwitchSettingItem(context, "Email Notifications", false),
                _buildSettingItem(
                    context, "Critical Alerts (Auto-on)", Icons.warning_amber),
              ],
            ),
            const SizedBox(height: 24),
            _buildSettingsCategory(
              context,
              "Privacy & Data",
              Icons.privacy_tip,
              [
                _buildSettingItem(context, "Privacy Policy", Icons.policy),
                _buildSettingItem(
                    context, "Terms of Service", Icons.description),
                _buildSettingItem(
                    context, "Data Sharing Controls", Icons.share),
                _buildSettingItem(
                    context, "Delete My Data", Icons.delete_forever,
                    isDestructive: true),
              ],
            ),
            const SizedBox(height: 24),
            _buildSettingsCategory(
              context,
              "General",
              Icons.settings_applications,
              [
                _buildSettingItem(context, "Theme (Dark Mode Only)",
                    Icons.color_lens), // App is dark mode only
                _buildSettingItem(context, "Language", Icons.language),
                _buildSettingItem(context, "Sync Frequency",
                    Icons.sync), // Manual, 15min, hourly
                _buildSettingItem(context, "Help & Support", Icons.help),
                _buildSettingItem(context, "Rate App", Icons.star),
                _buildSettingItem(context, "About VirtualBeats", Icons.info,
                    onTap: () => Navigator.of(context).pushNamed('/about')),
              ],
            ),
            const SizedBox(height: 24),
            _buildSettingsCategory(
              context,
              "Developer / Simulation",
              Icons.developer_mode,
              [
                _buildSettingItem(
                    context, "BLE Device Simulation", Icons.bluetooth,
                    onTap: () =>
                        Navigator.of(context).pushNamed('/ble_simulation')),
                _buildSettingItem(context, "Trigger App Tour",
                    Icons.tour), // Simulate app tour
                _buildSettingItem(context, "Voice Accessibility (Conceptual)",
                    Icons.record_voice_over),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingsCategory(BuildContext context, String title,
      IconData icon, List<Widget> children) {
    return Card(
      elevation: 8,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20.0),
        side: const BorderSide(color: AppColors.borderDark),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 30, color: AppColors.tealAccent),
                const SizedBox(width: 12),
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: AppColors.lightPurple,
                  ),
                ),
              ],
            ),
            const Divider(color: AppColors.borderDark, height: 24),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildSettingItem(BuildContext context, String title, IconData icon,
      {bool isDestructive = false, VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap ??
          () {
            showCustomDialog(
              context: context,
              title: "$title (Placeholder)",
              message: "$title functionality is not implemented in this demo.",
            );
          },
      borderRadius: BorderRadius.circular(12.0),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12.0, horizontal: 8.0),
        child: Row(
          children: [
            Icon(icon,
                color:
                    isDestructive ? AppColors.redAccent : AppColors.textMuted),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                title,
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w500,
                  color:
                      isDestructive ? AppColors.redAccent : AppColors.textLight,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 16, color: AppColors.textMuted),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchSettingItem(
      BuildContext context, String title, bool initialValue) {
    // In a real app, 'initialValue' would come from state management or preferences.
    // Here, we use a StatefulBuilder to simulate toggle behavior within a StatelessWidget.
    return StatefulBuilder(
      builder: (BuildContext context, StateSetter setState) {
        bool currentValue = initialValue; // Initialize with the passed value

        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 8.0),
          child: Row(
            children: [
              Icon(Icons.toggle_on, color: AppColors.textMuted),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textLight,
                  ),
                ),
              ),
              Switch(
                value: currentValue,
                onChanged: (bool value) {
                  setState(() {
                    currentValue = value;
                  });
                  showCustomDialog(
                    context: context,
                    title: "Toggle Setting (Simulated)",
                    message: "Toggling \"$title\" is simulated. Value: $value",
                  );
                },
                activeColor: AppColors.tealAccent,
                inactiveThumbColor: AppColors.textMuted,
                inactiveTrackColor: AppColors.borderDark,
              ),
            ],
          ),
        );
      },
    );
  }
}

// 11. NotificationsScreen: Displays alerts and reminders.
class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  final List<Map<String, dynamic>> _notifications = const [
    {
      "type": "Alert",
      "icon": Icons.warning,
      "color": AppColors.notificationAlert,
      "summary": "Urgent: Unusual heart rhythm detected. Consult AI Insights.",
      "timestamp": "Just now"
    },
    {
      "type": "Reminder",
      "icon": Icons.access_alarm,
      "color": AppColors.notificationReminder,
      "summary": "Medication Reminder: Take your daily dose.",
      "timestamp": "10:00 AM"
    },
    {
      "type": "Report",
      "icon": Icons.assignment,
      "color": AppColors.notificationReport,
      "summary": "Your weekly health report is ready. View analytics.",
      "timestamp": "Yesterday"
    },
    {
      "type": "Activity",
      "icon": Icons.directions_run,
      "color": AppColors.notificationActivity,
      "summary": "Great job! You reached your step goal today!",
      "timestamp": "3 hours ago"
    },
    {
      "type": "Info",
      "icon": Icons.info,
      "color": AppColors.notificationInfo,
      "summary": "New article: 'Benefits of Mindful Breathing' now available.",
      "timestamp": "2 days ago"
    },
    {
      "type": "Alert",
      "icon": Icons.warning,
      "color": AppColors.notificationAlert,
      "summary": "Caution: Blood pressure reading elevated. Monitor closely.",
      "timestamp": "Yesterday 6:00 PM"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Notifications', style: GoogleFonts.inter()),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: _notifications.length,
        itemBuilder: (context, index) {
          final notification = _notifications[index];
          return FadeTransition(
            opacity: Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: AlwaysStoppedAnimation(
                    1), // Can be replaced by a real controller for more complex animation
                curve: Interval(index * 0.1, 1.0, curve: Curves.easeOut),
              ),
            ),
            child: SlideTransition(
              position:
                  Tween<Offset>(begin: const Offset(0.5, 0), end: Offset.zero)
                      .animate(
                CurvedAnimation(
                  parent: AlwaysStoppedAnimation(
                      1), // Can be replaced by a real controller for more complex animation
                  curve: Interval(index * 0.1, 1.0, curve: Curves.easeOut),
                ),
              ),
              child: Card(
                elevation: 8,
                margin: const EdgeInsets.only(bottom: 16.0),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16.0),
                  side: BorderSide(color: AppColors.borderDark),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: notification["color"].withOpacity(0.2),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          notification["icon"],
                          color: notification["color"],
                          size: 28,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              notification["type"],
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.w600,
                                color: notification["color"],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notification["summary"],
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: AppColors.textLight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              notification["timestamp"],
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: AppColors.textMuted,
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
          );
        },
      ),
    );
  }
}

// Placeholder Screens (for navigation completeness)

// HealthResourcesScreen (Already existing, moved here for clarity)
class HealthResourcesScreen extends StatelessWidget {
  const HealthResourcesScreen({super.key});

  final List<Map<String, dynamic>> _healthTips = const [
    {
      "title": "Stay Hydrated",
      "subtitle": "Drink plenty of water daily.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Eat Balanced",
      "subtitle": "Include fruits and veggies.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Exercise Regularly",
      "subtitle": "Aim for 30 mins daily.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Quality Sleep",
      "subtitle": "Get 7-8 hours per night.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Manage Stress",
      "subtitle": "Practice mindfulness.",
      "image": "assets/images/placeholder.png"
    },
  ];

  final List<Map<String, dynamic>> _dailyReports = const [
    {
      "title": "Monday Summary",
      "subtitle": "Good activity, improved sleep.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Tuesday Insights",
      "subtitle": "Heart rate stable, try more steps.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Wednesday Progress",
      "subtitle": "Blood pressure excellent.",
      "image": "assets/images/placeholder.png"
    },
    {
      "title": "Thursday Recap",
      "subtitle": "Mindful eating, less stress.",
      "image": "assets/images/placeholder.png"
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Health Resources', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionTitle(context, Icons.lightbulb, "Health Tips"),
            _buildResourceGrid(context, _healthTips),
            const SizedBox(height: 32),
            _buildSectionTitle(context, Icons.article, "Daily Reports"),
            _buildResourceGrid(context, _dailyReports),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionTitle(BuildContext context, IconData icon, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20.0),
      child: Row(
        children: [
          Icon(icon, size: 32, color: AppColors.tealAccent),
          const SizedBox(width: 12),
          Text(
            title,
            style: GoogleFonts.inter(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.lightPurple,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildResourceGrid(
      BuildContext context, List<Map<String, dynamic>> items) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: MediaQuery.of(context).size.width > 900
            ? 3
            : MediaQuery.of(context).size.width > 600
                ? 2
                : 1,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 1.0,
      ),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20.0),
            side: const BorderSide(color: AppColors.borderDark),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Image.asset(
                  item["image"],
                  fit: BoxFit.cover,
                  width: double.infinity,
                ),
              ),
              Expanded(
                flex: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item["title"],
                        style: GoogleFonts.inter(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textLight,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item["subtitle"],
                        style: GoogleFonts.inter(
                          fontSize: 14,
                          color: AppColors.textMuted,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// AboutUsScreen (Already existing, moved here for clarity)
class AboutUsScreen extends StatelessWidget {
  const AboutUsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('About VirtualBeats', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Our Mission",
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "VirtualBeats aims to empower individuals to take control of their health by providing intuitive tools for monitoring, analyzing, and understanding their vital signs and wellness trends. We believe that informed users are healthier users.",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: AppColors.textLight,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Key Features",
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildFeatureListItem(
                        "Simulated Health Monitoring (Heart Rate, SpO2, Blood Pressure)"),
                    _buildFeatureListItem(
                        "Activity and Sleep Trend Visualization"),
                    _buildFeatureListItem("Health Tips and Daily Reports"),
                    _buildFeatureListItem(
                        "Emergency SOS & Hospital Locator (Simulated)"),
                    _buildFeatureListItem("User Profile & Settings Management"),
                    _buildFeatureListItem("Simulated BLE Device Connectivity"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Version Information",
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightPurple,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "VirtualBeats App Version: 1.0.0 (Simulated)",
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        color: AppColors.textLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "© 2025 VirtualBeats. All rights reserved.",
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),
            Card(
              elevation: 8,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Connect With Us",
                      style: GoogleFonts.inter(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.lightPurple,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        _buildSocialIcon(
                            context, Icons.handshake, "Social Media Link"),
                        const SizedBox(width: 20),
                        _buildSocialIcon(context, Icons.mail, "Contact Email"),
                        // Add more social media icons as needed
                      ],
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

  Widget _buildFeatureListItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.check_circle_outline,
              color: AppColors.tealAccent, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: GoogleFonts.inter(
                fontSize: 16,
                color: AppColors.textLight,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(BuildContext context, IconData icon, String message) {
    return IconButton(
      icon: Icon(icon, size: 40, color: AppColors.textMuted),
      onPressed: () {
        showCustomDialog(
          context: context,
          title: "Simulated Link",
          message: "$message functionality is a placeholder.",
        );
      },
    );
  }
}

// BLESimulationScreen (Already existing, moved here for clarity)
class BLESimulationScreen extends StatefulWidget {
  const BLESimulationScreen({super.key});

  @override
  State<BLESimulationScreen> createState() => _BLESimulationScreenState();
}

class _BLESimulationScreenState extends State<BLESimulationScreen> {
  bool _isScanning = false;
  List<Map<String, dynamic>> _foundDevices = [];
  Map<String, dynamic>? _connectedDevice;
  double _liveHeartRate = 0;
  double _liveSpO2 = 0;
  Timer? _dataTimer;

  @override
  void dispose() {
    _dataTimer?.cancel(); // Cancel timer when widget is disposed
    super.dispose();
  }

  Future<void> _startScan() async {
    setState(() {
      _isScanning = true;
      _foundDevices = [];
      _connectedDevice = null;
      _liveHeartRate = 0;
      _liveSpO2 = 0;
    });

    // Request Bluetooth permissions (conceptual)
    var status = await Permission.bluetoothScan.request();
    if (status.isGranted) {
      // Simulate scanning for devices
      await Future.delayed(const Duration(seconds: 3));
      if (mounted) {
        setState(() {
          _foundDevices = [
            {
              "id": "DEV-001",
              "name": "HR Monitor Pro",
              "type": "Heart Rate",
              "battery": "85%"
            },
            {
              "id": "DEV-002",
              "name": "Pulse Ox 3000",
              "type": "SpO2",
              "battery": "92%"
            },
            {
              "id": "DEV-003",
              "name": "Smart Scale X",
              "type": "Weight",
              "battery": "70%"
            },
          ];
          _isScanning = false;
        });
      }
    } else {
      if (mounted) {
        showCustomDialog(
          context: context,
          title: "Permission Denied",
          message:
              "Bluetooth scan permission denied. Please enable it in settings.",
        );
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  Future<void> _connectDevice(Map<String, dynamic> device) async {
    showCustomDialog(
      context: context,
      title: "Connecting...",
      message: "Attempting to connect to ${device['name']}...",
    );
    await Future.delayed(
        const Duration(seconds: 2)); // Simulate connection time

    if (mounted) {
      setState(() {
        _connectedDevice = device;
        _liveHeartRate = AppUtils.generateCurrentVital(60, 100);
        _liveSpO2 = AppUtils.generateCurrentVital(95, 100);
      });
      // Start simulating live data updates
      _dataTimer = Timer.periodic(const Duration(seconds: 2), (timer) {
        if (mounted && _connectedDevice != null) {
          setState(() {
            _liveHeartRate = AppUtils.generateCurrentVital(60, 100);
            _liveSpO2 = AppUtils.generateCurrentVital(95, 100);
          });
        }
      });
      if (context.mounted)
        Navigator.of(context).pop(); // Close connecting dialog
      if (context.mounted)
        showCustomDialog(
          context: context,
          title: "Connection Successful",
          message: "Successfully connected to ${device['name']}!",
        );
    }
  }

  Future<void> _disconnectDevice() async {
    showCustomDialog(
      context: context,
      title: "Disconnect Device",
      message:
          "Are you sure you want to disconnect from ${_connectedDevice!['name']}?",
      showCancel: true,
      onConfirm: () async {
        await Future.delayed(
            const Duration(seconds: 1)); // Simulate disconnection
        if (mounted) {
          setState(() {
            _connectedDevice = null;
            _liveHeartRate = 0;
            _liveSpO2 = 0;
            _dataTimer?.cancel(); // Stop the data timer
          });
          showCustomDialog(
            context: context,
            title: "Disconnected",
            message: "Device disconnected successfully.",
          );
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Device Connectivity', style: GoogleFonts.inter()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              elevation: 10,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20.0),
                side: const BorderSide(color: AppColors.borderDark),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.bluetooth,
                            size: 32, color: AppColors.tealAccent),
                        const SizedBox(width: 12),
                        Text(
                          "BLE Device Integration (Simulated)",
                          style: GoogleFonts.inter(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.lightPurple,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "This section simulates connecting to external health monitoring devices via Bluetooth Low Energy (BLE). Actual BLE hardware integration is not supported in this web demo.",
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (_connectedDevice == null)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          onPressed: _isScanning ? null : _startScan,
                          icon: _isScanning
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.bluetooth_searching,
                                  color: Colors.white),
                          label: Text(
                            _isScanning
                                ? 'Scanning for Devices...'
                                : 'Scan for Devices',
                            style: GoogleFonts.inter(
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.accentPurple,
                            shadowColor:
                                AppColors.accentPurple.withOpacity(0.5),
                          ),
                        ),
                      ),
                    if (_isScanning && _foundDevices.isEmpty)
                      Padding(
                        padding: const EdgeInsets.only(top: 20.0),
                        child: Center(
                          child: Text(
                            "Searching for devices...",
                            style:
                                GoogleFonts.inter(color: AppColors.textMuted),
                          ),
                        ),
                      ),
                    if (_foundDevices.isNotEmpty && _connectedDevice == null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            "Found Devices:",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textLight,
                            ),
                          ),
                          const SizedBox(height: 12),
                          ListView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            itemCount: _foundDevices.length,
                            itemBuilder: (context, index) {
                              final device = _foundDevices[index];
                              return Card(
                                margin: const EdgeInsets.only(bottom: 12),
                                elevation: 5,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  side: const BorderSide(
                                      color: AppColors.borderDark),
                                ),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 16, vertical: 8),
                                  leading: const Icon(Icons.devices_other,
                                      color: AppColors.tealAccent),
                                  title: Text(
                                    device['name'],
                                    style: GoogleFonts.inter(
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.textLight),
                                  ),
                                  subtitle: Text(
                                    "Type: ${device['type']} | Battery: ${device['battery']}",
                                    style: GoogleFonts.inter(
                                        color: AppColors.textMuted,
                                        fontSize: 13),
                                  ),
                                  trailing: ElevatedButton(
                                    onPressed: () => _connectDevice(device),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AppColors.tealAccent,
                                      shape: RoundedRectangleBorder(
                                          borderRadius:
                                              BorderRadius.circular(8)),
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 8),
                                      elevation: 3,
                                    ),
                                    child: Text(
                                      'Connect',
                                      style: GoogleFonts.inter(
                                          color: Colors.white, fontSize: 14),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                    if (_connectedDevice != null)
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 24),
                          Text(
                            "Connected Device:",
                            style: GoogleFonts.inter(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                              color: AppColors.greenAccent,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Card(
                            elevation: 8,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                              side: const BorderSide(
                                  color: AppColors.greenAccent),
                            ),
                            color: AppColors.greenAccent.withOpacity(0.1),
                            child: Padding(
                              padding: const EdgeInsets.all(16.0),
                              child: Column(
                                children: [
                                  ListTile(
                                    leading: const Icon(
                                        Icons.bluetooth_connected,
                                        color: AppColors.greenAccent,
                                        size: 32),
                                    title: Text(
                                      _connectedDevice!['name'],
                                      style: GoogleFonts.inter(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                          color: AppColors.textLight),
                                    ),
                                    subtitle: Text(
                                      "Type: ${_connectedDevice!['type']} | Battery: ${_connectedDevice!['battery']}",
                                      style: GoogleFonts.inter(
                                          color: AppColors.textMuted,
                                          fontSize: 14),
                                    ),
                                    trailing: IconButton(
                                      icon: const Icon(Icons.power_off,
                                          color: AppColors.redAccent, size: 32),
                                      onPressed: _disconnectDevice,
                                      tooltip: "Disconnect",
                                    ),
                                  ),
                                  const Divider(color: AppColors.borderDark),
                                  const SizedBox(height: 16),
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceAround,
                                    children: [
                                      Column(
                                        children: [
                                          Text(
                                            "Heart Rate",
                                            style: GoogleFonts.inter(
                                                color: AppColors.textMuted,
                                                fontSize: 14),
                                          ),
                                          Text(
                                            "${_liveHeartRate.toInt()} bpm",
                                            style: GoogleFonts.inter(
                                              fontSize: 32,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.redAccent,
                                            ),
                                          ),
                                        ],
                                      ),
                                      Column(
                                        children: [
                                          Text(
                                            "SpO2",
                                            style: GoogleFonts.inter(
                                                color: AppColors.textMuted,
                                                fontSize: 14),
                                          ),
                                          Text(
                                            "${_liveSpO2.toStringAsFixed(1)}%",
                                            style: GoogleFonts.inter(
                                              fontSize: 32,
                                              fontWeight: FontWeight.bold,
                                              color: AppColors.blueAccent,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    "Real-time data streaming (simulated)",
                                    style: GoogleFonts.inter(
                                        color: AppColors.textMuted,
                                        fontSize: 12),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
}
