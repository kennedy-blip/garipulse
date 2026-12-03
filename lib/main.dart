import 'package:flutter/material.dart';
import 'screens/app_shell.dart';
import 'theme/app_theme.dart';
void main(){WidgetsFlutterBinding.ensureInitialized();runApp(const GariPulseApp());}
class GariPulseApp extends StatefulWidget {const GariPulseApp({super.key});@override State<GariPulseApp> createState()=>_GariPulseAppState();}
class _GariPulseAppState extends State<GariPulseApp>{
 PulseTheme theme=PulseTheme.obsidian;
 @override Widget build(BuildContext context)=>MaterialApp(title:'GariPulse',debugShowCheckedModeBanner:false,theme:AppTheme.data(theme),home:AppShell(theme:theme,onThemeChanged:(v)=>setState(()=>theme=v)));
}
