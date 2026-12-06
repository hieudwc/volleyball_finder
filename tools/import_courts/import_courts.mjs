#!/usr/bin/env node
// Import danh sách sân từ file CSV vào collection `courts` trên Firestore.
//
// Cách dùng (xem README.md cùng thư mục):
//   node import_courts.mjs courts.csv --dry-run   # chỉ kiểm tra, không ghi
//   node import_courts.mjs courts.csv             # ghi lên Firestore
//
// Cần biến môi trường GOOGLE_APPLICATION_CREDENTIALS trỏ tới file khóa
// service account (KHÔNG commit file này lên git).

import { readFileSync } from 'node:fs';
import { parse } from 'csv-parse/sync';
import { parseCourtRow } from './court_row.mjs';

const PROJECT_ID = 'volleyball-finder';
const BATCH_SIZE = 400; // Firestore giới hạn 500 thao tác mỗi batch.

function usage(message) {
  if (message) console.error(`Lỗi: ${message}\n`);
  console.error('Cách dùng: node import_courts.mjs <file.csv> [--dry-run]');
  process.exit(1);
}

const args = process.argv.slice(2);
const dryRun = args.includes('--dry-run');
const csvPath = args.find((arg) => !arg.startsWith('--'));
if (!csvPath) usage('chưa chỉ định file CSV');

let rows;
try {
  rows = parse(readFileSync(csvPath), {
    bom: true, // file lưu từ Excel thường có BOM
    columns: true,
    skip_empty_lines: true,
    trim: true,
  });
} catch (error) {
  usage(`không đọc được "${csvPath}": ${error.message}`);
}

// Dòng 1 là tiêu đề, dữ liệu bắt đầu từ dòng 2.
const parsed = rows.map((row, index) => parseCourtRow(row, index + 2));
const errors = parsed.flatMap((item) => item.errors);

const seen = new Map();
parsed.forEach((item, index) => {
  if (!item.id) return;
  if (seen.has(item.id)) {
    errors.push(`dòng ${index + 2}: trùng id "${item.id}" với dòng ${seen.get(item.id)}`);
  } else {
    seen.set(item.id, index + 2);
  }
});

if (errors.length > 0) {
  console.error(`Có ${errors.length} lỗi, chưa ghi gì lên Firestore:`);
  for (const error of errors) console.error(`  - ${error}`);
  process.exit(1);
}

console.log(`Đọc ${parsed.length} sân từ ${csvPath}, không có lỗi.`);
if (dryRun) {
  for (const { id, data } of parsed) {
    console.log(`  ${id}: ${data.name} (${data.district}) geohash=${data.geohash}`);
  }
  console.log('--dry-run: không ghi lên Firestore.');
  process.exit(0);
}

if (!process.env.GOOGLE_APPLICATION_CREDENTIALS) {
  usage(
    'chưa đặt GOOGLE_APPLICATION_CREDENTIALS (đường dẫn file khóa service account). ' +
      'Xem README.md.',
  );
}

const { initializeApp, applicationDefault } = await import('firebase-admin/app');
const { getFirestore, FieldValue, GeoPoint } = await import('firebase-admin/firestore');

initializeApp({ credential: applicationDefault(), projectId: PROJECT_ID });
const db = getFirestore();
const courts = db.collection('courts');

// Biết sân nào đã có để chỉ đặt createdAt/rating mặc định cho sân mới.
const refs = parsed.map(({ id }) => courts.doc(id));
const existing = new Set();
for (let i = 0; i < refs.length; i += BATCH_SIZE) {
  const snapshots = await db.getAll(...refs.slice(i, i + BATCH_SIZE));
  for (const snapshot of snapshots) if (snapshot.exists) existing.add(snapshot.id);
}

let created = 0;
let updated = 0;
for (let i = 0; i < parsed.length; i += BATCH_SIZE) {
  const batch = db.batch();
  for (const { id, data } of parsed.slice(i, i + BATCH_SIZE)) {
    const { lat, lng, ...rest } = data;
    const doc = {
      ...rest,
      location: new GeoPoint(lat, lng),
      updatedAt: FieldValue.serverTimestamp(),
      verifiedAt: FieldValue.serverTimestamp(),
    };
    if (existing.has(id)) {
      updated++;
    } else {
      created++;
      doc.createdAt = FieldValue.serverTimestamp();
      doc.photos = [];
      doc.ratingAvg ??= 0;
      doc.ratingCount ??= 0;
    }
    // merge: giữ các trường không có trong CSV (vd. photos, ownerId, rating thật).
    batch.set(courts.doc(id), doc, { merge: true });
  }
  await batch.commit();
}

console.log(`Xong: thêm mới ${created} sân, cập nhật ${updated} sân trên project ${PROJECT_ID}.`);
