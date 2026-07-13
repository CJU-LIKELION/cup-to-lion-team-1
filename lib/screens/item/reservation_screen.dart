import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:table_calendar/table_calendar.dart';
import '../../models/item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';

class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key});

  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  CalendarFormat _calendarFormat = CalendarFormat.twoWeeks;
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  DateTime? _rangeStart;
  DateTime? _rangeEnd;
  bool _useEscrow = true;

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
  }

  int _calculateDays() {
    if (_rangeStart == null || _rangeEnd == null) return 1;
    return _rangeEnd!.difference(_rangeStart!).inDays + 1;
  }

  void _showPaymentSuccessDialog(Item item) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppTheme.secondaryEmerald.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.check_circle_outline,
                    size: 54,
                    color: AppTheme.secondaryEmerald,
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  '예약 및 안전결제 완료',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '안심 에스크로 결제가 완료되었습니다.\n대금은 물품 반납 확정 후에 전달됩니다.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryForest.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.eco, color: AppTheme.primaryForest, size: 18),
                      SizedBox(width: 8),
                      Text(
                        '이 공유로 8.5kg 탄소를 절감합니다!',
                        style: TextStyle(
                          color: AppTheme.primaryForest,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Pop dialog
                    Navigator.pop(context);
                    // Pop reservation screen
                    Navigator.pop(context);
                    // Switch Main Layout to Tab index 3 (대여내역)
                    Navigator.pushReplacementNamed(context, '/home_layout', arguments: 3);
                  },
                  style: ElevatedButton.styleFrom(
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('대여 내역 확인하기'),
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
    final item = ModalRoute.of(context)!.settings.arguments as Item;
    final appState = Provider.of<AppState>(context, listen: false);

    final days = _calculateDays();
    final rentTotal = item.pricePerDay * days;
    final grandTotal = rentTotal + item.deposit;

    return Scaffold(
      appBar: AppBar(
        title: const Text('대여 신청 · 결제'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Calendar Title
            Text(
              '대여 날짜 선택',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),

            // 2. Calendar Widget
            Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.02),
                    blurRadius: 10,
                  )
                ],
              ),
              child: TableCalendar(
                firstDay: DateTime.now(),
                lastDay: DateTime.now().add(const Duration(days: 30)),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                rangeStartDay: _rangeStart,
                rangeEndDay: _rangeEnd,
                selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
                onRangeSelected: (start, end, focusedDay) {
                  setState(() {
                    _rangeStart = start;
                    _rangeEnd = end;
                    _focusedDay = focusedDay;
                  });
                },
                rangeSelectionMode: RangeSelectionMode.enforced,
                calendarStyle: CalendarStyle(
                  selectedDecoration: const BoxDecoration(
                    color: AppTheme.primaryForest,
                    shape: BoxShape.circle,
                  ),
                  rangeStartDecoration: const BoxDecoration(
                    color: AppTheme.primaryForest,
                    shape: BoxShape.circle,
                  ),
                  rangeEndDecoration: const BoxDecoration(
                    color: AppTheme.primaryForest,
                    shape: BoxShape.circle,
                  ),
                  rangeHighlightColor: AppTheme.primaryForest.withOpacity(0.12),
                  todayDecoration: BoxDecoration(
                    color: AppTheme.primaryForest.withOpacity(0.2),
                    shape: BoxShape.circle,
                  ),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onPageChanged: (focusedDay) {
                  _focusedDay = focusedDay;
                },
              ),
            ),
            const SizedBox(height: 24),

            // 3. Billing Calculations
            Text(
              '결제 금액 정보',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: Column(
                children: [
                  _buildBillingRow('$days일 대여료', '${_formatPrice(rentTotal)}원'),
                  const SizedBox(height: 12),
                  _buildBillingRow('보증금 (반납 시 100% 반환)', '${_formatPrice(item.deposit)}원'),
                  const Divider(height: 24),
                  _buildBillingRow(
                    '총 결제 금액',
                    '${_formatPrice(grandTotal)}원',
                    isTotal: true,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // 4. Escrow Agreement Checkbox
            Container(
              decoration: AppTheme.glassDeco,
              child: CheckboxListTile(
                title: const Text(
                  '안전결제(에스크로) 서비스 사용',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                ),
                subtitle: const Text('물품 반납이 완료될 때까지 대금이 안전하게 보관됩니다.'),
                value: _useEscrow,
                activeColor: AppTheme.primaryForest,
                onChanged: (val) {
                  setState(() {
                    _useEscrow = val ?? false;
                  });
                },
              ),
            ),
            const SizedBox(height: 40),

            // 5. Submit Button
            Container(
              decoration: AppTheme.greenGradientDeco,
              child: ElevatedButton(
                onPressed: () {
                  final start = _rangeStart ?? DateTime.now();
                  final end = _rangeEnd ?? start.add(const Duration(days: 1));
                  
                  // Modify AppState
                  appState.rentItem(item.id, start, end);
                  
                  // Show Dialog
                  _showPaymentSuccessDialog(item);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  minimumSize: const Size(double.infinity, 54),
                ),
                child: const Text('예약 신청 · 결제하기'),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildBillingRow(String label, String value, {bool isTotal = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: isTotal ? 16 : 14,
            fontWeight: isTotal ? FontWeight.bold : FontWeight.normal,
            color: isTotal ? AppTheme.textDark : Colors.grey.shade600,
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: isTotal ? 18 : 14,
            fontWeight: FontWeight.bold,
            color: isTotal ? AppTheme.primaryForest : AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }
}
