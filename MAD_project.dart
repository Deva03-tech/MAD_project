import 'package:flutter/material.dart';
import 'dart:math';
import 'dart:async';
import 'package:flutter/services.dart';
import 'dart:ui';
import 'package:device_preview/device_preview.dart';
void main() {
runApp(DevicePreview(
 enabled: true,
 builder: (context) => const BreathingApp(),
));
}
class BreathingApp extends StatelessWidget {
const BreathingApp({super.key});
@override
Widget build(BuildContext context) {
return MaterialApp(
title: 'Breathify',
theme: ThemeData(
primarySwatch: Colors.indigo,
useMaterial3: true,
brightness: Brightness.dark,
),
home: const BreathingVisualizer(),
debugShowCheckedModeBanner: false,
useInheritedMediaQuery: true,
locale: DevicePreview.locale(context),
builder: DevicePreview.appBuilder,
);
}
}
class BreathingTechnique {
final String name;
final String description;
final int inhaleSeconds;
final int hold1Seconds;
final int exhaleSeconds;
final int hold2Seconds;
final Color color;
BreathingTechnique({
required this.name,
required this.description,
required this.inhaleSeconds,
required this.hold1Seconds,
required this.exhaleSeconds,
required this.hold2Seconds,
required this.color,
});
int get totalCycleSeconds =>
inhaleSeconds + hold1Seconds + exhaleSeconds + hold2Seconds;
}
class BreathingVisualizer extends StatefulWidget {
const BreathingVisualizer({super.key});
@override
State<BreathingVisualizer> createState() => _BreathingVisualizerState();
}
class _BreathingVisualizerState extends State<BreathingVisualizer>
with SingleTickerProviderStateMixin {
late AnimationController _animationController;
late Animation<double> _scaleAnimation;
BreathingTechnique _currentTechnique = _techniques[0];
String _currentPhase = "Ready";
int _cycleCount = 0;
Timer? _phaseTimer;
Timer? _vibrationTimer;
bool _isActive = false;
int _phaseSecondsRemaining = 0;
static final List<BreathingTechnique> _techniques = [
BreathingTechnique(
name: " Box Breathing",
description: "Equal duration - Navy SEALs technique for focus",
inhaleSeconds: 4,
hold1Seconds: 4,
exhaleSeconds: 4,
hold2Seconds: 4,
color: Colors.blue,
),
BreathingTechnique(
name: " 4-7-8 Relaxation",
description: "Natural tranquilizer for the nervous system",
inhaleSeconds: 4,
hold1Seconds: 7,
exhaleSeconds: 8,
hold2Seconds: 0,
color: Colors.green,
),
BreathingTechnique(
name: " Wim Hof",
description: "Energizing breath for focus and immunity",
inhaleSeconds: 2,
hold1Seconds: 0,
exhaleSeconds: 3,
hold2Seconds: 0,
color: Colors.orange,
),
BreathingTechnique(
name: " Deep Sleep",
description: "Slow breathing for relaxation",
inhaleSeconds: 5,
hold1Seconds: 0,
exhaleSeconds: 8,
hold2Seconds: 0,
color: Colors.purple,
),
BreathingTechnique(
name: " Equal Breathing",
description: "Balance mind and body",
inhaleSeconds: 5,
hold1Seconds: 0,
exhaleSeconds: 5,
hold2Seconds: 0,
color: Colors.teal,
),
];
@override
void initState() {
super.initState();
_animationController = AnimationController(
vsync: this,
duration: Duration(seconds: _currentTechnique.totalCycleSeconds),
);
_scaleAnimation = Tween<double>(begin: 0.3, end: 1.0).animate(
CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
);
_animationController.addStatusListener((status) {
if (status == AnimationStatus.completed) {
if (_isActive) {
setState(() {
_cycleCount++;
});
_animationController.reset();
_animationController.forward();
}
}
});
}
void _startBreathing() {
setState(() {
_isActive = true;
_cycleCount = 0;
_currentPhase = "Inhale";
});
_animationController.forward();
_startPhaseTimer();
_keepScreenOn(true);
}
void _stopBreathing() {
setState(() {
_isActive = false;
_currentPhase = "Paused";
_phaseSecondsRemaining = 0;
});
_phaseTimer?.cancel();
_vibrationTimer?.cancel();
_animationController.stop();
_keepScreenOn(false);
}
void _startPhaseTimer() {
_phaseTimer?.cancel();
final phases = _getPhaseSequence();
int phaseIndex = 0;
void runPhase() {
if (!_isActive) return;
final phase = phases[phaseIndex % phases.length];
setState(() {
_currentPhase = phase['name'];
_phaseSecondsRemaining = phase['duration'];
});
_vibrateForPhase(phase['name']);
_phaseTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
if (!_isActive) {
timer.cancel();
return;
}
setState(() {
if (_phaseSecondsRemaining > 0) {
_phaseSecondsRemaining--;
}
});
if (_phaseSecondsRemaining == 0) {
timer.cancel();
phaseIndex++;
runPhase();
}
});
}
runPhase();
}
List<Map<String, dynamic>> _getPhaseSequence() {
final tech = _currentTechnique;
List<Map<String, dynamic>> phases = [];
if (tech.inhaleSeconds > 0) {
phases.add({'name': ' Inhale', 'duration': tech.inhaleSeconds});
}
if (tech.hold1Seconds > 0) {
phases.add({'name': ' Hold', 'duration': tech.hold1Seconds});
}
if (tech.exhaleSeconds > 0) {
phases.add({'name': ' Exhale', 'duration': tech.exhaleSeconds});
}
if (tech.hold2Seconds > 0) {
phases.add({'name': ' Hold', 'duration': tech.hold2Seconds});
}
return phases;
}
void _vibrateForPhase(String phaseName) {
// Haptic feedback for each phase
switch (phaseName) {
case ' Inhale':
HapticFeedback.lightImpact();
break;
case ' Exhale':
HapticFeedback.mediumImpact();
break;
case ' Hold':
HapticFeedback.selectionClick();
break;
}
}
void _keepScreenOn(bool keepOn) {
// In a real app, you'd use Wakelock package
// For now, we'll just note it
debugPrint('Screen keep on: $keepOn');
}
String _getPhaseInstruction() {
switch (_currentPhase) {
case ' Inhale':
return 'Breathe in slowly...';
case ' Exhale':
return 'Release gently...';
case ' Hold':
return 'Hold your breath...';
default:
return _currentPhase;
}
}
@override
void dispose() {
_phaseTimer?.cancel();
_vibrationTimer?.cancel();
_animationController.dispose();
super.dispose();
}
@override
Widget build(BuildContext context) {
return Scaffold(
body: Container(
decoration: BoxDecoration(
gradient: LinearGradient(
begin: Alignment.topCenter,
end: Alignment.bottomCenter,
colors: [
_currentTechnique.color.withOpacity(0.3),
Colors.black,
],
),
),
child: SafeArea(
child: Column(
children: [
// Header
Padding(
padding: const EdgeInsets.all(20),
child: Row(
mainAxisAlignment: MainAxisAlignment.spaceBetween,
children: [
Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
_currentTechnique.name,
style: const TextStyle(
fontSize: 20,
fontWeight: FontWeight.bold,
),
),
const SizedBox(height: 4),
Text(
_currentTechnique.description,
style: TextStyle(
fontSize: 12,
color: Colors.grey[400],
),
),
],
),
if (_isActive)
Container(
padding: const EdgeInsets.all(8),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.1),
borderRadius: BorderRadius.circular(20),
),
child: Text(
'Cycle: $_cycleCount',
style: const TextStyle(
fontWeight: FontWeight.bold,
),
),
),
],
),
),
// Breathing Circle
Expanded(
child: Center(
child: AnimatedBuilder(
animation: _scaleAnimation,
builder: (context, child) {
return TweenAnimationBuilder(
tween: Tween<double>(
begin: 0.3,
end: _currentPhase.contains('Inhale') ? 1.0 : 0.3,
),
duration: const Duration(milliseconds: 300),
builder: (context, value, child) {
return Transform.scale(
scale: _isActive ? _scaleAnimation.value : value,
child: Container(
width: 250,
height: 250,
decoration: BoxDecoration(
shape: BoxShape.circle,
gradient: RadialGradient(
colors: [
_currentTechnique.color,
_currentTechnique.color.withOpacity(0.3),
Colors.transparent,
],
stops: const [0.3, 0.6, 1.0],
),
boxShadow: [
BoxShadow(
color: _currentTechnique.color.withOpacity(0.5),
blurRadius: 30,
spreadRadius: 10,
),
],
),
child: Center(
child: Column(
mainAxisAlignment: MainAxisAlignment.center,
children: [
Text(
_currentPhase,
style: const TextStyle(
fontSize: 28,
fontWeight: FontWeight.bold,
color: Colors.white,
),
),
const SizedBox(height: 10),
if (_phaseSecondsRemaining > 0)
Container(
padding: const EdgeInsets.symmetric(
horizontal: 12,
vertical: 6,
),
decoration: BoxDecoration(
color: Colors.black.withOpacity(0.5),
borderRadius: BorderRadius.circular(20),
),
child: Text(
'$_phaseSecondsRemaining',
style: const TextStyle(
fontSize: 32,
fontWeight: FontWeight.bold,
fontFeatures: [FontFeature.tabularFigures()],
),
),
),
],
),
),
),
);
},
);
},
),
),
),
// Instruction Text
Padding(
padding: const EdgeInsets.all(20),
child: Text(
_isActive ? _getPhaseInstruction() : "Tap Start to begin",
style: TextStyle(
fontSize: 18,
color: Colors.grey[300],
fontStyle: FontStyle.italic,
),
textAlign: TextAlign.center,
),
),
// Control Buttons
Padding(
padding: const EdgeInsets.all(20),
child: Row(
mainAxisAlignment: MainAxisAlignment.center,
children: [
if (!_isActive)
ElevatedButton.icon(
onPressed: _startBreathing,
icon: const Icon(Icons.play_arrow),
label: const Text('Start'),
style: ElevatedButton.styleFrom(
backgroundColor: _currentTechnique.color,
padding: const EdgeInsets.symmetric(
horizontal: 30,
vertical: 15,
),
textStyle: const TextStyle(fontSize: 18),
),
),
if (_isActive)
ElevatedButton.icon(
onPressed: _stopBreathing,
icon: const Icon(Icons.stop),
label: const Text('Stop'),
style: ElevatedButton.styleFrom(
backgroundColor: Colors.red,
padding: const EdgeInsets.symmetric(
horizontal: 30,
vertical: 15,
),
textStyle: const TextStyle(fontSize: 18),
),
),
const SizedBox(width: 20),
if (!_isActive)
PopupMenuButton<BreathingTechnique>(
onSelected: (technique) {
setState(() {
_currentTechnique = technique;
_animationController.duration = Duration(
seconds: technique.totalCycleSeconds,
);
});
},
itemBuilder: (context) {
return _techniques.map((technique) {
return PopupMenuItem(
value: technique,
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(technique.name),
Text(
technique.description,
style: const TextStyle(
fontSize: 10,
color: Colors.grey,
),
),
],
),
);
}).toList();
},
child: Container(
padding: const EdgeInsets.all(12),
decoration: BoxDecoration(
color: Colors.white.withOpacity(0.1),
borderRadius: BorderRadius.circular(30),
),
child: const Icon(Icons.change_circle),
),
),
],
),
),
// Stats Footer
if (_isActive)
Padding(
padding: const EdgeInsets.all(20),
child: LinearProgressIndicator(
value: _animationController.value,
backgroundColor: Colors.white.withOpacity(0.2),
valueColor: AlwaysStoppedAnimation(_currentTechnique.color),
),
),
// Developer Info
Padding(
padding: const EdgeInsets.all(10),
child: Text(
'Developed by Satram Devaashish\nRoll No: 160124737194',
textAlign: TextAlign.center,
style: TextStyle(
fontSize: 12,
color: Colors.grey[400],
),
),
),
],
),
),
),
);}}
