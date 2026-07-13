import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';

class EsgReportScreen extends StatelessWidget {
  const EsgReportScreen({super.key});

  void _showChallengeDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Row(
            children: [
              Icon(Icons.emoji_events, color: Colors.amber),
              SizedBox(width: 8),
              Text('이달의 친환경 챌린지', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildChallengeItem(
                Icons.handshake,
                '공구/장비 공유 3회',
                '완료 시 500P 추가 적립',
                0.66,
              ),
              const SizedBox(height: 12),
              _buildChallengeItem(
                Icons.local_shipping,
                '도보/자전거 직거래 실천',
                '완료 시 탄소 뱃지 획득',
                1.0,
              ),
              const SizedBox(height: 12),
              _buildChallengeItem(
                Icons.volunteer_activism,
                '안 쓰는 물건 나눔 1회',
                '완료 시 매너온도 +1도',
                0.0,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기', style: TextStyle(color: AppTheme.primaryForest, fontWeight: FontWeight.bold)),
            )
          ],
        );
      },
    );
  }

  Widget _buildChallengeItem(IconData icon, String title, String bonus, double progress) {
    final isDone = progress >= 1.0;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Icon(icon, color: isDone ? AppTheme.secondaryEmerald : AppTheme.primaryForest, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text(bonus, style: TextStyle(color: Colors.grey.shade500, fontSize: 11)),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: progress,
                    backgroundColor: Colors.grey.shade200,
                    color: isDone ? AppTheme.secondaryEmerald : AppTheme.primaryForest,
                    minHeight: 6,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          if (isDone)
            const Icon(Icons.check_circle, color: AppTheme.secondaryEmerald, size: 20)
          else
            Text('${(progress * 100).toInt()}%', style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey)),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('마이 ESG 리포트'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Carbon Savings & Financial Savings Cards (Side-by-side)
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: AppTheme.glassDeco,
                    child: Column(
                      children: [
                        Text(
                          '${appState.carbonReduction.toStringAsFixed(1)}kg',
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.primaryForest,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          '누적 탄소 절감 (CO₂)',
                          style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    decoration: AppTheme.glassDeco,
                    child: Column(
                      children: [
                        Text(
                          '₩${_formatPrice(appState.moneySaved)}',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w900,
                            color: AppTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 10),
                        const Text(
                          '절약한 금액',
                          style: TextStyle(fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // 2. Share & Rent Count Card
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.01),
                    blurRadius: 10,
                  )
                ],
              ),
              child: Column(
                children: [
                  Text(
                    '공유 ${appState.shareCount}회  ·  대여 ${appState.rentCount}회',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: AppTheme.primaryForest,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    '나의 순환경제 참여 현황',
                    style: TextStyle(fontSize: 13, color: Colors.grey),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 28),

            // 3. Neighborhood Rank Leaderboard
            Row(
              children: [
                const Icon(Icons.emoji_events, color: Colors.amber, size: 24),
                const SizedBox(width: 8),
                Text(
                  '우리 동네 이번 달 랭킹',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade100),
              ),
              child: Column(
                children: appState.leaderboard.map((user) {
                  final isMe = user['isMe'];

                  return Container(
                    margin: const EdgeInsets.symmetric(vertical: 6),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    decoration: BoxDecoration(
                      color: isMe ? AppTheme.primaryForest.withOpacity(0.06) : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                      border: isMe ? Border.all(color: AppTheme.primaryForest.withOpacity(0.2)) : null,
                    ),
                    child: Row(
                      children: [
                        // Rank Circle
                        Container(
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: isMe ? AppTheme.primaryForest : Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: Text(
                              '${user['rank']}',
                              style: TextStyle(
                                color: isMe ? Colors.white : AppTheme.textDark,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        // User Name
                        Text(
                          user['name'],
                          style: TextStyle(
                            fontWeight: isMe ? FontWeight.w800 : FontWeight.w600,
                            fontSize: 14,
                            color: isMe ? AppTheme.primaryForest : AppTheme.textDark,
                          ),
                        ),
                        const Spacer(),
                        // Carbon Score
                        Text(
                          '${user['score'].toStringAsFixed(1)}kg',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                            color: isMe ? AppTheme.primaryForest : Colors.grey.shade700,
                          ),
                        ),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 28),

            // 4. Monthly Challenge Action Banner
            InkWell(
              onTap: () => _showChallengeDialog(context),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 18),
                decoration: BoxDecoration(
                  border: Border.all(color: AppTheme.primaryForest, width: 1.5, style: BorderStyle.solid),
                  borderRadius: BorderRadius.circular(16),
                  color: AppTheme.primaryForest.withOpacity(0.02),
                ),
                child: const Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.flash_on, color: AppTheme.primaryForest, size: 20),
                      SizedBox(width: 8),
                      Text(
                        '이번 달 챌린지 참여하기',
                        style: TextStyle(
                          color: AppTheme.primaryForest,
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }
}
