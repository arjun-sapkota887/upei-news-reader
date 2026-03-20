import 'package:flutter_test/flutter_test.dart';
import 'package:a1_fakenews/news/model/news_item.dart';

void main() {
  group('NewsItem', () {
    final date = DateTime(2026, 3, 20);

    test('constructor stores all values correctly', () { //Proves the object stores the values you pass in.
      final item = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      expect(item.title, 'Title');
      expect(item.body, 'Body');
      expect(item.author, 'Author');
      expect(item.date, date);
      expect(item.image, 'image-url');
      expect(item.isRead, false);
    });

    test('readVersion returns a new item marked as read', () { //Proves that method creates a read copy correctly.
      final item = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      final readItem = item.readVersion();

      expect(readItem.isRead, true);
      expect(readItem.title, item.title);
      expect(readItem.body, item.body);
      expect(readItem.author, item.author);
      expect(readItem.date, item.date);
      expect(readItem.image, item.image);
    });

    test('readVersion does not change the original item', () {  //This is important because your app logic depends on immutability: instead of changing the existing object, you create a new one.
      final item = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      final readItem = item.readVersion();

      expect(item.isRead, false);
      expect(readItem.isRead, true);
    });

    test('two identical NewsItems are equal', () { //Because NewsItem extends Equatable, this verifies the equality override behaves correctly.
      final item1 = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      final item2 = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      expect(item1, equals(item2));
    });

    test('equal NewsItems have the same hashCode', () { //If two objects are equal, they should also have the same hash code. That is part of correct object behavior.
      final item1 = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      final item2 = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      expect(item1.hashCode, item2.hashCode);
    });

    test('NewsItems with different values are not equal', () { //Confirms equality is not accidentally too loose.
      final item1 = NewsItem(
        'Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      final item2 = NewsItem(
        'Different Title',
        'Body',
        'Author',
        date,
        'image-url',
        false,
      );

      expect(item1, isNot(equals(item2)));
    });
  });
}
