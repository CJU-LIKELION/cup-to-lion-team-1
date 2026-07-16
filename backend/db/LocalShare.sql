-- ========================================================
-- [1단계: 데이터베이스 생성 및 테이블 초기화]
-- ========================================================
CREATE DATABASE IF NOT EXISTS my_local_share_db;
USE my_local_share_db;

-- 외래키 체크 잠시 해제 (기존 테이블 삭제 및 생성 시 에러 방지)
SET FOREIGN_KEY_CHECKS = 0;

-- 기존 테이블이 존재할 경우 완전히 초기화 (순서 조절)
DROP TABLE IF EXISTS user_badges;
DROP TABLE IF EXISTS badges;
DROP TABLE IF EXISTS esg_logs;
DROP TABLE IF EXISTS disputes;
DROP TABLE IF EXISTS chat_messages;
DROP TABLE IF EXISTS chat_rooms;
DROP TABLE IF EXISTS community_comments;
DROP TABLE IF EXISTS community_posts;
DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS esg_impact_logs;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS rentals;
DROP TABLE IF EXISTS wishlists;
DROP TABLE IF EXISTS item_images;
DROP TABLE IF EXISTS items;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS users;

-- 외래키 체크 재활성화
SET FOREIGN_KEY_CHECKS = 1;

-- ========================================================
-- [2단계: 테이블 생성 (DDL)]
-- ========================================================

-- 1. 사용자 테이블 (users)
CREATE TABLE users (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    nickname VARCHAR(50) NOT NULL UNIQUE,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    profile_image_url VARCHAR(255) NULL,
    is_verified TINYINT DEFAULT 0,
    latitude DECIMAL(10, 7) NULL,
    longitude DECIMAL(11, 7) NULL,
    manner_temperature DECIMAL(3, 1) DEFAULT 36.5,
    esg_points INT UNSIGNED DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 2. 카테고리 테이블 (categories)
CREATE TABLE categories (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    carbon_coef DECIMAL(5, 2) NOT NULL
);

-- 3. 물품 테이블 (items)
CREATE TABLE items (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    category_id INT UNSIGNED NOT NULL,
    title VARCHAR(100) NOT NULL,
    description TEXT NOT NULL,
    deposit INT UNSIGNED DEFAULT 0,
    rental_fee INT UNSIGNED DEFAULT 0,
    status ENUM('AVAILABLE', 'RESERVED', 'RENTED') DEFAULT 'AVAILABLE', 
    latitude DECIMAL(10, 7) NOT NULL,
    longitude DECIMAL(11, 7) NOT NULL,
    view_count INT UNSIGNED DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    INDEX idx_items_status (status)
);

-- 4. 물품 이미지 테이블 (item_images)
CREATE TABLE item_images (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    item_id BIGINT UNSIGNED NOT NULL,
    image_url VARCHAR(255) NOT NULL,
    display_order INT UNSIGNED DEFAULT 0, 
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE
);

-- 5. 찜 목록 테이블 (wishlists)
CREATE TABLE wishlists (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    item_id BIGINT UNSIGNED NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE,
    UNIQUE KEY unique_wishlist (user_id, item_id)
);

-- 6. 대여 계약 관리 테이블 (rentals)
CREATE TABLE rentals (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    item_id BIGINT UNSIGNED NOT NULL,
    renter_id BIGINT UNSIGNED NOT NULL,
    owner_id BIGINT UNSIGNED NOT NULL, 
    status ENUM('REQUESTED', 'APPROVED', 'RENTING', 'RETURNED', 'CANCELLED') DEFAULT 'REQUESTED',
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    is_contract_agreed TINYINT DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (item_id) REFERENCES items(id),
    FOREIGN KEY (renter_id) REFERENCES users(id),
    FOREIGN KEY (owner_id) REFERENCES users(id),
    CONSTRAINT chk_rental_dates CHECK (start_date <= end_date)
);

-- 7. 결제 관리 테이블 (payments)
CREATE TABLE payments (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    rental_id BIGINT UNSIGNED NOT NULL,
    amount INT UNSIGNED NOT NULL,
    method VARCHAR(20) NOT NULL, 
    status ENUM('PENDING', 'COMPLETED', 'REFUNDED') DEFAULT 'PENDING',
    paid_at DATETIME NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (rental_id) REFERENCES rentals(id) ON DELETE CASCADE
);

-- 8. ESG 환경 임팩트 로그 테이블 (esg_impact_logs)
CREATE TABLE esg_impact_logs (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    rental_id BIGINT UNSIGNED NOT NULL,
    role_type ENUM('OWNER', 'RENTER') NOT NULL, 
    carbon_saved DECIMAL(10, 2) NOT NULL,
    resource_saved DECIMAL(10, 2) NOT NULL,
    logged_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id),
    FOREIGN KEY (rental_id) REFERENCES rentals(id) ON DELETE CASCADE
);

-- 9. 리뷰 테이블 (reviews)
CREATE TABLE reviews (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    rental_id BIGINT UNSIGNED NOT NULL,
    reviewer_id BIGINT UNSIGNED NOT NULL,
    reviewee_id BIGINT UNSIGNED NOT NULL,
    rating INT UNSIGNED NOT NULL,
    content VARCHAR(255) NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (rental_id) REFERENCES rentals(id) ON DELETE CASCADE,
    FOREIGN KEY (reviewer_id) REFERENCES users(id),
    FOREIGN KEY (reviewee_id) REFERENCES users(id),
    CONSTRAINT chk_review_rating CHECK (rating BETWEEN 1 AND 5),
    UNIQUE KEY unique_rental_review (rental_id, reviewer_id)
);

-- 10. 동네 커뮤니티 게시판 테이블 (community_posts)
CREATE TABLE community_posts (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT UNSIGNED NOT NULL,
    title VARCHAR(100) NOT NULL,
    content TEXT NOT NULL,
    post_type ENUM('FREE', 'QUESTION', 'NOTICE') DEFAULT 'FREE', 
    view_count INT UNSIGNED DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 11. 커뮤니티 댓글 테이블 (community_comments)
CREATE TABLE community_comments (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    post_id BIGINT UNSIGNED NOT NULL,
    user_id BIGINT UNSIGNED NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES community_posts(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);

-- 12. 채팅방 테이블 (chat_rooms)
CREATE TABLE chat_rooms (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    item_id BIGINT UNSIGNED NOT NULL,
    renter_id BIGINT UNSIGNED NOT NULL,
    owner_id BIGINT UNSIGNED NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (item_id) REFERENCES items(id) ON DELETE CASCADE,
    FOREIGN KEY (renter_id) REFERENCES users(id),
    FOREIGN KEY (owner_id) REFERENCES users(id),
    UNIQUE KEY unique_item_chat (item_id, renter_id, owner_id)
);

-- 13. 채팅 메시지 테이블 (chat_messages)
CREATE TABLE chat_messages (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    chat_room_id BIGINT UNSIGNED NOT NULL,
    sender_id BIGINT UNSIGNED NOT NULL,
    message TEXT NOT NULL,
    is_read TINYINT DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (chat_room_id) REFERENCES chat_rooms(id) ON DELETE CASCADE,
    FOREIGN KEY (sender_id) REFERENCES users(id),
    INDEX idx_chat_room_messages (chat_room_id, created_at)
);

-- 14. 분쟁 신고 테이블 (disputes)
CREATE TABLE disputes (
    id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    reporter_id BIGINT UNSIGNED NOT NULL,
    reported_user_id BIGINT UNSIGNED NOT NULL,
    rental_id BIGINT UNSIGNED NULL,
    title VARCHAR(100) NOT NULL,
    content TEXT NOT NULL,
    status ENUM('PENDING', 'INVESTIGATING', 'RESOLVED') DEFAULT 'PENDING', 
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    resolved_at DATETIME NULL, 
    FOREIGN KEY (reporter_id) REFERENCES users(id),
    FOREIGN KEY (reported_user_id) REFERENCES users(id),
    FOREIGN KEY (rental_id) REFERENCES rentals(id) ON DELETE SET NULL
);

-- 데이터베이스 생성만 원한다면 여기까지만 실행
-- ========================================================
-- [3단계: 테스트용 Seed Data 주입 (정상 데이터)]
-- ========================================================

-- 1. 카테고리 5개 등록
INSERT INTO categories (name, carbon_coef) VALUES
('디지털기기', 12.50),
('생활가전', 18.20),
('공구/DIY', 8.40),
('의류/잡화', 5.10),
('도서/유아동', 3.30);

-- 2. 테스트 사용자 3명 등록
INSERT INTO users (email, password, nickname, phone_number, manner_temperature, esg_points) VALUES
('owner@test.com', 'hashed_pwd_1', '대여왕', '010-1234-5678', 37.5, 120),
('renter@test.com', 'hashed_pwd_2', '빌리버', '010-9876-5432', 36.5, 45),
('user3@test.com', 'hashed_pwd_3', '홍길동', '010-1111-2222', 36.5, 0);

-- 3. 물품 등록
INSERT INTO items (user_id, category_id, title, description, deposit, rental_fee, status, latitude, longitude) VALUES
(1, 1, '아이패드 프로 11인치 빌려드립니다', '넷플릭스나 필기용으로 좋습니다.', 50000, 5000, 'AVAILABLE', 36.6358, 127.4914),
(1, 3, '보쉬 전동드라이버 세트', '이사용 가구 조립할 때 유용합니다.', 10000, 2000, 'AVAILABLE', 36.6360, 127.4920);

-- 4. 물품 이미지 등록 (대표 이미지와 추가 서브 이미지 정렬 순서 보장)
INSERT INTO item_images (item_id, image_url, display_order) VALUES
(1, 'https://example.com/ipad_main.png', 0),
(1, 'https://example.com/ipad_sub.png', 1),
(2, 'https://example.com/drill.png', 0);

-- 5. 대여 계약 1건 생성 (빌리버가 대여왕의 아이패드를 대여한 이력)
INSERT INTO rentals (item_id, renter_id, owner_id, status, start_date, end_date, is_contract_agreed) VALUES
(1, 2, 1, 'RETURNED', '2026-07-01', '2026-07-05', 1);

SELECT *  FROM users;
-- 테스트용
-- ========================================================
-- [4단계: 무결성 검증 테스트 (실패하는 시나리오)]
-- ※ 아래 쿼리들은 에러(빨간 X)가 나며 데이터 삽입이 거부되어야 성공입니다.
-- ========================================================

-- 테스트 A: wishlists 중복 찜 방지 테스트 (UNIQUE 검증)
-- 빌리버가 아이패드를 첫 번째 찜하기 (정상 성공)
INSERT INTO wishlists (user_id, item_id) VALUES (2, 1);
-- 빌리버가 같은 아이패드를 두 번째 찜하기 (에러 발생해야 정상!)
-- Error Code: 1062. Duplicate entry '2-1' for key 'wishlists.unique_wishlist'
INSERT INTO wishlists (user_id, item_id) VALUES (2, 1);

-- 테스트 B: reviews 평점 범위 초과 테스트 (CHECK 검증)
-- 평점을 10점으로 잘못 부여할 때 (에러 발생해야 정상!)
-- Error Code: 3819. Check constraint 'chk_review_rating' is violated.
INSERT INTO reviews (rental_id, reviewer_id, reviewee_id, rating, content) 
VALUES (1, 2, 1, 10, '아주 좋았어요!');

-- 테스트 C: rentals 날짜 역전 방지 테스트 (CHECK 검증)
-- 반납일을 시작일보다 이르게 지정할 때 (에러 발생해야 정상!)
-- Error Code: 3819. Check constraint 'chk_rental_dates' is violated.
INSERT INTO rentals (item_id, renter_id, owner_id, status, start_date, end_date) 
VALUES (2, 2, 1, 'REQUESTED', '2026-07-20', '2026-07-10');