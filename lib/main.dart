import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/init/theme/app_theme.dart';
import 'features/auth/presentation/login_screen.dart';
import 'features/auth/presentation/register_screen.dart';
import 'features/notes/presentation/notes_list_screen.dart';
import 'features/notes/presentation/create_note_screen.dart';
import 'features/notes/presentation/note_detail_screen.dart';
import 'features/categories/presentation/manage_categories_screen.dart';
import 'features/tags/presentation/manage_tags_screen.dart';
import 'product/models/note.dart';

void main() {
  runApp(const ProviderScope(child: MyApp()));
}

// Router Configuration
final _router = GoRouter(
  initialLocation: '/login',
  routes: [
    GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
    GoRoute(
      path: '/register',
      builder: (context, state) => const RegisterScreen(),
    ),
    GoRoute(
      path: '/home',
      builder: (context, state) => const NotesListScreen(),
    ),
    GoRoute(
      path: '/create-note',
      builder: (context, state) => const CreateNoteScreen(),
    ),
    GoRoute(
      path: '/note-detail',
      builder: (context, state) {
        final note = state.extra as Note;
        return NoteDetailScreen(note: note);
      },
    ),
    GoRoute(
      path: '/manage-categories',
      builder: (context, state) => const ManageCategoriesScreen(),
    ),
    GoRoute(
      path: '/manage-tags',
      builder: (context, state) => const ManageTagsScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      debugShowCheckedModeBanner: false,
      title: 'User Based Notes',
      theme: AppTheme.lightTheme,
      routerConfig: _router,
    );
  }
}
