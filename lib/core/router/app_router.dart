import 'package:go_router/go_router.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/register_page.dart';
import '../../features/lessons/presentation/pages/lessons_list_page.dart';
import '../../features/lessons/presentation/pages/lesson_detail_page.dart';
import '../../features/notes/presentation/pages/notes_page.dart';
import '../../features/profile/presentation/pages/profile_page.dart';
import '../../features/splash/presentation/pages/splash_page.dart';

class AppRouter {
  static final GoRouter router = GoRouter(
    initialLocation: '/splash',
    redirect: (context, state) {
      final authState = context.read<AuthBloc>().state;
      final isLoggedIn = authState is AuthAuthenticated;
      final isLoggingIn = state.uri.path == '/login' || state.uri.path == '/register';
      
      // If user is not logged in and not on auth pages, redirect to login
      if (!isLoggedIn && !isLoggingIn && state.uri.path != '/splash') {
        return '/login';
      }
      
      // If user is logged in and on auth pages, redirect to home
      if (isLoggedIn && isLoggingIn) {
        return '/lessons';
      }
      
      return null;
    },
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashPage(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterPage(),
      ),
      GoRoute(
        path: '/lessons',
        builder: (context, state) => const LessonsListPage(),
        routes: [
          GoRoute(
            path: '/:lessonId',
            builder: (context, state) {
              final lessonId = state.pathParameters['lessonId']!;
              return LessonDetailPage(lessonId: lessonId);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/notes',
        builder: (context, state) => const NotesPage(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfilePage(),
      ),
    ],
  );
}