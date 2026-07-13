import 'package:flutter/material.dart';
import '../../theme/app_theme.dart';

class ReportDisputeScreen extends StatefulWidget {
  const ReportDisputeScreen({super.key});

  @override
  State<ReportDisputeScreen> createState() => _ReportDisputeScreenState();
}

class _ReportDisputeScreenState extends State<ReportDisputeScreen> {
  bool _agreeLiability = false;
  String _selectedReportType = '파손 후 잠적';
  String? _uploadedEvidence;
  final TextEditingController _descController = TextEditingController();

  final List<String> _reportTypes = ['파손 후 잠적', '미반납', '비매너'];

  void _simulateUploadEvidence() {
    setState(() {
      _uploadedEvidence = 'mock_evidence';
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('📸 분쟁 증빙 사진이 업로드되었습니다.'),
        backgroundColor: Colors.red,
      ),
    );
  }

  void _showReportSuccessDialog() {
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
                    color: Colors.red.shade50,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.report_problem, size: 50, color: Colors.red),
                ),
                const SizedBox(height: 20),
                const Text(
                  '신고 접수 완료',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  '증빙 확인 후 에스크로 대금 정산이 즉시 일시 중지되며, 담당 부서에서 빠르게 사실 확인 조사를 시작합니다.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade600, height: 1.4),
                ),
                const SizedBox(height: 24),
                ElevatedButton(
                  onPressed: () {
                    // Pop dialog and pop report screen
                    Navigator.pop(context);
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryForest,
                    minimumSize: const Size(double.infinity, 50),
                  ),
                  child: const Text('닫기'),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _descController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = _agreeLiability && _descController.text.trim().isNotEmpty;

    return Scaffold(
      appBar: AppBar(
        title: const Text('신고 · 안전장치'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Electronic Contract Agreement
            const Text(
              '전자 계약서 / 약관 동의',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
            const SizedBox(height: 8),
            Container(
              height: 90,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade100,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade200),
              ),
              child: const SingleChildScrollView(
                child: Text(
                  '초록나눔의 모든 대여 물품은 에스크로 안전 거래 계약 하에 귀속됩니다. 대여자는 대여 기간 만료 즉시 물품을 반납할 의무가 있으며, 고의적인 파손 또는 분실, 미반납 발생 시 본 계약서에 의거하여 형사 책임 및 손해 배상 청구가 진행됩니다. 또한 모든 분쟁 증빙 사진은 법률적 증거로 보존됩니다.',
                  style: TextStyle(fontSize: 11, color: Colors.grey, height: 1.4),
                ),
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Checkbox(
                  value: _agreeLiability,
                  activeColor: Colors.red,
                  onChanged: (val) {
                    setState(() {
                      _agreeLiability = val ?? false;
                    });
                  },
                ),
                const Expanded(
                  child: Text(
                    '파손·분실 및 약정 위반 시 배상 책임에 동의',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ),
              ],
            ),
            const Divider(height: 32),

            // 2. Report Type Selector
            Text(
              '신고 유형',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            Row(
              children: _reportTypes.map((type) {
                final isSelected = _selectedReportType == type;

                return Padding(
                  padding: const EdgeInsets.only(right: 10.0),
                  child: ChoiceChip(
                    label: Text(type),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedReportType = type;
                        });
                      }
                    },
                    selectedColor: Colors.red,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : Colors.red,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                    ),
                  ),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),

            // 3. Evidence Uploader
            Text(
              '증빙 (사진·설명)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            GestureDetector(
              onTap: _simulateUploadEvidence,
              child: Container(
                height: 120,
                decoration: BoxDecoration(
                  color: Colors.grey.shade50,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                ),
                child: _uploadedEvidence != null
                    ? Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: Colors.red.shade50,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.check_circle, color: Colors.red, size: 32),
                              SizedBox(height: 8),
                              Text('증빙 사진 등록됨', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red)),
                            ],
                          ),
                        ),
                      )
                    : const Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_photo_alternate_outlined, color: Colors.grey, size: 28),
                          SizedBox(height: 8),
                          Text(
                            '+ 증빙 첨부',
                            style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey, fontSize: 13),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 24),

            // 4. Description Box
            Text(
              '상황 설명',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 10),
            TextFormField(
              controller: _descController,
              maxLines: 4,
              onChanged: (val) {
                // Trigger rebuild to update submit button state
                setState(() {});
              },
              decoration: const InputDecoration(
                hintText: '상황을 구체적으로 설명해 주세요... (예: 대여 예정 시간이 한참 지났는데 연락이 되지 않고 잠적했습니다.)',
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(16)),
                  borderSide: BorderSide(color: Colors.red, width: 1.5),
                ),
              ),
            ),
            const SizedBox(height: 40),

            // 5. Submit & Block Actions
            Row(
              children: [
                OutlinedButton(
                  onPressed: () {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('🚫 해당 사용자를 차단했습니다. 더 이상 나와 내 물건이 노출되지 않습니다.'),
                        backgroundColor: Colors.black,
                      ),
                    );
                    Navigator.pop(context);
                  },
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black87,
                    side: const BorderSide(color: Colors.black54),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: const Text('사용자 차단'),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ElevatedButton(
                    onPressed: canSubmit ? _showReportSuccessDialog : null,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red,
                      foregroundColor: Colors.white,
                      disabledBackgroundColor: Colors.grey.shade200,
                      disabledForegroundColor: Colors.grey.shade400,
                      minimumSize: const Size(double.infinity, 54),
                      elevation: canSubmit ? 2 : 0,
                    ),
                    child: const Text('신고 접수'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
