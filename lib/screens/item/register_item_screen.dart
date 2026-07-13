import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';

class RegisterItemScreen extends StatefulWidget {
  const RegisterItemScreen({super.key});

  @override
  State<RegisterItemScreen> createState() => _RegisterItemScreenState();
}

class _RegisterItemScreenState extends State<RegisterItemScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  final _priceController = TextEditingController();
  final _depositController = TextEditingController();

  String _selectedCategory = '공구';
  bool _isFree = false;
  List<String> _uploadedImages = [];
  DateTimeRange? _availableDates;

  final List<String> _categories = ['공구', '캠핑', '생활가전', '육아'];

  // 시연용: 네트워크 없이 로컬 플레이스홀더 색상 인덱스 사용
  final List<Color> _mockColors = [
    const Color(0xFF4CAF50),
    const Color(0xFF2196F3),
    const Color(0xFFFF9800),
  ];

  void _pickMockImage() {
    setState(() {
      if (_uploadedImages.length < 3) {
        _uploadedImages.add('mock_${_uploadedImages.length}'); // 로컬 식별자
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('최대 3장까지 등록 가능합니다.')),
        );
      }
    });
  }

  Future<void> _selectDateRange() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: _availableDates ??
          DateTimeRange(
            start: DateTime.now(),
            end: DateTime.now().add(const Duration(days: 7)),
          ),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppTheme.primaryForest,
              onPrimary: Colors.white,
              onSurface: AppTheme.textDark,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _availableDates = picked;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _depositController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final appState = Provider.of<AppState>(context, listen: false);

    return Scaffold(
      appBar: AppBar(
        title: const Text('물건 등록'),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Photo Uploader Mock
              Text(
                '사진 등록 (${_uploadedImages.length}/3)',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 100,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    // Plus Add Button
                    GestureDetector(
                      onTap: _pickMockImage,
                      child: Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          color: Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Colors.grey.shade300, style: BorderStyle.solid),
                        ),
                        child: const Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_a_photo_outlined, color: AppTheme.primaryForest),
                            SizedBox(height: 6),
                            Text(
                              '사진 추가',
                              style: TextStyle(fontSize: 12, color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Render uploaded thumbnails
                    ...List.generate(_uploadedImages.length, (i) {
                      final img = _uploadedImages[i];
                      return Padding(
                        padding: const EdgeInsets.only(right: 12.0),
                        child: Stack(
                          children: [
                            // 시연용 컬러 플레이스홀더
                            Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                color: _mockColors[i % _mockColors.length].withOpacity(0.2),
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: _mockColors[i % _mockColors.length],
                                  width: 2,
                                ),
                              ),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.image,
                                      color: _mockColors[i % _mockColors.length],
                                      size: 32,
                                    ),
                                    Text(
                                      '사진 ${i + 1}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: _mockColors[i % _mockColors.length],
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            Positioned(
                              top: 4,
                              right: 4,
                              child: GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _uploadedImages.remove(img);
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: const BoxDecoration(
                                    color: Colors.black54,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(
                                    Icons.close,
                                    color: Colors.white,
                                    size: 14,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // 2. Title Field
              Text(
                '제목',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _titleController,
                validator: (val) => (val == null || val.isEmpty) ? '제목을 입력해 주세요.' : null,
                decoration: const InputDecoration(
                  hintText: '예) 전동드릴, 캠핑 텐트 ...',
                ),
              ),
              const SizedBox(height: 24),

              // 3. Category Field
              Text(
                '카테고리',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: _categories.map((cat) {
                  final isSelected = _selectedCategory == cat;
                  return ChoiceChip(
                    label: Text(cat),
                    selected: isSelected,
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = cat;
                        });
                      }
                    },
                    selectedColor: AppTheme.primaryForest,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppTheme.primaryForest,
                      fontWeight: FontWeight.bold,
                    ),
                    backgroundColor: Colors.white,
                    side: const BorderSide(color: AppTheme.primaryForest),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 24),

              // 4. Condition / Rental terms
              Text(
                '대여 조건',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  ChoiceChip(
                    label: const Text('유료 대여'),
                    selected: !_isFree,
                    onSelected: (selected) {
                      setState(() {
                        _isFree = false;
                      });
                    },
                    selectedColor: AppTheme.primaryForest,
                    labelStyle: TextStyle(
                      color: !_isFree ? Colors.white : AppTheme.primaryForest,
                    ),
                  ),
                  const SizedBox(width: 12),
                  ChoiceChip(
                    label: const Text('무료 나눔'),
                    selected: _isFree,
                    onSelected: (selected) {
                      setState(() {
                        _isFree = true;
                        _priceController.text = '0';
                        _depositController.text = '0';
                      });
                    },
                    selectedColor: AppTheme.primaryForest,
                    labelStyle: TextStyle(
                      color: _isFree ? Colors.white : AppTheme.primaryForest,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              if (!_isFree) ...[
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('1일 대여료 (원)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _priceController,
                            keyboardType: TextInputType.number,
                            validator: (val) => (!_isFree && (val == null || val.isEmpty)) ? '금액을 입력하세요.' : null,
                            decoration: const InputDecoration(hintText: '2,000'),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('보증금 (원)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                          const SizedBox(height: 6),
                          TextFormField(
                            controller: _depositController,
                            keyboardType: TextInputType.number,
                            validator: (val) => (!_isFree && (val == null || val.isEmpty)) ? '보증금을 입력하세요.' : null,
                            decoration: const InputDecoration(hintText: '10,000'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),
              ],

              // 5. Calendar Range Picker
              Text(
                '대여 가능 일정',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              InkWell(
                onTap: _selectDateRange,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.grey.shade200),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.calendar_month, color: AppTheme.primaryForest),
                      const SizedBox(width: 12),
                      Text(
                        _availableDates == null
                            ? '대여 가능 기간 설정하기 (달력)'
                            : '${_availableDates!.start.toString().substring(0, 10)} ~ ${_availableDates!.end.toString().substring(0, 10)}',
                        style: TextStyle(
                          color: _availableDates == null ? Colors.grey.shade500 : AppTheme.textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Description Box
              Text(
                '상세 설명 및 주의사항',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _descController,
                maxLines: 4,
                validator: (val) => (val == null || val.isEmpty) ? '설명을 입력해 주세요.' : null,
                decoration: const InputDecoration(
                  hintText: '물건의 상태와 사용 방법, 직거래 희망 장소 등을 친절하게 설명해 주세요.',
                ),
              ),
              const SizedBox(height: 40),

              // Submit Button
              Container(
                decoration: AppTheme.greenGradientDeco,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (_uploadedImages.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('물건 사진을 최소 1장 이상 등록해 주세요.')),
                        );
                        return;
                      }

                      final newItem = Item(
                        id: 'item_user_${DateTime.now().millisecondsSinceEpoch}',
                        title: _titleController.text.trim(),
                        description: _descController.text.trim(),
                        category: _selectedCategory,
                        pricePerDay: int.tryParse(_priceController.text) ?? 0,
                        deposit: int.tryParse(_depositController.text) ?? 0,
                        imageUrls: [_uploadedImages[0], ..._uploadedImages.skip(1)],
                        ownerName: appState.userName,
                        ownerMannerTemp: appState.userMannerTemp,
                        ownerAddress: appState.userAddress,
                        mapX: 0.45,
                        mapY: 0.55, // Center coords for user added item
                      );

                      // Update global state
                      appState.registerItem(newItem);

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('🎉 물건이 정상적으로 등록되었습니다!'),
                          backgroundColor: AppTheme.primaryForest,
                        ),
                      );

                      // Close screen and return to Home Screen
                      Navigator.pop(context);
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    shadowColor: Colors.transparent,
                    minimumSize: const Size(double.infinity, 54),
                  ),
                  child: const Text('등록하기'),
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
