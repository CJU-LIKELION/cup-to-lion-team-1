import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StartScreen> createState() => _StartScreenState();
}

class _StartScreenState extends State<StartScreen> {
  bool _phoneVerified = false;
  bool _gpsVerified = false;
  bool _isGpsChecking = false;

  // ─── 시연용: 즉시 홈으로 이동 ───────────────────────────────────
  void _goHome() {
    Navigator.pushReplacementNamed(context, '/home_layout');
  }

  void _simulateGpsVerification() {
    setState(() => _isGpsChecking = true);
    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      setState(() {
        _isGpsChecking = false;
        _gpsVerified = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('📍 GPS 동네 인증 성공: 서울특별시 역삼1동'),
          backgroundColor: AppTheme.secondaryEmerald,
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    // 시연 모드 – 항상 활성화
    const bool canStart = true;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),

              // ── 브랜드 로고 ──────────────────────────────────────
              Center(
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryForest.withOpacity(0.1),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.eco_outlined,
                        size: 60,
                        color: AppTheme.primaryForest,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Text(
                      '초록나눔',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                            fontSize: 32,
                            color: AppTheme.primaryForest,
                            fontWeight: FontWeight.w900,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '사용하지 않는 물건, 동네에서 함께 써요',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppTheme.secondaryEmerald.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        '🎯 시연 모드 – 버튼을 눌러 바로 시작하세요',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppTheme.secondaryEmerald,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),

              // ── 소셜 로그인 (시연: 클릭 즉시 홈 이동) ─────────────
              ElevatedButton(
                onPressed: _goHome,   // ← 시연용
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFEE500),
                  foregroundColor: Colors.black87,
                  elevation: 0,
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.chat_bubble, size: 20),
                    SizedBox(width: 10),
                    Text('카카오로 시작하기'),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              OutlinedButton(
                onPressed: _goHome,   // ← 시연용
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppTheme.textDark,
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.apple, size: 22),
                    SizedBox(width: 10),
                    Text('네이버 / Apple 로그인'),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // ── 안전 거래 인증 (시연: 체크박스 클릭 가능, 비활성화 안 됨) ─
              Text(
                '안전 거래 인증',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Container(
                decoration: AppTheme.glassDeco,
                child: CheckboxListTile(
                  title: const Text(
                    '휴대폰 본인인증 (먹튀 방지)',
                    style: TextStyle(
                        fontWeight: FontWeight.w600, fontSize: 14),
                  ),
                  subtitle:
                      const Text('신뢰할 수 있는 대여 문화를 위해 본인인증을 진행합니다.'),
                  value: _phoneVerified,
                  activeColor: AppTheme.primaryForest,
                  onChanged: (val) {
                    setState(() => _phoneVerified = val ?? false);
                  },
                ),
              ),
              const SizedBox(height: 20),

              // ── GPS 동네 인증 ─────────────────────────────────────
              Text(
                'GPS 동네 인증',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  children: [
                    // 지도 목업
                    Container(
                      height: 100,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryForest.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: _isGpsChecking
                            ? const CircularProgressIndicator(
                                color: AppTheme.primaryForest)
                            : Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16, vertical: 8),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: const [
                                    BoxShadow(
                                      color: Colors.black12,
                                      blurRadius: 4,
                                    )
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    const Icon(Icons.my_location,
                                        size: 16,
                                        color: AppTheme.primaryForest),
                                    const SizedBox(width: 8),
                                    Text(
                                      _gpsVerified
                                          ? '역삼1동 인증됨 ✅'
                                          : '현재 위치인증 필요',
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13),
                                    ),
                                  ],
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Checkbox(
                          value: _gpsVerified,
                          activeColor: AppTheme.primaryForest,
                          onChanged: (val) {
                            if (val == true) {
                              _simulateGpsVerification();
                            } else {
                              setState(() => _gpsVerified = false);
                            }
                          },
                        ),
                        const Expanded(
                          child: Text(
                            '실제 거주 지역만 참여 가능 (GPS 검증)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 40),

              // ── CTA 버튼 (시연: 항상 활성, 클릭 즉시 홈 이동) ────────
              Container(
                decoration: AppTheme.greenGradientDeco,
                child: ElevatedButton(
                  onPressed: _goHome,   // ← 시연용: 조건 없이 항상 이동
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    foregroundColor: Colors.white,
                    shadowColor: Colors.transparent,
                    elevation: 4,
                  ),
                  child: const Text('동네 인증하고 시작  →'),
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }
}
