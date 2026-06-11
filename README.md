# MyTimetable

대학생을 위한 시간표 및 과제 관리 iOS 애플리케이션

## 1. 프로젝트 소개

MyTimetable은 대학생이 자신의 수업 시간표와 과제 일정을 한 곳에서 관리할 수 있도록 돕는 iOS 애플리케이션입니다.

사용자는 강의명, 교수명, 강의실, 요일, 시작 시간, 종료 시간을 입력하여 시간표를 등록할 수 있습니다. 또한 과제명, 과목명, 마감일, 메모를 등록하고 완료 여부를 체크하여 학업 일정을 효율적으로 관리할 수 있습니다.

본 프로젝트는 iOS 프로그래밍 수업의 미니프로젝트로 개발되었으며, Xcode와 Swift, UIKit을 기반으로 구현되었습니다.

## 2. 개발 배경

대학생은 매 학기 여러 강의를 수강하며, 강의 시간과 강의실, 과제 마감일을 계속 확인해야 합니다. 하지만 시간표와 과제 일정을 각각 다른 메모장, 캘린더, 학교 시스템에 따로 관리하면 확인 과정이 번거롭고 중요한 일정을 놓치기 쉽습니다.

MyTimetable은 이러한 불편함을 줄이기 위해 시간표와 과제를 하나의 앱에서 관리할 수 있도록 설계되었습니다. 사용자는 오늘의 수업과 마감 예정 과제를 메인 화면에서 바로 확인할 수 있으며, 수업과 과제 정보를 직접 등록, 수정, 삭제할 수 있습니다.

## 3. 주요 기능

### 3.1 메인 화면

* 오늘 날짜 표시
* 오늘의 수업 목록 표시
* 마감 예정 과제 표시
* 시간표 화면과 과제 관리 화면으로 빠른 이동

### 3.2 시간표 관리

* 수업 등록
* 수업 수정
* 수업 삭제
* 요일별 시간표 조회
* 같은 요일의 수업 시간 중복 등록 방지
* 시작 시간이 종료 시간보다 늦거나 같은 경우 등록 방지

### 3.3 과제 관리

* 과제 등록
* 과제 수정
* 과제 삭제
* 미완료 과제와 완료 과제 분리 조회
* 과제 완료 체크
* 완료된 과제 취소선 및 상태 표시

### 3.4 데이터 저장

* UserDefaults를 이용한 로컬 데이터 저장
* 앱을 종료한 후 다시 실행해도 등록한 수업과 과제 정보 유지

## 4. 개발 환경

| 구분        | 내용                     |
| --------- | ---------------------- |
| 개발 도구     | Xcode                  |
| 개발 언어     | Swift                  |
| UI 프레임워크  | UIKit                  |
| 화면 구성 방식  | 코드 기반 UI               |
| 데이터 저장 방식 | UserDefaults           |
| 실행 환경     | iOS Simulator / iPhone |

## 5. 프로젝트 구조

```text
MyTimetable
│
├── Model
│   └── Models.swift
│
├── Theme
│   └── AppTheme.swift
│
├── Utility
│   └── DateManager.swift
│
├── Storage
│   └── LocalStorageManager.swift
│
├── Controller
│   ├── MainTabBarController.swift
│   ├── HomeViewController.swift
│   ├── TimetableViewController.swift
│   ├── AddClassViewController.swift
│   ├── AssignmentViewController.swift
│   ├── AddAssignmentViewController.swift
│   └── SettingsViewController.swift
│
└── Cell
    ├── ClassCell.swift
    └── AssignmentCell.swift
```

## 6. 앱 화면 구성

| 화면          | 설명                        |
| ----------- | ------------------------- |
| 홈 화면        | 오늘의 수업과 마감 예정 과제를 확인하는 화면 |
| 시간표 화면      | 요일별 수업 목록을 확인하는 화면        |
| 수업 등록/수정 화면 | 수업 정보를 입력하거나 수정하는 화면      |
| 과제 관리 화면    | 미완료/완료 과제를 확인하는 화면        |
| 과제 등록/수정 화면 | 과제 정보를 입력하거나 수정하는 화면      |
| 설정 화면       | 앱 정보와 저장 방식 등을 확인하는 화면    |

## 7. 실행 방법

1. 본 저장소를 clone합니다.

```bash
git clone 저장소_URL
```

2. Xcode에서 프로젝트를 실행합니다.

```text
MyTimetable.xcodeproj 또는 MyTimetable.xcworkspace 열기
```

3. iOS Simulator 또는 실제 iPhone을 선택합니다.

4. Run 버튼을 눌러 앱을 실행합니다.

## 8. 시연 영상

YouTube 시연 영상 링크: (https://youtube.com/shorts/ICAOm25-cd0?si=9oSfayY8FKZQdfpn)

## 9. 시연 흐름

1. 앱 실행 후 홈 화면 확인
2. 시간표 화면 이동
3. 수업 등록
4. 요일별 시간표 확인
5. 수업 수정
6. 수업 시간 중복 등록 방지 확인
7. 과제 등록
8. 과제 완료 체크
9. 과제 수정
10. 앱 종료 후 재실행하여 데이터 유지 확인

## 10. 향후 개선 사항

* 수업 알림 기능 추가
* 과제 마감일 알림 기능 추가
* 시간표를 주간 달력 형태로 시각화
* iCloud 동기화 기능 추가
* 다크모드 UI 최적화
* 수업별 색상 지정 기능 추가

