# 🚀 API 연동 현황 (2026-07-16)

`temp_src`의 Entity/Repository를 정식 Spring Boot 프로젝트로 이관하고, MVP 데모용으로 최소한의 REST API를 연결한 내용을 정리합니다. `temp_src` 이관 가이드 자체는 [README.md](./README.md)를 참고하세요.

---

## 📌 기술 스택 & 실행 방법

- Spring Boot 4.1 (Gradle) + Spring Data JPA + **H2 인메모리 DB**
  - MySQL 서버를 따로 켤 필요 없이 `./gradlew bootRun` 한 줄로 바로 뜹니다.
  - `ddl-auto: create-drop`이라 서버를 재시작할 때마다 스키마와 데이터가 초기화됩니다.
- 서버가 뜨면 `DataSeeder`가 데모 유저 3명 + 카테고리 4개 + 아이템 2개를 자동으로 넣어줍니다.

```bash
cd backend
./gradlew bootRun
# http://localhost:8080 에서 실행됨
```

---

## 📂 프로젝트 구조

```text
backend/
├── src/main/java/com/cuptolion/backend/
│   ├── domain/          # JPA 엔티티 14종 (temp_src에서 이관 완료)
│   ├── repository/      # Spring Data JPA 레포지토리 14종 (temp_src에서 이관 완료)
│   ├── dto/             # 요청/응답 DTO (record)
│   ├── service/         # 비즈니스 로직
│   ├── controller/      # REST 엔드포인트
│   └── config/          # WebConfig(CORS), DataSeeder, GlobalExceptionHandler
├── src/main/resources/application.yml
├── db/LocalShare.sql    # 참고용 MySQL DDL (지금은 H2를 쓰므로 직접 실행하진 않음)
└── temp_src/            # ⚠️ 이관 완료, 더 이상 사용하지 않음 (삭제 예정)
```

---

## 🔌 현재 연결된 API

| 기능 | 메서드/경로 | 설명 |
|---|---|---|
| 물품 목록 조회 | `GET /api/items` | 전체 아이템 목록 |
| 물품 상세 조회 | `GET /api/items/{id}` | 단건 조회 |
| 물품 등록 | `POST /api/items` | `{userId, category, title, description, deposit, pricePerDay, imageUrls}` |
| 대여 신청 | `POST /api/rentals` | `{itemId, renterId, startDate, endDate}` → 아이템 상태 자동으로 `RESERVED` 전환 |
| 대여 상태 변경 | `PATCH /api/rentals/{id}/status` | `{status: "RENTING"\|"RETURNED"\|"CANCELLED"\|...}` |
| 내 대여 내역(빌린 것) | `GET /api/rentals/renter/{userId}` | |
| 내 대여 내역(빌려준 것) | `GET /api/rentals/owner/{userId}` | |
| 회원가입 | `POST /api/auth/register` | `{email, password, nickname, phoneNumber}` |
| 로그인 | `POST /api/auth/login` | `{email, password}` — 데모용 평문 비교, JWT 없음 |

Flutter 쪽 연동: `lib/services/api_client.dart` + `lib/providers/app_state.dart` (`loadItemsFromApi`, `registerItem`, `rentItem`).

---

## ✂️ 시간 관계상 쳐낸 부분 (MVP 프로토타입 스코프)

- Chat / Community / Wishlist / Review / Payment / Notification / Report 도메인은 Entity/Repository만 있고 API 미연결 (Flutter는 여전히 로컬 목업 사용)
- 로그인은 JWT 없이 데모 유저 고정(`currentUserId = 3`), 비밀번호 평문 비교
- `Report` 엔티티(`reports` 테이블)와 `LocalShare.sql`의 `disputes` 테이블이 서로 안 맞음 — 아직 미해결
- `community_comments`에 대응하는 Entity/Repository가 없음
- 로컬에서 막 등록한 아이템은 서버 id를 받기 전까지는 대여 신청 API가 호출되지 않음(서버 응답 오면 자동으로 실제 id로 교체됨)

---

## 🧪 직접 테스트 예시

```bash
curl http://localhost:8080/api/items
curl -X POST http://localhost:8080/api/rentals \
  -H "Content-Type: application/json" \
  -d '{"itemId":1,"renterId":3,"startDate":"2026-07-17","endDate":"2026-07-19"}'
```

---

## ▶️ 다음에 이어서 할 작업

### 재시작할 때
1. 백엔드: `cd backend && ./gradlew bootRun` (H2라서 재시작할 때마다 데이터 초기화 → `DataSeeder`가 자동으로 다시 채워줌)
2. 프론트: `flutter run -d chrome` (또는 `-d windows`)
3. 홈 화면에 아이템 목록이 뜨는지로 연결 살아있는지 빠르게 확인

### 1순위 — 데모 완성도
- `register_item_screen` → 등록 → `reservation_screen` 대여 신청까지 실제로 눌러보면서 전체 플로우 직접 확인 (지금까지는 API 호출 자체만 검증, 화면 흐름 전체를 다 눌러보진 않음)
- 이미지 깨진 아이콘(ImageCodecException) — 빈 imageUrl일 때 placeholder 아이콘으로 대체하면 데모 때 더 깔끔함

### 2순위 — 스코프 컷 해소 (시간 남으면)
- `mypage_screen`(ESG 통계), `rental_management_screen`(대여 내역)을 `GET /api/rentals/renter|owner/{userId}`에 연결 — 백엔드 엔드포인트는 이미 있어서 프론트만 연결하면 됨
- Wishlist 찜하기 API 연결 (`Wishlist` Entity/Repository는 이미 있음, Service/Controller만 없음)

### 3순위 — 구조적 이슈 (급하지 않으면 나중에)
- `Report` 엔티티 ↔ `LocalShare.sql`의 `disputes` 테이블 불일치 정리
- `community_comments`에 대응하는 Entity/Repository 추가
- 로그인 더미(JWT 없음, 평문 비밀번호)는 프로토타입이라 지금은 괜찮지만 프로덕션 갈 때 반드시 손봐야 함
