# ⚠️ 백엔드 JPA 엔티티 레포지토리 연동 참고 사항

`temp_src` 폴더에는 데이터베이스 설계 스키마를 바탕으로 선언한 **전체 도메인 엔티티(Entity) 14종**과 **레포지토리(Repository) 인터페이스 14종**이 임시로 구현되어 있습니다.
백엔드 API 담당 팀원분께서는 스프링 부트(Spring Boot) 초기 환경 세팅이 완료되는 대로 아래 가이드를 참고하여 연동을 진행해 주시면 감사하겠습니다

---

## 📌 참고사항

### 1. 정식 `src` 폴더로 파일 이관 (Spring 세팅 완료 후)
* 현재 로컬 빌드 환경상 임시로 `temp_src` 폴더에 파일들이 위치하고 있어 스프링 관련 어노테이션(`@Entity`, `@Repository`, `JpaRepository` 등)에 빨간 줄(컴파일 에러)이 표시될 수 있습니다.이는 스프링 라이브러리 빌드 설정이 아직 로컬에 잡히지 않아 발생하는 정상적인 현상입니다.
* **스프링 부트 초기 세팅 및 빌드 환경 구성이 완료되면**, `temp_src/domain`과 `temp_src/repository` 폴더 안에 있는 자바 파일들을 실제 정식 소스 폴더(`src/main/java/실제_패키지_경로/`) 밑으로 안전하게 옮겨서 사용해 주세요.

### 2. 패키지 경로(Package Path) 수정
* 파일들을 실제 패키지 경로로 이동시킨 후에는, 모든 자바 파일의 **최상단 첫 줄 패키지 선언부(`package ...;`)** 및 **임포트 경로(`import ...;`)**를 스프링 부트 프로젝트 구조에 맞게 새로 수정해 주셔야 합니다.



---

## 📂 임시 소스 폴더 구조 (`temp_src`)

```text
temp_src/
├── domain/                  # 데이터베이스 스키마 기반 JPA 엔티티 클래스 14종
│   ├── User.java
│   ├── Category.java
│   ├── Item.java
│   ├── Rental.java
│   └── ... (Payment, Review, EsgImpactLog, ChatRoom 등 총 14개)
└── repository/              # 데이터 CRUD를 위한 Spring Data JPA 레포지토리 인터페이스 14종
    ├── UserRepository.java
    ├── CategoryRepository.java
    ├── ItemRepository.java
    ├── RentalRepository.java
    └── ... (각 엔티티와 1:1 매핑되는 레포지토리 총 14개)
