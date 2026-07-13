import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/app_state.dart';
import '../../models/community.dart';
import '../../theme/app_theme.dart';

class CommunityScreen extends StatefulWidget {
  const CommunityScreen({super.key});

  @override
  State<CommunityScreen> createState() => _CommunityScreenState();
}

class _CommunityScreenState extends State<CommunityScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _showCreatePostBottomSheet(BuildContext context, AppState appState) {
    final titleController = TextEditingController();
    final contentController = TextEditingController();
    String category = '물품 요청';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      '커뮤니티 글 쓰기',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 16),
                    // Category Selection Row
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: ['물품 요청', '나눔', '정보'].map((cat) {
                        final isSelected = category == cat;
                        return ChoiceChip(
                          label: Text(cat),
                          selected: isSelected,
                          onSelected: (selected) {
                            if (selected) {
                              setModalState(() {
                                category = cat;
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
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 16),
                    // Title Field
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        hintText: '제목을 입력하세요',
                        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),
                    const SizedBox(height: 12),
                    // Content Field
                    TextField(
                      controller: contentController,
                      maxLines: 5,
                      decoration: const InputDecoration(
                        hintText: '우리 동네 이웃들과 나누고 싶은 이야기를 적어 주세요.',
                        contentPadding: EdgeInsets.all(16),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Submit Button
                    Container(
                      decoration: AppTheme.greenGradientDeco,
                      child: ElevatedButton(
                        onPressed: () {
                          final title = titleController.text.trim();
                          final content = contentController.text.trim();
                          if (title.isNotEmpty && content.isNotEmpty) {
                            appState.addCommunityPost(title, content, category);
                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('🎉 커뮤니티 글이 등록되었습니다!'),
                                backgroundColor: AppTheme.primaryForest,
                              ),
                            );
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('제목과 내용을 모두 작성해 주세요.')),
                            );
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          minimumSize: const Size(double.infinity, 50),
                        ),
                        child: const Text('등록하기'),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          },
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
        title: const Text('커뮤니티'),
        bottom: TabBar(
          controller: _tabController,
          labelColor: AppTheme.primaryForest,
          unselectedLabelColor: Colors.grey,
          indicatorColor: AppTheme.primaryForest,
          indicatorSize: TabBarIndicatorSize.tab,
          tabs: const [
            Tab(text: '물품 요청'),
            Tab(text: '나눔'),
            Tab(text: '정보'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCreatePostBottomSheet(context, appState),
        backgroundColor: AppTheme.primaryForest,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('글 작성'),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildPostList(appState.communityPosts, '물품 요청'),
          _buildPostList(appState.communityPosts, '나눔'),
          _buildPostList(appState.communityPosts, '정보'),
        ],
      ),
    );
  }

  Widget _buildPostList(List<CommunityPost> allPosts, String category) {
    final posts = allPosts.where((p) => p.category == category).toList();

    if (posts.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.forum_outlined, size: 64, color: Colors.grey.shade300),
            const SizedBox(height: 16),
            Text(
              '$category 게시판에 작성된 글이 없습니다.',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.grey),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
      itemCount: posts.length,
      itemBuilder: (context, index) {
        final post = posts[index];
        final timeDiff = DateTime.now().difference(post.writeTime);
        String timeString;
        if (timeDiff.inMinutes < 60) {
          timeString = '${timeDiff.inMinutes}분 전';
        } else if (timeDiff.inHours < 24) {
          timeString = '${timeDiff.inHours}시간 전';
        } else {
          timeString = '${timeDiff.inDays}일 전';
        }

        return Card(
          margin: const EdgeInsets.only(bottom: 14),
          elevation: 1,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Top Category and author row
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: _getCategoryColor(post.category).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        post.category,
                        style: TextStyle(
                          color: _getCategoryColor(post.category),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      post.authorName,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: AppTheme.textDark),
                    ),
                    const Spacer(),
                    Text(
                      timeString,
                      style: TextStyle(fontSize: 11, color: Colors.grey.shade400),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Title
                Text(
                  post.title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textDark,
                  ),
                ),
                const SizedBox(height: 6),

                // Body content summary
                Text(
                  post.content,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                    height: 1.4,
                  ),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                const Divider(height: 24),

                // Footer Likes & Comments Count Icons
                Row(
                  children: [
                    Icon(Icons.thumb_up_outlined, size: 14, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Text(
                      '${post.likes}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(width: 16),
                    Icon(Icons.comment_outlined, size: 14, color: Colors.grey.shade500),
                    const SizedBox(width: 4),
                    Text(
                      '${post.commentsCount}',
                      style: TextStyle(fontSize: 12, color: Colors.grey.shade600, fontWeight: FontWeight.bold),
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

  Color _getCategoryColor(String category) {
    switch (category) {
      case '물품 요청':
        return Colors.orange.shade800;
      case '나눔':
        return AppTheme.primaryForest;
      case '정보':
        return Colors.blue.shade800;
      default:
        return AppTheme.textLight;
    }
  }
}
