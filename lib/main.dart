import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'app/gharfix_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Supabase.initialize(
    url: 'https://ufqxktwbobxppdfbqtys.supabase.co',
    publishableKey: 'sb_publishable_gu0b1M57L1dzZvaRzY7qVQ_rCcrXfdF',
  );
  runApp(const GharFixApp());
}
