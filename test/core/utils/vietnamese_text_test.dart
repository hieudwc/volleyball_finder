import 'package:flutter_test/flutter_test.dart';
import 'package:volleyball_finder/core/utils/vietnamese_text.dart';

void main() {
  group('VietnameseText.removeDiacritics', () {
    test('chuỗi rỗng trả về rỗng', () {
      expect(VietnameseText.removeDiacritics(''), '');
    });

    test('chuỗi ASCII không đổi', () {
      expect(VietnameseText.removeDiacritics('hello world'), 'hello world');
    });

    test('bỏ dấu chữ thường (NFC)', () {
      expect(VietnameseText.removeDiacritics('cầu giấy'), 'cau giay');
    });

    test('bỏ dấu chữ hoa (NFC)', () {
      expect(VietnameseText.removeDiacritics('Cầu Giấy'), 'Cau Giay');
    });

    test('đ/Đ chuyển thành d/D (NFC)', () {
      expect(VietnameseText.removeDiacritics('đường'), 'duong');
      expect(VietnameseText.removeDiacritics('Đường'), 'Duong');
    });

    test('tên sân đầy đủ dấu (NFC)', () {
      expect(
        VietnameseText.removeDiacritics('Nhà thi đấu Cầu Giấy'),
        'Nha thi dau Cau Giay',
      );
    });

    test('normalize(cau giay) khớp với normalize(Cầu Giấy) (NFC)', () {
      expect(
        VietnameseText.normalize('Cầu Giấy'),
        VietnameseText.normalize('cau giay'),
      );
    });

    test('nguyên âm ô/ơ/ư (NFC)', () {
      expect(VietnameseText.removeDiacritics('nội thất'), 'noi that');
      expect(VietnameseText.removeDiacritics('phường'), 'phuong');
    });

    test('hỗn hợp có dấu và không dấu (NFC)', () {
      expect(VietnameseText.removeDiacritics('123 Lê Duẩn'), '123 Le Duan');
    });

    // -------------------------------------------------------------------------
    // NFD (combining characters) tests
    // -------------------------------------------------------------------------

    test(
      'chuỗi NFD "Cầu Giấy" (combining diacritics) normalize thành "cau giay"',
      () {
        // "Cầu Giấy" dạng NFD:
        //   C + a + \u0302 (combining circumflex) + \u0300 (combining grave)
        //   + u + (space) + G + i + a + \u0302 (circumflex) + \u0301 (acute) + y
        const nfdString =
            'C\u0061\u0302\u0300u Gi\u0061\u0302\u0301y'; // "Cầu Giấy" NFD
        expect(VietnameseText.normalize(nfdString), 'cau giay');
      },
    );

    test('đ dạng thường NFC và Đ dạng hoa NFC giữ ánh xạ d/D', () {
      // đ (U+0111) và Đ (U+0110) là ký tự đơn, không phải tổ hợp
      expect(VietnameseText.removeDiacritics('\u0111'), 'd'); // đ
      expect(VietnameseText.removeDiacritics('\u0110'), 'D'); // Đ
    });

    test('chuỗi hỗn hợp NFC + NFD normalize đúng', () {
      // "Hà Nội" NFC + " sân " + "Ca\u0302\u0300u Gia\u0302\u0301y" NFD
      const mixed = 'Hà Nội sân C\u0061\u0302\u0300u Gi\u0061\u0302\u0301y';
      expect(VietnameseText.normalize(mixed), 'ha noi san cau giay');
    });

    test('combining diacritics U+0300–U+036F bị loại bỏ độc lập', () {
      // Chữ a + combining grave (\u0300) → 'a'
      expect(VietnameseText.removeDiacritics('a\u0300'), 'a');
      // Chữ e + combining circumflex (\u0302) → 'e'
      expect(VietnameseText.removeDiacritics('e\u0302'), 'e');
    });
  });
}
