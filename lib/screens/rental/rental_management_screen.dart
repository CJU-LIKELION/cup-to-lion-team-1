import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/app_state.dart';
import '../../models/item.dart';
import '../../theme/app_theme.dart';

class RentalManagementScreen extends StatefulWidget {
  const RentalManagementScreen({super.key});

  @override
  State<RentalManagementScreen> createState() => _RentalManagementScreenState();
}

class _RentalManagementScreenState extends State<RentalManagementScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  bool _agreeRelease = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _simulateUploadPhoto(Item item, AppState appState, bool isBefore) {
    // 시연용: 로컬 식별자 문자열로 대체
    if (isBefore) {
      appState.updateRentalPhotos(item.id, beforePhoto: 'mock_before');
    } else {
      appState.updateRentalPhotos(item.id, afterPhoto: 'mock_after');
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(isBefore ? '📸 대여 전 상태 사진이 등록되었습니다.' : '📸 반납 상태 사진이 등록되었습니다.'),
        backgroundColor: AppTheme.primaryForest,
      ),
    );
  }

  void _showReturnSuccessDialog(Item item, AppState appState) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryForest.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.eco, size: 50, color: AppTheme.primaryForest),
                ),
                const SizedBox(height: 20),
                const Text(
                  '반납 및 정산 완료',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  '물건이 안전하게 이웃에게 돌아갔습니다.\n보증금이 반환되고 대여료가 결제되었습니다.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 14, color: Colors.grey, height: 1.4),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryEmerald.withOpacity(0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.check, color: AppTheme.secondaryEmerald, size: 16),
                      SizedBox(width: 8),
                      Text(
                        '누적 탄소 배출량이 업데이트되었습니다.',
                        style: TextStyle(
                          color: AppTheme.primaryForest,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Trigger return status mutation in AppState
                    appState.completeReturn(item.id);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('확인'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context);

    // Group items based on rent state
    final activeRents = appState.items.where((item) => item.isRented).toList();
    final completedRents = appState.items.where((item) => item.isRentConfirmed).toList();

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: const Text('대여 관리 · 반납'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryForest,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.primaryForest,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(text: '진행중'),
            Tab(text: '완료'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Tab 1: Progressing Rentals
          _buildActiveRentList(activeRents, appState),

          // Tab 2: Completed Rentals
          _buildCompletedList(completedRents),
        ],
      ),
    );
  }

  Widget _buildActiveRentList(List<Item> items, AppState appState) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              '진행 중인 대여 내역이 없습니다.',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey),
            ),
            const SizedBox(height: 8),
            const Text('지도에서 마음에 드는 물품을 대여해 보세요.'),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        final formattedStart = item.rentStartDate != null
            ? DateFormat('MM/dd').format(item.rentStartDate!)
            : '오늘';
        final formattedEnd = item.rentEndDate != null
            ? DateFormat('MM/dd').format(item.rentEndDate!)
            : '내일';

        final canConfirmReturn = item.beforeRentImage != null && item.afterRentImage != null && _agreeRelease;

        return Card(
          margin: const EdgeInsets.only(bottom: 20),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Top Info Row
                Row(
                  children: [
                    // 시연용 플레이스홀더
                    Container(
                      width: 50,
                      height: 50,
                      decoration: BoxDecoration(
                        color: AppTheme.primaryForest.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.handyman_outlined, color: AppTheme.primaryForest, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.title,
                            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '대여일정: $formattedStart ~ $formattedEnd',
                            style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        '대여중',
                        style: TextStyle(
                          color: Colors.amber.shade900,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 30),

                // Validation Sections
                const Text(
                  '대여 전/후 상태 인증 (분쟁 방지)',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    // Before rent photo uploader
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _simulateUploadPhoto(item, appState, true),
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: item.beforeRentImage != null
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: Colors.green.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.green, size: 28),
                                        SizedBox(height: 4),
                                        Text('사진 등록됨', style: TextStyle(fontSize: 11, color: Colors.green, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, color: Colors.grey),
                                    SizedBox(height: 4),
                                    Text('대여 전 사진', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    // After rent photo uploader
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _simulateUploadPhoto(item, appState, false),
                        child: Container(
                          height: 100,
                          decoration: BoxDecoration(
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: item.afterRentImage != null
                              ? Container(
                                  decoration: BoxDecoration(
                                    color: Colors.blue.shade100,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Center(
                                    child: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(Icons.check_circle, color: Colors.blue, size: 28),
                                        SizedBox(height: 4),
                                        Text('사진 등록됨', style: TextStyle(fontSize: 11, color: Colors.blue, fontWeight: FontWeight.bold)),
                                      ],
                                    ),
                                  ),
                                )
                              : const Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.add_a_photo, color: Colors.grey),
                                    SizedBox(height: 4),
                                    Text('반납 시 사진', style: TextStyle(fontSize: 12, color: Colors.grey)),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // Consent Checkbox
                Row(
                  children: [
                    Checkbox(
                      value: _agreeRelease,
                      activeColor: AppTheme.primaryForest,
                      onChanged: (val) {
                        setState(() {
                          _agreeRelease = val ?? false;
                        });
                      },
                    ),
                    const Expanded(
                      child: Text(
                        '반납 사진 확인 후 결제 확정 및 보증금 반환 동의',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Action Buttons (Report / Return Done)
                Row(
                  children: [
                    OutlinedButton(
                      onPressed: () {
                        Navigator.pushNamed(context, '/report_dispute');
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                        side: const BorderSide(color: Colors.red),
                        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                      ),
                      child: const Text('신고하기'),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Container(
                        decoration: canConfirmReturn ? AppTheme.greenGradientDeco : null,
                        child: ElevatedButton(
                          onPressed: canConfirmReturn
                              ? () => _showReturnSuccessDialog(item, appState)
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: canConfirmReturn ? Colors.transparent : Colors.grey.shade200,
                            foregroundColor: canConfirmReturn ? Colors.white : Colors.grey.shade500,
                            shadowColor: Colors.transparent,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            elevation: canConfirmReturn ? 3 : 0,
                          ),
                          child: const Text('반납 완료 처리'),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildCompletedList(List<Item> items) {
    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.assignment_turned_in_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            const Text(
              '완료된 대여 내역이 없습니다.',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16.0),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];

        return Card(
          margin: const EdgeInsets.only(bottom: 16),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                // 시연용 플레이스홀더
                Container(
                  width: 60,
                  height: 60,
                  decoration: BoxDecoration(
                    color: AppTheme.primaryForest.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(Icons.check_circle_outline, color: AppTheme.primaryForest, size: 28),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                      ),
                      const SizedBox(height: 4),
                      const Row(
                        children: [
                          Icon(Icons.eco, size: 14, color: AppTheme.primaryForest),
                          SizedBox(width: 4),
                          Text(
                            '누적 8.5kg 탄소 절감 성공',
                            style: TextStyle(
                              fontSize: 12,
                              color: AppTheme.primaryForest,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Icon(Icons.check_circle, color: AppTheme.secondaryEmerald),
              ],
            ),
          ),
        );
      },
    );
  }
}
