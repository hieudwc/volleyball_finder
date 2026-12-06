import { test } from 'node:test';
import assert from 'node:assert/strict';
import { encodeGeohash, normalizePhone, parseCourtRow } from './court_row.mjs';

const validRow = {
  id: 'court-hn-01',
  name: 'Nhà thi đấu Cầu Giấy',
  address: 'Số 35 Trần Quý Kiên',
  city: 'Hà Nội',
  district: 'Cầu Giấy',
  lat: '21.0369',
  lng: '105.7905',
  type: 'indoor',
  surface: 'wood',
  courtCount: '3',
  priceMin: '200000',
  priceMax: '300000',
  open_mon: '06:00-22:00',
  amenities: 'lights|parking',
  phone: '912345678',
  zalo: '',
  status: '',
};

test('geohash khớp giá trị chuẩn', () => {
  // Giá trị tham chiếu từ ví dụ phổ biến của thuật toán geohash.
  assert.equal(encodeGeohash(57.64911, 10.40744, 11), 'u4pruydqqvj');
  // Hai điểm gần nhau (Cầu Giấy) có chung tiền tố.
  const a = encodeGeohash(21.0369, 105.7905);
  const b = encodeGeohash(21.0371, 105.7907);
  assert.equal(a.slice(0, 6), b.slice(0, 6));
});

test('chuẩn hóa số điện thoại bị Excel mất số 0', () => {
  assert.equal(normalizePhone('912345678'), '0912345678');
  assert.equal(normalizePhone('+84 912 345 678'), '0912345678');
  assert.equal(normalizePhone('024.3791.2345'), '02437912345');
  assert.equal(normalizePhone(''), null);
});

test('dòng hợp lệ được chuyển đúng', () => {
  const { id, data, errors } = parseCourtRow(validRow, 2);
  assert.deepEqual(errors, []);
  assert.equal(id, 'court-hn-01');
  assert.equal(data.geohash.length, 9);
  assert.equal(data.status, 'active');
  assert.deepEqual(data.openHours, { mon: '06:00-22:00' });
  assert.deepEqual(data.amenities, ['lights', 'parking']);
  assert.equal(data.phone, '0912345678');
  assert.equal(data.zalo, null);
  assert.equal('ratingAvg' in data, false);
});

test('dòng sai báo lỗi kèm số dòng', () => {
  const { errors } = parseCourtRow(
    { ...validRow, lat: '210369', type: 'gym', priceMin: '500000', amenities: 'lights|wifi' },
    7,
  );
  assert.equal(errors.length, 4);
  assert.ok(errors.every((error) => error.startsWith('dòng 7:')));
});
