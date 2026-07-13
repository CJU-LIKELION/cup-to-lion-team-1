import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';

class MyPageScreen extends StatelessWidget {
  const MyPageScreen({super.key});

  void _showBadgeDetail(BuildContext context, String badge) {
    String desc = '';
    IconData icon = Icons.eco;
    switch (badge) {
      case '첫나눔':
        desc = '동네 주민과 처음으로 쓰지 않는 물품을 공유하여 순환경제에 첫 발을 내디뎠을 때 수여됩니다.';
        icon = Icons.volunteer_activism;
        break;
      case '친환경 실천':
        desc = '물건 재사용을 통해 누적 50kg 이상의 탄소 절감을 이끌어 냈을 때 주어지는 명예 배지입니다.';
        icon = Icons.nature_people;
        break;
      case '단골 공유자':
        desc = '최근 3개월간 대여 또는 공유 횟수가 10회 이상 돌파했을 때 부여되는 신뢰의 배지입니다.';
        icon = Icons.handshake;
        break;
      default:
        desc = '친환경 동네 생활을 실천하고 획득한 배지입니다.';
    }

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          icon: CircleAvatar(
            radius: 30,
            backgroundColor: AppTheme.primaryForest.withOpacity(0.1),
            child: Icon(icon, size: 30, color: AppTheme.primaryForest),
          ),
          title: Text(badge, style: const TextStyle(fontWeight: FontWeight.bold)),
          content: Text(
            desc,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 14, height: 1.4),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기', style: TextStyle(color: AppTheme.primaryForest)),
            )
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('마이페이지'),
        actions: [
          IconButton(
            tooltip: '마이 ESG 리포트',
            icon: const Icon(Icons.eco, color: AppTheme.primaryForest, size: 28),
            onPressed: () {
              Navigator.pushNamed(context, '/esg_report');
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Profile Block
            Container(
              padding: const EdgeInsets.all(20),
              decoration: AppTheme.glassDeco,
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 32,
                    backgroundColor: AppTheme.primaryForest.withOpacity(0.1),
                    child: Text(
                      appState.userName.substring(0, 1),
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryForest,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          appState.userName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppTheme.secondaryEmerald.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: AppTheme.secondaryEmerald.withOpacity(0.3)),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.verified, size: 12, color: AppTheme.secondaryEmerald),
                              const SizedBox(width: 4),
                              Text(
                                '인증 완료 · ${appState.userAddress}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: AppTheme.primaryForest,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 2. Manner Temperature Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          '나의 매너온도',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark,
                          ),
                        ),
                        Row(
                          children: [
                            Text(
                              '${appState.userMannerTemp}°C',
                              style: const TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w900,
                                color: AppTheme.primaryForest,
                              ),
                            ),
                            const SizedBox(width: 4),
                            const Icon(Icons.thermostat, color: AppTheme.primaryForest),
                          ],
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    // Progress Bar
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: appState.userMannerTemp / 100.0,
                        backgroundColor: Colors.grey.shade200,
                        color: AppTheme.secondaryEmerald,
                        minHeight: 10,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      '첫 온도 36.5°C에서 이웃들의 좋은 평가를 받아 온도가 올라갔어요!',
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade500),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 3. Earned Eco Badges
            Text(
              '획득 배지',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: appState.userBadges.map((badge) {
                IconData icon;
                if (badge == '첫나눔') {
                  icon = Icons.volunteer_activism;
                } else if (badge == '친환경 실천') {
                  icon = Icons.nature_people;
                } else {
                  icon = Icons.handshake;
                }

                return GestureDetector(
                  onTap: () => _showBadgeDetail(context, badge),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 28,
                        backgroundColor: AppTheme.primaryForest.withOpacity(0.08),
                        child: Icon(icon, color: AppTheme.primaryForest, size: 24),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        badge,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 32),

            // 4. Grid Activity Shortcuts
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 2.2,
              children: [
                _buildGridButton(
                  context,
                  Icons.storefront,
                  '내 등록 물건',
                  '등록한 ${appState.items.where((i) => i.ownerName == appState.userName).length}개 물건',
                  () {},
                ),
                _buildGridButton(
                  context,
                  Icons.receipt_long,
                  '대여 내역',
                  '총 ${appState.rentCount}회 거래',
                  () {
                    // Navigate to home layout and open Tab index 3
                    Navigator.pushReplacementNamed(context, '/home_layout', arguments: 3);
                  },
                ),
                _buildGridButton(
                  context,
                  Icons.favorite_border,
                  '찜 목록',
                  '${appState.wishlistIds.length}개 보관 중',
                  () {
                    _showWishlistDialog(context, appState);
                  },
                ),
                _buildGridButton(
                  context,
                  Icons.monetization_on_outlined,
                  '포인트',
                  '12,500 P',
                  () {},
                ),
              ],
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildGridButton(
    BuildContext context,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return Card(
      clipBehavior: Clip.antiAlias,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Icon(icon, color: AppTheme.primaryForest, size: 24),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                    ),
                    Text(
                      subtitle,
                      style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showWishlistDialog(BuildContext context, AppState appState) {
    final wishedItems = appState.items.where((i) => appState.wishlistIds.contains(i.id)).toList();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          title: const Text('찜 목록', style: TextStyle(fontWeight: FontWeight.bold)),
          content: wishedItems.isEmpty
              ? const SizedBox(
                  height: 100,
                  child: Center(child: Text('찜한 물품이 없습니다.')),
                )
              : SizedBox(
                  width: double.maxFinite,
                  height: 250,
                  child: ListView.builder(
                    itemCount: wishedItems.length,
                    itemBuilder: (context, index) {
                      final item = wishedItems[index];
                      return ListTile(
                        leading: ClipRRect(
                          borderRadius: BorderRadius.circular(6),
                          child: Image.network(item.imageUrls[0], width: 40, height: 40, fit: BoxFit.cover),
                        ),
                        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                        subtitle: Text('${item.pricePerDay}원/일', style: const TextStyle(color: AppTheme.primaryForest, fontSize: 11)),
                        trailing: IconButton(
                          icon: const Icon(Icons.close, size: 16),
                          onPressed: () {
                            appState.toggleWishlist(item.id);
                            Navigator.pop(context);
                            _showWishlistDialog(context, appState);
                          },
                        ),
                      );
                    },
                  ),
                ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('닫기', style: TextStyle(color: AppTheme.primaryForest)),
            )
          ],
        );
      },
    );
  }
}
