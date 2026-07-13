import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/date_symbol_data_local.dart';

// Theme & Providers
import 'theme/app_theme.dart';
import 'providers/app_state.dart';

// Screens
import 'screens/auth/start_screen.dart';
import 'screens/home/home_screen.dart';
import 'screens/community/community_screen.dart';
import 'screens/item/register_item_screen.dart';
import 'screens/rental/rental_management_screen.dart';
import 'screens/mypage/mypage_screen.dart';
import 'screens/item/item_detail_screen.dart';
import 'screens/item/reservation_screen.dart';
import 'screens/chat/chat_screen.dart';
import 'screens/dispute/report_dispute_screen.dart';
import 'screens/report/esg_report_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize Korean date formatting locale for calendar & chat times
  await initializeDateFormatting('ko', null);
  
  runApp(
    ChangeNotifierProvider(
      create: (_) => AppState(),
      child: const EsgShareApp(),
    ),
  );
}

class EsgShareApp extends StatelessWidget {
  const EsgShareApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '초록나눔 - ESG 로컬 공유 플랫폼',
      theme: AppTheme.lightTheme,
      debugShowCheckedModeBanner: false,
      initialRoute: '/',
      routes: {
        '/': (context) => const StartScreen(),
        '/home_layout': (context) => const HomeLayout(),
        '/item_detail': (context) => const ItemDetailScreen(),
        '/reservation': (context) => const ReservationScreen(),
        '/chat_room': (context) => const ChatScreen(),
        '/register_item': (context) => const RegisterItemScreen(),
        '/report_dispute': (context) => const ReportDisputeScreen(),
        '/esg_report': (context) => const EsgReportScreen(),
      },
    );
  }
}

// Scaffold Layout wrapper with Bottom Navigation Bar
class HomeLayout extends StatefulWidget {
  const HomeLayout({super.key});

  @override
  State<HomeLayout> createState() => _HomeLayoutState();
}

class _HomeLayoutState extends State<HomeLayout> {
  int _currentIndex = 0;
  bool _initializedArguments = false;

  final List<Widget> _screens = [
    const HomeScreen(),
    const CommunityScreen(),
    const RegisterItemScreen(),
    const RentalManagementScreen(),
    const MyPageScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    // Handle tab routing from other pages (e.g. redirecting from payment complete dialog)
    if (!_initializedArguments) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is int) {
        _currentIndex = args;
      }
      _initializedArguments = true;
    }

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home, color: AppTheme.primaryForest),
            label: '홈',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.forum_outlined),
            activeIcon: Icon(Icons.forum, color: AppTheme.primaryForest),
            label: '커뮤니티',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add_circle_outline),
            activeIcon: Icon(Icons.add_circle, color: AppTheme.primaryForest),
            label: '등록',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long, color: AppTheme.primaryForest),
            label: '대여내역',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person, color: AppTheme.primaryForest),
            label: 'MY',
          ),
        ],
      ),
    );
  }
}
