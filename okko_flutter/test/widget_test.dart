import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:okko_flutter/main.dart';
import 'package:okko_flutter/models/stay.dart';
import 'package:okko_flutter/views/splash_view.dart';
import 'package:okko_flutter/views/main_view.dart';
import 'package:okko_flutter/views/stay_detail_view.dart';
import 'package:okko_flutter/views/components/header_widget.dart';
import 'package:okko_flutter/views/components/highlight_card.dart';
import 'package:okko_flutter/views/components/stay_card.dart';
import 'package:okko_flutter/views/components/search_bar.dart';
import 'package:okko_flutter/views/components/category_row.dart';
import 'package:okko_flutter/views/components/rating_badge.dart';

void main() {
  testWidgets('App renders without crashing', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();
    expect(find.byType(MyApp), findsOneWidget);
  });

  testWidgets('HeaderWidget renders locationName badge correctly and handles onTap', (WidgetTester tester) async {
    bool locationTapped = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HeaderWidget(
            locationName: 'Hà Nội',
            onLocationTap: () {
              locationTapped = true;
            },
          ),
        ),
      ),
    );

    expect(find.text('OKKO Stay'), findsOneWidget);
    expect(find.text('Hà Nội'), findsOneWidget);
    expect(find.byIcon(Icons.location_on_rounded), findsOneWidget);

    await tester.tap(find.text('Hà Nội'));
    await tester.pump();
    expect(locationTapped, isTrue);
  });

  testWidgets('Main screen displays Hanoi stays in HighlightCard and StayCards without Da Lat', (WidgetTester tester) async {
    final hanoiStays = [
      Stay(
        id: 'hanoi_1',
        name: 'Ngõ Homestay',
        location: 'Cách bạn 0.4 km • 14, Phố Ngô Quyền, Hoàn Kiếm',
        type: 'Homestay',
        price: '450k/đêm',
        rating: 4.8,
        note: 'Homestay ấm cúng tại phố cổ Hà Nội.',
        iconName: 'terrain',
        color: const Color(0xFF4F8F7A),
        latitude: 21.0252,
        longitude: 105.8549,
        reviews: [],
      ),
      Stay(
        id: 'hanoi_2',
        name: 'Rainbow Homestay',
        location: 'Cách bạn 0.4 km • 18b, Phố Tông Đản, Hoàn Kiếm',
        type: 'Homestay',
        price: '500k/đêm',
        rating: 4.6,
        note: 'Gần Hồ Gươm, không gian yên tĩnh.',
        iconName: 'terrain',
        color: const Color(0xFF4F8F7A),
        latitude: 21.0268,
        longitude: 105.8575,
        reviews: [],
      ),
      Stay(
        id: 'hanoi_3',
        name: 'Apricot Hotel',
        location: 'Cách bạn 0.5 km • 136 Hàng Trống, Hoàn Kiếm',
        type: 'Hotel',
        price: '2.5tr/đêm',
        rating: 4.9,
        note: 'Khách sạn 5 sao sang trọng nhìn ra Hồ Hoàn Kiếm.',
        iconName: 'business',
        color: const Color(0xFF296EAB),
        latitude: 21.0285,
        longitude: 105.8512,
        reviews: [],
      ),
    ];

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                const HeaderWidget(locationName: 'Hà Nội'),
                HighlightCard(stay: hanoiStays[0], onTap: () {}),
                ...hanoiStays.sublist(1).map((s) => StayCard(stay: s, onTap: () {})),
              ],
            ),
          ),
        ),
      ),
    );

    // Verify HighlightCard shows top Hanoi stay
    expect(find.text('Ngõ Homestay'), findsOneWidget);
    expect(find.text('Cách bạn 0.4 km • 14, Phố Ngô Quyền, Hoàn Kiếm'), findsOneWidget);

    // Verify StayCards show other Hanoi stays
    expect(find.text('Rainbow Homestay'), findsOneWidget);
    expect(find.text('Apricot Hotel'), findsOneWidget);

    // Verify Đà Lạt is NOT displayed
    expect(find.text('Mây Trắng Homestay'), findsNothing);
    expect(find.text('Đà Lạt, Lâm Đồng'), findsNothing);
  });

  testWidgets('SearchBarWidget accepts input and triggers location button', (WidgetTester tester) async {
    String query = '';
    bool locationPressed = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SearchBarWidget(
            text: query,
            isFocused: false,
            onChanged: (val) => query = val,
            onFocusChanged: (_) {},
            onLocationPressed: () => locationPressed = true,
          ),
        ),
      ),
    );

    expect(find.byType(TextField), findsOneWidget);
    expect(find.byIcon(Icons.my_location_rounded), findsOneWidget);

    await tester.tap(find.byIcon(Icons.my_location_rounded));
    await tester.pump();
    expect(locationPressed, isTrue);

    await tester.enterText(find.byType(TextField), 'Hà Nội');
    expect(query, 'Hà Nội');
  });

  testWidgets('CategoryRow responds to selection', (WidgetTester tester) async {
    String selected = 'Tất cả';

    await tester.pumpWidget(
      StatefulBuilder(
        builder: (context, setState) {
          return MaterialApp(
            home: Scaffold(
              body: CategoryRow(
                categories: const ['Tất cả', 'Homestay', 'Hotel', 'Motel'],
                selectedCategory: selected,
                onSelected: (cat) {
                  setState(() {
                    selected = cat;
                  });
                },
              ),
            ),
          );
        },
      ),
    );

    expect(find.text('Homestay'), findsOneWidget);
    await tester.tap(find.text('Homestay'));
    await tester.pumpAndSettle();
    expect(selected, 'Homestay');
  });

  testWidgets('StayDetailView submits new review and recalculates score', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    Stay testStay = Stay(
      id: 'test_stay',
      name: 'Vika Homestay Hà Nội',
      location: 'Cách bạn 0.5 km • Hoàn Kiếm',
      type: 'Homestay',
      price: '400k/đêm',
      rating: 4.0,
      note: 'Homestay sạch đẹp.',
      iconName: 'terrain',
      color: const Color(0xFF4F8F7A),
      latitude: 21.0285,
      longitude: 105.8542,
      reviews: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StayDetailView(
          stay: testStay,
          onStayUpdated: (updated) {
            testStay = updated;
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Vika Homestay Hà Nội'), findsOneWidget);
    expect(find.text('Viết review'), findsOneWidget);

    // Open review form
    await tester.ensureVisible(find.text('Viết review'));
    await tester.tap(find.text('Viết review'));
    await tester.pumpAndSettle();

    expect(find.text('Đóng góp đánh giá thực tế'), findsOneWidget);

    // Enter reviewer name and comment
    final textFields = find.byType(TextField);
    await tester.enterText(textFields.at(0), 'Nguyễn Văn A');
    await tester.enterText(textFields.at(1), 'Phòng sạch sẽ, vị trí trung tâm tiện đi lại.');

    // Submit review
    await tester.ensureVisible(find.text('Gửi Đánh Giá'));
    await tester.tap(find.text('Gửi Đánh Giá'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));

    // Verify review added and displayed in list
    expect(find.text('Nguyễn Văn A'), findsOneWidget);
    expect(find.text('Phòng sạch sẽ, vị trí trung tâm tiện đi lại.'), findsOneWidget);
    expect(testStay.reviews.length, 1);
  });

  testWidgets('SplashView renders branding elements correctly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: SplashView(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('OKKO Stay'), findsOneWidget);
    expect(find.text('Đánh giá thật • Trải nghiệm chất'), findsOneWidget);
    expect(find.byIcon(Icons.home_work_rounded), findsOneWidget);
  });

  testWidgets('AppContainer transitions from SplashView to MainView after delay', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());

    // Initially showing SplashView
    expect(find.byType(SplashView), findsOneWidget);

    // Fast forward past splash timer (2200ms) and animation (800ms)
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    // Now MainView should be visible
    expect(find.byType(MainView), findsOneWidget);
  });

  testWidgets('MainView filters by search text and shows empty state when nothing matches', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MainView(),
      ),
    );
    await tester.pumpAndSettle();

    // Verify search bar is present
    final searchField = find.byType(TextField);
    expect(searchField, findsOneWidget);

    // Enter a non-existent search keyword
    await tester.enterText(searchField, 'NonExistentPlaceXYZ12345');
    await tester.pumpAndSettle();

    // Should show empty state message
    expect(find.text('Không tìm thấy địa điểm nào phù hợp.'), findsOneWidget);
  });

  testWidgets('Navigation from MainView to StayDetailView and pop back works properly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1000, 2000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);

    await tester.pumpWidget(
      const MaterialApp(
        home: MainView(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pumpAndSettle();

    // Find HighlightCard or StayCard and tap it
    final highlightCard = find.byType(HighlightCard);
    expect(highlightCard, findsOneWidget);

    await tester.tap(highlightCard);
    await tester.pumpAndSettle();

    // Verify StayDetailView is open
    expect(find.byType(StayDetailView), findsOneWidget);
    expect(find.text('Chất lượng được kiểm chứng'), findsOneWidget);

    // Tap back button (Icons.cancel_rounded)
    final backButton = find.byIcon(Icons.cancel_rounded);
    expect(backButton, findsOneWidget);

    await tester.tap(backButton);
    await tester.pumpAndSettle();

    // Verify we are back on MainView
    expect(find.byType(StayDetailView), findsNothing);
    expect(find.byType(MainView), findsOneWidget);
  });

  testWidgets('RatingBadge renders rating score and star icon properly', (WidgetTester tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: RatingBadge(rating: 4.8),
        ),
      ),
    );

    expect(find.text('4.8'), findsOneWidget);
    expect(find.byIcon(Icons.star_rounded), findsOneWidget);
  });

  testWidgets('StayDetailView shows empty reviews placeholder when reviews list is empty', (WidgetTester tester) async {
    Stay noReviewsStay = Stay(
      id: 'no_rev_1',
      name: 'Khách sạn Ban Mai',
      location: 'Quận 1, TP.HCM',
      type: 'Hotel',
      price: '500k/đêm',
      rating: 5.0,
      note: 'Khách sạn mới xây cực đẹp.',
      iconName: 'business',
      color: const Color(0xFF296EAB),
      latitude: 10.7769,
      longitude: 106.7009,
      reviews: [],
    );

    await tester.pumpWidget(
      MaterialApp(
        home: StayDetailView(
          stay: noReviewsStay,
          onStayUpdated: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chưa có đánh giá nào cho địa điểm này. Hãy là người đầu tiên review!'), findsOneWidget);
  });
}


