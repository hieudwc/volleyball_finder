// Kiểm tra và chuyển một dòng CSV thành dữ liệu document `courts/{id}`.
// Tách riêng (không phụ thuộc Firebase) để test được bằng `node --test`.

export const COURT_TYPES = ['indoor', 'outdoor', 'beach'];
export const SURFACES = ['wood', 'concrete', 'sand', 'synthetic'];
export const AMENITIES = ['lights', 'parking', 'wc', 'locker', 'shower', 'drinks'];
export const STATUSES = ['active', 'pending', 'closed'];
export const DAYS = ['mon', 'tue', 'wed', 'thu', 'fri', 'sat', 'sun'];

const ID_PATTERN = /^[a-z0-9][a-z0-9_-]{2,63}$/;
const HOURS_PATTERN = /^([01]\d|2[0-3]):[0-5]\d-([01]\d|2[0-4]):[0-5]\d$/;
const GEOHASH_BASE32 = '0123456789bcdefghjkmnpqrstuvwxyz';

/** Mã hóa geohash chuẩn (mặc định 9 ký tự, sai số khoảng 5 m). */
export function encodeGeohash(lat, lng, precision = 9) {
  let latRange = [-90, 90];
  let lngRange = [-180, 180];
  let hash = '';
  let bit = 0;
  let ch = 0;
  let evenBit = true;
  while (hash.length < precision) {
    const range = evenBit ? lngRange : latRange;
    const value = evenBit ? lng : lat;
    const mid = (range[0] + range[1]) / 2;
    if (value >= mid) {
      ch = (ch << 1) | 1;
      range[0] = mid;
    } else {
      ch <<= 1;
      range[1] = mid;
    }
    evenBit = !evenBit;
    if (++bit === 5) {
      hash += GEOHASH_BASE32[ch];
      bit = 0;
      ch = 0;
    }
  }
  return hash;
}

/**
 * Excel hay làm mất số 0 đầu của số điện thoại (0912... -> 912...).
 * Số Việt Nam 9 chữ số thì thêm lại số 0; bỏ khoảng trắng, dấu chấm, gạch.
 */
export function normalizePhone(value) {
  const digits = String(value ?? '').replace(/[\s.\-()]/g, '');
  if (digits === '') return null;
  if (digits.startsWith('+84')) return `0${digits.slice(3)}`;
  if (/^\d{9}$/.test(digits)) return `0${digits}`;
  return digits;
}

/**
 * @param {Record<string, string>} row Một dòng CSV (tên cột → giá trị).
 * @param {number} line Số dòng trong file (để báo lỗi).
 * @returns {{ id: string, data: object, errors: string[] }}
 */
export function parseCourtRow(row, line) {
  const errors = [];
  const text = (key) => String(row[key] ?? '').trim();
  const required = (key) => {
    const value = text(key);
    if (value === '') errors.push(`dòng ${line}: thiếu "${key}"`);
    return value;
  };
  const number = (key, { min, max, integer = false, optional = false } = {}) => {
    const raw = text(key);
    if (raw === '') {
      if (!optional) errors.push(`dòng ${line}: thiếu "${key}"`);
      return null;
    }
    // Chấp nhận dấu phẩy thập phân kiểu Việt Nam (21,0369).
    const value = Number(raw.replace(',', '.'));
    if (!Number.isFinite(value) || (integer && !Number.isInteger(value))) {
      errors.push(`dòng ${line}: "${key}" không phải số hợp lệ (${raw})`);
      return null;
    }
    if ((min !== undefined && value < min) || (max !== undefined && value > max)) {
      errors.push(`dòng ${line}: "${key}" = ${value} nằm ngoài khoảng [${min}, ${max}]`);
      return null;
    }
    return value;
  };
  const oneOf = (key, allowed, fallback) => {
    const value = text(key).toLowerCase() || fallback;
    if (!allowed.includes(value)) {
      errors.push(`dòng ${line}: "${key}" = "${value}" không hợp lệ (chọn: ${allowed.join(', ')})`);
    }
    return value;
  };

  const id = required('id').toLowerCase();
  if (id && !ID_PATTERN.test(id)) {
    errors.push(`dòng ${line}: "id" chỉ gồm a-z, 0-9, "-", "_" (3–64 ký tự), vd. court-hn-01`);
  }
  const name = required('name');
  const address = required('address');
  const city = required('city');
  const district = required('district');
  const lat = number('lat', { min: 8, max: 24 }); // phạm vi lãnh thổ Việt Nam
  const lng = number('lng', { min: 102, max: 110 });
  const type = oneOf('type', COURT_TYPES);
  const surface = oneOf('surface', SURFACES);
  const courtCount = number('courtCount', { min: 1, max: 50, integer: true });
  const priceMin = number('priceMin', { min: 0, integer: true });
  const priceMax = number('priceMax', { min: 0, integer: true });
  if (priceMin !== null && priceMax !== null && priceMin > priceMax) {
    errors.push(`dòng ${line}: priceMin (${priceMin}) lớn hơn priceMax (${priceMax})`);
  }

  const openHours = {};
  for (const day of DAYS) {
    const value = text(`open_${day}`).replace(/\s/g, '');
    if (value === '') continue;
    if (!HOURS_PATTERN.test(value)) {
      errors.push(`dòng ${line}: "open_${day}" = "${value}" phải dạng HH:MM-HH:MM`);
      continue;
    }
    openHours[day] = value;
  }

  const amenities = [];
  for (const item of text('amenities').split(/[|;]/)) {
    const value = item.trim().toLowerCase();
    if (value === '') continue;
    if (!AMENITIES.includes(value)) {
      errors.push(`dòng ${line}: tiện ích "${value}" không hợp lệ (chọn: ${AMENITIES.join(', ')})`);
      continue;
    }
    if (!amenities.includes(value)) amenities.push(value);
  }

  const status = oneOf('status', STATUSES, 'active');
  const ratingAvg = number('ratingAvg', { min: 0, max: 5, optional: true });
  const ratingCount = number('ratingCount', { min: 0, integer: true, optional: true });

  const data = {
    name,
    address,
    city,
    district,
    lat,
    lng,
    geohash: lat !== null && lng !== null ? encodeGeohash(lat, lng) : null,
    type,
    surface,
    courtCount,
    priceMin,
    priceMax,
    openHours,
    amenities,
    phone: normalizePhone(row.phone),
    zalo: normalizePhone(row.zalo),
    googlePlaceId: text('googlePlaceId') || null,
    status,
  };
  // Chỉ ghi điểm đánh giá khi CSV có giá trị (dữ liệu demo); sân thật để
  // Cloud Function tính từ reviews.
  if (ratingAvg !== null) data.ratingAvg = ratingAvg;
  if (ratingCount !== null) data.ratingCount = ratingCount;

  return { id, data, errors };
}
