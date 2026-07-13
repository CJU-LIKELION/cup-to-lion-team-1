import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/item.dart';
import '../../providers/app_state.dart';
import '../../theme/app_theme.dart';

class ItemDetailScreen extends StatefulWidget {
  const ItemDetailScreen({super.key});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  int _activeImageIndex = 0;

  @override
  Widget build(BuildContext context) {
    final item = ModalRoute.of(context)!.settings.arguments as Item;
    final appState = Provider.of<AppState>(context);
    final isWishlisted = appState.wishlistIds.contains(item.id);

    return Scaffold(
      bottomNavigationBar: _buildBottomActionBar(context, item, appState),
      body: CustomScrollView(
        slivers: [
          // 1. Sleek Image Slider App Bar
          SliverAppBar(
            expandedHeight: 300,
            pinned: true,
            leading: CircleAvatar(
              backgroundColor: Colors.white.withOpacity(0.8),
              child: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.textDark),
                onPressed: () => Navigator.pop(context),
              ),
            ),
            actions: [
              CircleAvatar(
                backgroundColor: Colors.white.withOpacity(0.8),
                child: IconButton(
                  icon: Icon(
                    isWishlisted ? Icons.favorite : Icons.favorite_border,
                    color: isWishlisted ? Colors.red : AppTheme.textDark,
                  ),
                  onPressed: () {
                    appState.toggleWishlist(item.id);
                  },
                ),
              ),
              const SizedBox(width: 16),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                children: [
                  PageView.builder(
                    itemCount: item.imageUrls.length,
                    onPageChanged: (index) {
                      setState(() {
                        _activeImageIndex = index;
                      });
                    },
                    itemBuilder: (context, index) {
                      return Image.network(
                        item.imageUrls[index],
                        fit: BoxFit.cover,
                        width: double.infinity,
                      );
                    },
                  ),
                  // Image dots indicator
                  if (item.imageUrls.length > 1)
                    Positioned(
                      bottom: 20,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          item.imageUrls.length,
                          (index) => Container(
                            margin: const EdgeInsets.symmetric(horizontal: 4),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: _activeImageIndex == index
                                  ? AppTheme.primaryForest
                                  : Colors.white.withOpacity(0.6),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // 2. Details Content
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category tag
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppTheme.primaryForest.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.category,
                      style: const TextStyle(
                        color: AppTheme.primaryForest,
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Item Title
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 24,
                          height: 1.3,
                        ),
                  ),
                  const SizedBox(height: 16),

                  // Pricing and Deposit Box
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: Colors.grey.shade200),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildPriceMetric('1일 대여료', '${_formatPrice(item.pricePerDay)}원'),
                        Container(width: 1, height: 40, color: Colors.grey.shade300),
                        _buildPriceMetric('보증금', '${_formatPrice(item.deposit)}원'),
                        Container(width: 1, height: 40, color: Colors.grey.shade300),
                        _buildPriceMetric('상태', '사용감 적음'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Owner Information & Manner Temperature
                  Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppTheme.primaryForest.withOpacity(0.2),
                        radius: 24,
                        child: const Icon(Icons.person, color: AppTheme.primaryForest),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.ownerName,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              item.ownerAddress,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Manner Temperature Gauge
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Row(
                            children: [
                              Text(
                                '${item.ownerMannerTemp}°C',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  color: AppTheme.primaryForest,
                                  fontSize: 16,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Icon(Icons.thermostat, color: AppTheme.primaryForest, size: 18),
                            ],
                          ),
                          const SizedBox(height: 4),
                          // Manner bar
                          Stack(
                            children: [
                              Container(
                                width: 90,
                                height: 6,
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade200,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                              Container(
                                width: 90 * (item.ownerMannerTemp / 100),
                                height: 6,
                                decoration: BoxDecoration(
                                  color: AppTheme.secondaryEmerald,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            '매너온도',
                            style: TextStyle(fontSize: 10, color: Colors.grey),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Divider(height: 40),

                  // Description
                  Text(
                    '주의사항 및 설명',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    item.description,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppTheme.textDark,
                      height: 1.6,
                    ),
                  ),
                  const SizedBox(height: 100), // Padding to avoid overlap with bottom action bar
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceMetric(String label, String value) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppTheme.textDark,
          ),
        ),
      ],
    );
  }

  Widget _buildBottomActionBar(BuildContext context, Item item, AppState appState) {
    final isRented = item.isRented;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -4),
          )
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            // Outlined button for chatting
            OutlinedButton(
              onPressed: () {
                final roomId = appState.startOrGetChatRoom(item);
                Navigator.pushNamed(
                  context,
                  '/chat_room',
                  arguments: roomId,
                );
              },
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              ),
              child: const Row(
                children: [
                  Icon(Icons.chat_bubble_outline, size: 20),
                  SizedBox(width: 8),
                  Text('안심톡 문의'),
                ],
              ),
            ),
            const SizedBox(width: 12),
            // CTA Button for Rental
            Expanded(
              child: Container(
                decoration: !isRented ? AppTheme.greenGradientDeco : null,
                child: ElevatedButton(
                  onPressed: isRented
                      ? null
                      : () {
                          Navigator.pushNamed(
                            context,
                            '/reservation',
                            arguments: item,
                          );
                        },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: isRented ? Colors.grey.shade300 : Colors.transparent,
                    foregroundColor: isRented ? Colors.grey.shade600 : Colors.white,
                    shadowColor: Colors.transparent,
                    elevation: isRented ? 0 : 4,
                  ),
                  child: Text(isRented ? '이미 대여 중인 물품입니다' : '대여 신청'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(int price) {
    return price.toString().replaceAllMapped(RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'), (Match m) => '${m[1]},');
  }
}
