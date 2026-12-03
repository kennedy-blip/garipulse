import 'package:flutter/material.dart';
enum PulseTheme { obsidian,daylight,stage }
class AppTheme {
  static ThemeData data(PulseTheme mode) {
    final dark=mode!=PulseTheme.daylight,accent=mode==PulseTheme.daylight?const Color(0xff087f5b):const Color(0xffffb547);
    final surface=mode==PulseTheme.daylight?Colors.white:const Color(0xff1c2933);
    return ThemeData(useMaterial3:true,brightness:dark?Brightness.dark:Brightness.light,colorScheme:ColorScheme.fromSeed(seedColor:accent,brightness:dark?Brightness.dark:Brightness.light),scaffoldBackgroundColor:mode==PulseTheme.daylight?const Color(0xffedf3f5):const Color(0xff101820),cardTheme:CardThemeData(color:surface.withValues(alpha:.88),elevation:0,shape:RoundedRectangleBorder(borderRadius:BorderRadius.circular(20),side:BorderSide(color:accent.withValues(alpha:.2)))),inputDecorationTheme:InputDecorationTheme(filled:true,border:OutlineInputBorder(borderRadius:BorderRadius.circular(14),borderSide:BorderSide.none)));
  }
}
