import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://pzbfhkyndgcrgovcnmli.supabase.co',
    anonKey: 'sb_publishable__cnoT5wrafpEbCczJ7Rq9A_juzO7O9z',
  );

  

  runApp(const MacroSenseApp());
}

