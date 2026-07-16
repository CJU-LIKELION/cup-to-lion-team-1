import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/item.dart';
import '../models/chat.dart';
import '../models/community.dart';
import '../services/api_client.dart';

class AppState with ChangeNotifier {
  // 백엔드 데모 시드 유저(demo@example.com, DataSeeder 3번째 저장 -> id 3)로 로그인된 것으로 취급.
  // 실제 로그인 화면 연동 전까지 임시로 고정.
  static const int currentUserId = 3;

  bool isLoadingItems = false;
  bool isBackendConnected = false;

  // --- User Profile & ESG Metrics ---
  String userName = '미정';
  String userAddress = '역삼1동';
  double userMannerTemp = 41.2;
  double carbonReduction = 128.0; // kg
  int moneySaved = 84000;         // KRW
  int shareCount = 17;
  int rentCount = 9;

  List<String> userBadges = ['첫나눔', '친환경 실천', '단골 공유자'];
  List<String> wishlistIds = [];

  // --- Neighborhood Leaderboard ---
  List<Map<String, dynamic>> leaderboard = [
    {'rank': 1, 'name': '환경 수호자', 'score': 210.0, 'isMe': false},
    {'rank': 2, 'name': '초록 숲', 'score': 176.0, 'isMe': false},
    {'rank': 3, 'name': '에코 패밀리', 'score': 155.0, 'isMe': false},
    {'rank': 7, 'name': '나 (김재영)', 'score': 128.0, 'isMe': true},
  ];

  // --- Items Database ---
  final List<Item> _items = [
    Item(
      id: 'item_1',
      title: '보쉬 가정용 전동 드릴 세트',
      description: '가정에서 간단한 선반 설치나 가구 조립용으로 쓰기 딱 좋은 보쉬 전동드릴입니다. 비트 종류별로 다 구비되어 있어요. 깨끗하게 사용해 주시고 반납해 주세요!',
      category: '공구',
      pricePerDay: 2000,
      deposit: 10000,
      imageUrls: ['', ''],
      ownerName: '동네 공구왕',
      ownerMannerTemp: 43.5,
      ownerAddress: '역삼1동',
      mapX: 0.35,
      mapY: 0.45,
    ),
    Item(
      id: 'item_2',
      title: '감성 캠핑 텐트 (3-4인용 원터치)',
      description: '한강이나 근교 캠핑장에서 유용하게 쓰실 수 있는 원터치 텐트입니다. 부피가 작고 설치가 2초만에 가능해요. 그라운드 시트도 같이 드립니다.',
      category: '캠핑',
      pricePerDay: 8000,
      deposit: 30000,
      imageUrls: [''],
      ownerName: '초록캠퍼',
      ownerMannerTemp: 39.8,
      ownerAddress: '도곡동',
      mapX: 0.62,
      mapY: 0.38,
    ),
    Item(
      id: 'item_3',
      title: '초음파 대용량 가습기',
      description: '작동 잘 되고 조용한 가습기입니다. 환절기에 건조해서 가끔 쓰실 분 임시 대여해 가세요. 구연산으로 깨끗하게 세척해 두었습니다.',
      category: '생활가전',
      pricePerDay: 1500,
      deposit: 5000,
      imageUrls: [''],
      ownerName: '미니멀라이프',
      ownerMannerTemp: 41.2,
      ownerAddress: '역삼2동',
      mapX: 0.25,
      mapY: 0.72,
    ),
    Item(
      id: 'item_4',
      title: '피셔프라이스 유아 보행기',
      description: '아이가 금방 크는 바람에 사기엔 돈 아깝고 잠깐 쓸 일 있으신 분 빌려드립니다. 소독 티슈로 꼼꼼하게 닦았어요. 편하게 연락주세요.',
      category: '육아',
      pricePerDay: 3000,
      deposit: 20000,
      imageUrls: [''],
      ownerName: '라온엄마',
      ownerMannerTemp: 45.1,
      ownerAddress: '삼성동',
      mapX: 0.75,
      mapY: 0.65,
    ),
  ];

  List<Item> get items => _items;

  // --- Chats Database ---
  final List<ChatRoom> _chatRooms = [];
  List<ChatRoom> get chatRooms => _chatRooms;

  // --- Community Posts ---
  final List<CommunityPost> _communityPosts = [
    CommunityPost(
      id: 'post_1',
      title: '내일 급하게 사다리 빌려주실 분 찾습니다 ㅠㅠ',
      content: '커튼 설치해야 하는데 의자로는 도저히 손이 안 닿네요. 내일 오후에 1시간 정도만 대여 가능하신 분 있으시면 댓글 부탁드립니다. 따뜻한 음료 대접할게요!',
      category: '물품 요청',
      writeTime: DateTime.now().subtract(const Duration(hours: 2)),
      authorName: '자취러101',
      likes: 3,
      commentsCount: 2,
    ),
    CommunityPost(
      id: 'post_2',
      title: '캠핑용 아이스박스(쿨러) 필요하신 분 그냥 나눔해요!',
      content: '새것 선물받아서 기존에 가끔 쓰던 30L짜리 아이스박스 동네 주민분께 무료 나눔하고자 합니다. 사용감은 좀 있지만 파손된 곳 없어요. 저희 집 앞으로 와주셔야 합니다.',
      category: '나눔',
      writeTime: DateTime.now().subtract(const Duration(days: 1)),
      authorName: '미스터그린',
      likes: 12,
      commentsCount: 5,
    ),
    CommunityPost(
      id: 'post_3',
      title: '역삼동 주민센터 공유 센터 공구 대여 꿀팁 공유',
      content: '주민센터에 가시면 주민등록등본 지참 후 한 달에 단돈 1000원에 간단한 생활공구 세트를 대여하실 수 있어요! 사기 아까운 공구들 대여센터 활용하세요.',
      category: '정보',
      writeTime: DateTime.now().subtract(const Duration(days: 3)),
      authorName: '동네정보통',
      likes: 24,
      commentsCount: 8,
    ),
  ];

  List<CommunityPost> get communityPosts => _communityPosts;

  AppState() {
    // Seed initial chat room
    _chatRooms.add(
      ChatRoom(
        id: 'chat_drill',
        item: _items[0],
        opponentName: '동네 공구왕',
        opponentMannerTemp: 43.5,
        messages: [
          ChatMessage(
            id: 'msg_1',
            senderName: '나',
            text: '안녕하세요, 내일 오후에 수령 가능할까요?',
            timestamp: DateTime.now().subtract(const Duration(minutes: 30)),
            isMe: true,
          ),
          ChatMessage(
            id: 'msg_2',
            senderName: '동네 공구왕',
            text: '네, 오후 3시에 아파트 정문 앞 어떠세요?',
            timestamp: DateTime.now().subtract(const Duration(minutes: 28)),
            isMe: false,
          ),
          ChatMessage(
            id: 'msg_3',
            senderName: '나',
            text: '좋아요! 그때 뵙겠습니다.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 27)),
            isMe: true,
          ),
          ChatMessage(
            id: 'msg_4',
            senderName: '동네 공구왕',
            text: '네, 물건 상태 사진도 미리 보내드릴게요.',
            timestamp: DateTime.now().subtract(const Duration(minutes: 26)),
            isMe: false,
          ),
        ],
      ),
    );

    // 앱 구동 시 백엔드 연결을 시도해 실 데이터로 교체 (실패하면 위 목업 데이터 유지).
    loadItemsFromApi();
  }

  // --- Backend API Connection ---

  // 앱 시작 시 백엔드에서 실제 물품 목록을 불러와 목업 데이터를 대체한다.
  // 백엔드가 꺼져 있어도(데모 중 서버 미기동) 목업 데이터로 계속 동작하도록 실패 시 조용히 무시.
  Future<void> loadItemsFromApi() async {
    isLoadingItems = true;
    notifyListeners();
    try {
      final data = await ApiClient.get('/items') as List;
      _items
        ..clear()
        ..addAll(data.map((e) => Item.fromJson(e as Map<String, dynamic>)));
      isBackendConnected = true;
    } catch (e) {
      debugPrint('[AppState] /items 조회 실패, 목업 데이터 유지: $e');
      isBackendConnected = false;
    } finally {
      isLoadingItems = false;
      notifyListeners();
    }
  }

  // --- Operations & Mutations ---

  // 1. Toggle Wishlist
  void toggleWishlist(String itemId) {
    if (wishlistIds.contains(itemId)) {
      wishlistIds.remove(itemId);
    } else {
      wishlistIds.add(itemId);
    }
    notifyListeners();
  }

  // 2. Add New Item (Screen 6)
  void registerItem(Item item) {
    _items.insert(0, item);
    notifyListeners();

    ApiClient.post('/items', item.toCreateJson(currentUserId)).then((data) {
      // 서버가 발급한 실제 id로 교체해야 이후 대여 신청 API 호출이 맞물린다.
      final serverItem = Item.fromJson(data as Map<String, dynamic>);
      final idx = _items.indexWhere((i) => i.id == item.id);
      if (idx != -1) {
        _items[idx] = serverItem.copyWith(
          mapX: item.mapX,
          mapY: item.mapY,
          ownerAddress: item.ownerAddress,
        );
        notifyListeners();
      }
    }).catchError((e) {
      debugPrint('[AppState] registerItem API 실패(로컬 상태만 반영됨): $e');
    });
  }

  // 3. Rent Item (Screen 4)
  void rentItem(String itemId, DateTime start, DateTime end) {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      _items[idx].isRented = true;
      _items[idx].rentStartDate = start;
      _items[idx].rentEndDate = end;
      notifyListeners();
    }

    final numericId = int.tryParse(itemId);
    if (numericId == null) {
      // 로컬에서만 등록되고 아직 서버 id를 받지 못한 아이템은 대여 API 호출을 건너뛴다.
      return;
    }
    ApiClient.post('/rentals', {
      'itemId': numericId,
      'renterId': currentUserId,
      'startDate': start.toIso8601String().substring(0, 10),
      'endDate': end.toIso8601String().substring(0, 10),
    }).catchError((e) {
      debugPrint('[AppState] rentItem API 실패(로컬 상태만 반영됨): $e');
    });
  }

  // 4. Update Rental State Photo (Screen 7)
  void updateRentalPhotos(String itemId, {String? beforePhoto, String? afterPhoto}) {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      _items[idx] = _items[idx].copyWith(
        beforeRentImage: beforePhoto ?? _items[idx].beforeRentImage,
        afterRentImage: afterPhoto ?? _items[idx].afterRentImage,
      );
      notifyListeners();
    }
  }

  // 5. Complete Return & Process ESG Reward (Screen 7)
  void completeReturn(String itemId) {
    final idx = _items.indexWhere((i) => i.id == itemId);
    if (idx != -1) {
      final item = _items[idx];
      _items[idx] = item.copyWith(
        isRented: false,
        isRentConfirmed: true,
      );

      // Rent count increments
      rentCount += 1;
      
      // Calculate carbon metrics reward: Let's say renting a tool saves ~8.5kg carbon
      // And saving is daily rental rate * duration
      int days = 1;
      if (item.rentStartDate != null && item.rentEndDate != null) {
        days = item.rentEndDate!.difference(item.rentStartDate!).inDays + 1;
      }
      if (days <= 0) days = 1;

      carbonReduction += 8.5; 
      moneySaved += item.pricePerDay * days;

      // Update ranking board
      final meIdx = leaderboard.indexWhere((l) => l['isMe'] == true);
      if (meIdx != -1) {
        leaderboard[meIdx]['score'] = carbonReduction;
      }
      // Sort leaderboard
      leaderboard.sort((a, b) => b['score'].compareTo(a['score']));
      for (int i = 0; i < leaderboard.length; i++) {
        leaderboard[i]['rank'] = i + 1; // Recalculate rank (mock logic)
      }

      notifyListeners();
    }
  }

  // 6. Safe Chatting logic (Screen 5)
  String startOrGetChatRoom(Item item) {
    // Check if room already exists
    final existingIndex = _chatRooms.indexWhere((r) => r.item.id == item.id);
    if (existingIndex != -1) {
      return _chatRooms[existingIndex].id;
    }

    final newRoomId = 'chat_${item.id}';
    final newRoom = ChatRoom(
      id: newRoomId,
      item: item,
      opponentName: item.ownerName,
      opponentMannerTemp: item.ownerMannerTemp,
      messages: [
        ChatMessage(
          id: 'init_${item.id}',
          senderName: '시스템',
          text: '거래를 위해 안심번호 채팅방이 개설되었습니다. 개인정보 유출에 주의해 주세요.',
          timestamp: DateTime.now(),
          isMe: false,
        )
      ],
    );
    _chatRooms.add(newRoom);
    notifyListeners();
    return newRoomId;
  }

  void addChatMessage(String roomId, String text) {
    final idx = _chatRooms.indexWhere((r) => r.id == roomId);
    if (idx != -1) {
      final room = _chatRooms[idx];
      final newMsg = ChatMessage(
        id: 'msg_${DateTime.now().millisecondsSinceEpoch}',
        senderName: '나',
        text: text,
        timestamp: DateTime.now(),
        isMe: true,
      );
      room.messages.add(newMsg);
      notifyListeners();

      // Trigger automatic mock response after 1.5 seconds to feel dynamic and premium
      Timer(const Duration(milliseconds: 1500), () {
        final mockReply = ChatMessage(
          id: 'msg_reply_${DateTime.now().millisecondsSinceEpoch}',
          senderName: room.opponentName,
          text: _getRandomMockReply(text),
          timestamp: DateTime.now(),
          isMe: false,
        );
        room.messages.add(mockReply);
        notifyListeners();
      });
    }
  }

  String _getRandomMockReply(String text) {
    if (text.contains('시간') || text.contains('언제') || text.contains('시')) {
      return '네! 시간 조율 가능합니다. 그쯤에 만나면 좋겠네요.';
    } else if (text.contains('장소') || text.contains('어디')) {
      return '동네 지하철역 출구 근처나 주민센터 앞에서 뵙는 것이 안전할 것 같습니다!';
    } else if (text.contains('네') || text.contains('알겠')) {
      return '네, 거래 당일 조심히 오세요. 감사합니다!';
    } else {
      return '친절한 말씀 감사드립니다. 상세 일정 조율해서 안전한 공유 실천해 보아요!';
    }
  }

  // 7. Community Boards
  void addCommunityPost(String title, String content, String category) {
    final newPost = CommunityPost(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      title: title,
      content: content,
      category: category,
      writeTime: DateTime.now(),
      authorName: userName,
    );
    _communityPosts.insert(0, newPost);
    notifyListeners();
  }
}
