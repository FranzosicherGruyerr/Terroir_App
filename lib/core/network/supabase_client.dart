import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseClientManager {
  static const String supabaseUrl = 'https://efxhfjyyekmixwebckol.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImVmeGhmanl5ZWttaXh3ZWJja29sIiwicm9sZSI6ImFub24iLCJpYXQiOjE3Njg0NjgxMjMsImV4cCI6MjA4NDA0NDEyM30.GTbXl0Eo2MPlxEtNeeBD5HH0wHczDJURCJ6EmexQ8eA';

  static Future<void> initialize() async {
    await Supabase.initialize(
      url: supabaseUrl,
      anonKey: supabaseAnonKey,
    );
  }

  static SupabaseClient get client => Supabase.instance.client;
}
