const express = require('express');
const bcrypt = require('bcryptjs');
const jwt = require('jsonwebtoken');
const crypto = require('crypto');
const { z } = require('zod');
const db = require('./db');
const auth = require('./middleware/auth');

const r = express.Router();
const wrap = (fn) => (req, res, next) => Promise.resolve(fn(req, res, next)).catch(next);

// ======================================================
// AUTHENTICATION
// ======================================================
r.post('/auth/register', wrap(async (req, res) => {
  const v = z.object({
    name: z.string().min(2),
    email: z.string().email(),
    phone: z.string().optional(),
    password: z.string().min(8),
  }).parse(req.body);

  const [existing] = await db.execute('SELECT id FROM users WHERE email=?', [v.email]);
  if (existing.length) return res.status(409).json({ message: 'Email sudah terdaftar' });

  const hash = await bcrypt.hash(v.password, 12);
  const [result] = await db.execute(
    'INSERT INTO users(name,email,phone,password_hash) VALUES(?,?,?,?)',
    [v.name, v.email, v.phone || null, hash]
  );
  const token = jwt.sign(
    { id: result.insertId, email: v.email },
    process.env.JWT_SECRET,
    { expiresIn: '7d' }
  );

  res.status(201).json({
    token,
    user: { id: result.insertId, name: v.name, email: v.email, phone: v.phone || null },
  });
}));

r.post('/auth/login', wrap(async (req, res) => {
  const v = z.object({ email: z.string().email(), password: z.string() }).parse(req.body);
  const [rows] = await db.execute('SELECT * FROM users WHERE email=?', [v.email]);
  if (!rows.length || !await bcrypt.compare(v.password, rows[0].password_hash)) {
    return res.status(401).json({ message: 'Email atau password salah' });
  }

  const user = rows[0];
  const token = jwt.sign(
    { id: user.id, email: user.email },
    process.env.JWT_SECRET,
    { expiresIn: '7d' }
  );
  res.json({ token, user: { id: user.id, name: user.name, email: user.email, phone: user.phone } });
}));

r.use(auth);

// ======================================================
// PROFILE & DASHBOARD
// ======================================================
r.get('/auth/me', wrap(async (req, res) => {
  const [rows] = await db.execute(
    'SELECT id,name,email,phone,created_at FROM users WHERE id=?',
    [req.user.id]
  );
  if (!rows.length) return res.status(404).json({ message: 'Pengguna tidak ditemukan' });
  res.json({ user: rows[0] });
}));

r.put('/profile', wrap(async (req, res) => {
  const v = z.object({ name: z.string().min(2).optional(), phone: z.string().optional() }).parse(req.body);
  await db.execute(
    'UPDATE users SET name=COALESCE(?,name), phone=COALESCE(?,phone) WHERE id=?',
    [v.name ?? null, v.phone ?? null, req.user.id]
  );
  const [rows] = await db.execute('SELECT id,name,email,phone FROM users WHERE id=?', [req.user.id]);
  res.json({ user: rows[0] });
}));

r.get('/dashboard', wrap(async (req, res) => {
  const [[expense]] = await db.execute(
    'SELECT COUNT(*) expenseCount, COALESCE(SUM(amount),0) spent FROM expenses WHERE user_id=?',
    [req.user.id]
  );
  const [[itinerary]] = await db.execute(
    'SELECT COUNT(*) itineraryCount FROM itineraries WHERE user_id=?', [req.user.id]
  );
  const [[documents]] = await db.execute(
    'SELECT COUNT(*) documentCount FROM documents WHERE user_id=?', [req.user.id]
  );
  const [next] = await db.execute(
    'SELECT id,title,location,start_at,status FROM itineraries WHERE user_id=? AND start_at >= NOW() ORDER BY start_at LIMIT 1',
    [req.user.id]
  );
  res.json({
    ...expense,
    itineraryCount: itinerary.itineraryCount,
    documentCount: documents.documentCount,
    nextAgenda: next[0] || null,
  });
}));

// ======================================================
// PERSONAL BUDGET
// ======================================================
r.get('/budget', wrap(async (req, res) => {
  const [rows] = await db.execute('SELECT id,total_amount FROM user_budgets WHERE user_id=?', [req.user.id]);
  res.json({ budget: rows[0] || { total_amount: 0 } });
}));

r.put('/budget', wrap(async (req, res) => {
  const amount = Number(req.body?.total_amount);
  if (!Number.isSafeInteger(amount) || amount < 0) {
    return res.status(400).json({ message: 'Total anggaran harus berupa angka bulat tidak negatif' });
  }
  await db.execute(
    'INSERT INTO user_budgets(user_id,total_amount) VALUES(?,?) ON DUPLICATE KEY UPDATE total_amount=VALUES(total_amount)',
    [req.user.id, amount]
  );
  const [rows] = await db.execute('SELECT id,total_amount FROM user_budgets WHERE user_id=?', [req.user.id]);
  res.json({ budget: rows[0] });
}));

// ======================================================
// PERSONAL RESOURCES
// ======================================================
const resources = {
  itineraries: { table: 'itineraries', fields: ['title', 'description', 'location', 'start_at', 'end_at', 'status'], timestamp: 'created_at' },
  expenses: { table: 'expenses', fields: ['title', 'category', 'amount', 'date', 'notes'], timestamp: 'created_at' },
  documents: { table: 'documents', fields: ['title', 'file_path', 'mime_type'], timestamp: 'created_at' },
  'crowd-reports': { table: 'crowd_reports', fields: ['area', 'crowd_level', 'notes'], timestamp: 'created_at' },
  'manasik-progress': { table: 'manasik_progress', fields: ['lesson_key', 'completed'], timestamp: 'updated_at' },
  'family-members': { table: 'family_members', fields: ['name', 'phone', 'relationship'], timestamp: 'created_at' },
};

for (const [route, cfg] of Object.entries(resources)) {
  const columns = cfg.fields.join(',');
  const timestamp = cfg.timestamp;

  r.get('/' + route, wrap(async (req, res) => {
    const [rows] = await db.execute(
      `SELECT id,${columns},${timestamp} FROM ${cfg.table} WHERE user_id=? ORDER BY id DESC`,
      [req.user.id]
    );
    res.json({ data: rows });
  }));

  r.post('/' + route, wrap(async (req, res) => {
    const body = req.body || {};
    const fields = cfg.fields.filter((key) => body[key] !== undefined);
    if (!fields.length) return res.status(400).json({ message: 'Tidak ada kolom data yang dapat disimpan' });

    if (route === 'manasik-progress' && body.lesson_key) {
      const [existing] = await db.execute(
        'SELECT id FROM manasik_progress WHERE user_id=? AND lesson_key=? ORDER BY id DESC LIMIT 1',
        [req.user.id, body.lesson_key]
      );
      if (existing.length) {
        await db.execute(
          'UPDATE manasik_progress SET completed=? WHERE id=? AND user_id=?',
          [!!body.completed, existing[0].id, req.user.id]
        );
        const [rows] = await db.execute(
          `SELECT id,${columns},${timestamp} FROM ${cfg.table} WHERE id=? AND user_id=?`,
          [existing[0].id, req.user.id]
        );
        return res.json(rows[0]);
      }
    }

    const values = fields.map((key) => body[key]);
    const placeholders = fields.map(() => '?').join(',');
    const [result] = await db.execute(
      `INSERT INTO ${cfg.table}(user_id,${fields.join(',')}) VALUES(?,${placeholders})`,
      [req.user.id, ...values]
    );
    const [rows] = await db.execute(
      `SELECT id,${columns},${timestamp} FROM ${cfg.table} WHERE id=? AND user_id=?`,
      [result.insertId, req.user.id]
    );
    res.status(201).json(rows[0]);
  }));

  r.put('/' + route + '/:id', wrap(async (req, res) => {
    const body = req.body || {};
    const fields = cfg.fields.filter((key) => body[key] !== undefined);
    if (!fields.length) return res.status(400).json({ message: 'Tidak ada perubahan yang dikirim' });
    await db.execute(
      `UPDATE ${cfg.table} SET ${fields.map((key) => `${key}=?`).join(',')} WHERE id=? AND user_id=?`,
      [...fields.map((key) => body[key]), req.params.id, req.user.id]
    );
    const [rows] = await db.execute(
      `SELECT id,${columns},${timestamp} FROM ${cfg.table} WHERE id=? AND user_id=?`,
      [req.params.id, req.user.id]
    );
    if (!rows.length) return res.status(404).json({ message: 'Data tidak ditemukan' });
    res.json(rows[0]);
  }));

  r.delete('/' + route + '/:id', wrap(async (req, res) => {
    const [result] = await db.execute(
      `DELETE FROM ${cfg.table} WHERE id=? AND user_id=?`,
      [req.params.id, req.user.id]
    );
    if (!result.affectedRows) return res.status(404).json({ message: 'Data tidak ditemukan' });
    res.json({ message: 'Data dihapus' });
  }));
}

// ======================================================
// EXPLORE: TRANSPORTATION CATALOG
// ======================================================
r.get('/explore/trains', wrap(async (req, res) => {
  const q = String(req.query.q || '').trim();
  const city = String(req.query.city || '').trim();
  const type = String(req.query.type || '').trim();
  const where = ['active=1'];
  const params = [];

  if (q) {
    where.push('(name LIKE ? OR operator_name LIKE ? OR route_label LIKE ? OR description LIKE ?)');
    const like = `%${q}%`;
    params.push(like, like, like, like);
  }
  if (city && ['Makkah', 'Madinah', 'Jeddah'].includes(city)) {
    where.push('(origin_city=? OR destination_city=?)');
    params.push(city, city);
  }
  if (type && ['train', 'bus', 'local'].includes(type)) {
    where.push('transport_type=?');
    params.push(type);
  }

  const [rows] = await db.execute(
    `SELECT id,transport_type AS transportType,name,operator_name AS operatorName,
      origin_city AS originCity,destination_city AS destinationCity,route_label AS routeLabel,
      description,duration_label AS durationLabel,price_sar AS priceSar,
      booking_url AS bookingUrl,source_url AS sourceUrl,updated_at AS updatedAt
     FROM explore_transports WHERE ${where.join(' AND ')} ORDER BY transport_type,name`,
    params
  );
  res.json({ data: rows, sourceStatus: 'catalog', message: 'Informasi katalog; jadwal dan tarif perlu dikonfirmasi pada operator.' });
}));

// ======================================================
// EXPLORE: HOTEL CATALOG
// ======================================================
r.get('/explore/hotels', wrap(async (req, res) => {
  const q = String(req.query.q || '').trim();
  const city = String(req.query.city || '').trim();
  const sort = String(req.query.sort || 'recommended');
  const maxPrice = req.query.maxPrice == null ? null : Number(req.query.maxPrice);
  const where = ['active=1'];
  const params = [];

  if (q) {
    where.push('(name LIKE ? OR city LIKE ? OR area LIKE ? OR address LIKE ? OR description LIKE ?)');
    const like = `%${q}%`;
    params.push(like, like, like, like, like);
  }
  if (city && ['Makkah', 'Madinah'].includes(city)) {
    where.push('city=?');
    params.push(city);
  }
  if (maxPrice != null && Number.isFinite(maxPrice) && maxPrice >= 0) {
    where.push('(price_per_night_sar IS NULL OR price_per_night_sar<=?)');
    params.push(maxPrice);
  }

  const orderBy = sort === 'price'
    ? 'price_per_night_sar IS NULL, price_per_night_sar ASC, name ASC'
    : sort === 'rating'
      ? 'rating IS NULL, rating DESC, name ASC'
      : 'city ASC, name ASC';

  const [rows] = await db.execute(
    `SELECT id,name,city,area,address,latitude,longitude,distance_km AS distanceKm,
      price_per_night_sar AS pricePerNightSar,rating,description,facilities,
      booking_url AS bookingUrl,map_url AS mapUrl,source_url AS sourceUrl,updated_at AS updatedAt
     FROM explore_hotels WHERE ${where.join(' AND ')} ORDER BY ${orderBy}`,
    params
  );
  res.json({ data: rows, sourceStatus: 'catalog', message: 'Harga dan ketersediaan perlu dikonfirmasi pada penyedia.' });
}));


// ======================================================
// FAMILY / LINGKAR PERJALANAN
// Membutuhkan tabel family_trips, family_trip_members,
// family_trip_invitations, dan family_locations.
// ======================================================
async function findActiveTripMember(tripId, uid) {
  const [rows] = await db.execute(
    `SELECT id, role FROM family_trip_members
     WHERE trip_id=? AND user_id=? AND status='active' LIMIT 1`,
    [tripId, uid]
  );
  return rows[0] || null;
}

function parseCoordinates(body) {
  const latitude = Number(body?.latitude);
  const longitude = Number(body?.longitude);
  const accuracy = body?.accuracy == null ? null : Number(body.accuracy);

  if (!Number.isFinite(latitude) || latitude < -90 || latitude > 90 ||
      !Number.isFinite(longitude) || longitude < -180 || longitude > 180 ||
      (accuracy !== null && (!Number.isFinite(accuracy) || accuracy < 0))) {
    return null;
  }
  return { latitude, longitude, accuracy };
}

// Membuat lingkar perjalanan. Pembuat otomatis menjadi owner.
r.post('/family/trips', wrap(async (req, res) => {
  const name = String(req.body?.name || '').trim();
  if (name.length < 2 || name.length > 150) {
    return res.status(400).json({ message: 'Nama perjalanan harus 2-150 karakter' });
  }

  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();
    const [trip] = await connection.execute(
      'INSERT INTO family_trips(name,owner_id) VALUES(?,?)',
      [name, req.user.id]
    );
    await connection.execute(
      `INSERT INTO family_trip_members(trip_id,user_id,role,status)
       VALUES(?,?,'owner','active')`,
      [trip.insertId, req.user.id]
    );
    await connection.commit();
    res.status(201).json({
      message: 'Lingkar perjalanan berhasil dibuat',
      data: { id: trip.insertId, name, ownerId: req.user.id, role: 'owner' },
    });
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}));

r.get('/family/trips', wrap(async (req, res) => {
  const [rows] = await db.execute(
    `SELECT t.id,t.name,t.owner_id AS ownerId,t.status,
       t.created_at AS createdAt,m.role
     FROM family_trip_members m
     JOIN family_trips t ON t.id=m.trip_id
     WHERE m.user_id=? AND m.status='active' AND t.status='active'
     ORDER BY t.created_at DESC`,
    [req.user.id]
  );
  res.json({ data: rows });
}));

// Undangan ditujukan ke email akun yang sudah terdaftar.
r.post('/family/trips/:id/invitations', wrap(async (req, res) => {
  const tripId = Number(req.params.id);
  const member = await findActiveTripMember(tripId, req.user.id);
  if (!member || member.role !== 'owner') {
    return res.status(403).json({ message: 'Hanya pemilik perjalanan yang dapat mengundang anggota' });
  }

  const email = String(req.body?.email || '').trim().toLowerCase();
  if (!z.string().email().safeParse(email).success) {
    return res.status(400).json({ message: 'Email undangan tidak valid' });
  }

  const [users] = await db.execute(
    'SELECT id,email FROM users WHERE LOWER(email)=?',
    [email]
  );
  if (!users.length) {
    return res.status(404).json({ message: 'Email belum terdaftar. Minta anggota membuat akun terlebih dahulu.' });
  }
  if (String(users[0].id) === String(req.user.id)) {
    return res.status(400).json({ message: 'Tidak dapat mengundang akun sendiri' });
  }
  if (await findActiveTripMember(tripId, users[0].id)) {
    return res.status(409).json({ message: 'Pengguna sudah menjadi anggota perjalanan' });
  }

  const inviteCode = crypto.randomBytes(24).toString('hex');
  const [result] = await db.execute(
    `INSERT INTO family_trip_invitations
       (trip_id,invited_by,invitee_email,invite_code,expires_at)
     VALUES(?,?,?,?,DATE_ADD(NOW(),INTERVAL 7 DAY))`,
    [tripId, req.user.id, email, inviteCode]
  );

  res.status(201).json({
    message: 'Undangan berhasil dibuat',
    data: { id: result.insertId, email, inviteCode, expiresInDays: 7 },
  });
}));

r.get('/family/invitations', wrap(async (req, res) => {
  const [rows] = await db.execute(
    `SELECT i.id,i.invite_code AS inviteCode,i.status,
       i.expires_at AS expiresAt,t.id AS tripId,t.name AS tripName,
       sender.name AS invitedByName
     FROM family_trip_invitations i
     JOIN family_trips t ON t.id=i.trip_id
     JOIN users sender ON sender.id=i.invited_by
     JOIN users receiver ON receiver.id=?
     WHERE LOWER(i.invitee_email)=LOWER(receiver.email)
       AND i.status='pending' AND i.expires_at>NOW()
     ORDER BY i.created_at DESC`,
    [req.user.id]
  );
  res.json({ data: rows });
}));

r.post('/family/invitations/:code/accept', wrap(async (req, res) => {
  const connection = await db.getConnection();
  try {
    await connection.beginTransaction();
    const [rows] = await connection.execute(
      `SELECT i.* FROM family_trip_invitations i
       JOIN users u ON u.id=?
       WHERE i.invite_code=? AND LOWER(i.invitee_email)=LOWER(u.email)
         AND i.status='pending' AND i.expires_at>NOW()
       LIMIT 1 FOR UPDATE`,
      [req.user.id, String(req.params.code)]
    );

    if (!rows.length) {
      await connection.rollback();
      return res.status(404).json({ message: 'Undangan tidak ditemukan, kedaluwarsa, atau bukan milik akun ini' });
    }

    const invitation = rows[0];
    await connection.execute(
      `INSERT INTO family_trip_members(trip_id,user_id,role,status)
       VALUES(?,?,'member','active')
       ON DUPLICATE KEY UPDATE role='member',status='active'`,
      [invitation.trip_id, req.user.id]
    );
    await connection.execute(
      `UPDATE family_trip_invitations
       SET status='accepted',accepted_by=? WHERE id=?`,
      [req.user.id, invitation.id]
    );
    await connection.commit();
    res.json({ message: 'Berhasil bergabung ke perjalanan', tripId: invitation.trip_id });
  } catch (error) {
    await connection.rollback();
    throw error;
  } finally {
    connection.release();
  }
}));

r.get('/family/trips/:id/members', wrap(async (req, res) => {
  const tripId = Number(req.params.id);
  if (!await findActiveTripMember(tripId, req.user.id)) {
    return res.status(403).json({ message: 'Akses perjalanan ditolak' });
  }

  const [rows] = await db.execute(
    `SELECT u.id AS userId,u.name,u.email,m.role,
       m.joined_at AS joinedAt,l.latitude,l.longitude,l.accuracy,
       l.is_sharing AS isSharing,l.last_seen_at AS lastSeenAt
     FROM family_trip_members m
     JOIN users u ON u.id=m.user_id
     LEFT JOIN family_locations l
       ON l.trip_id=m.trip_id AND l.user_id=m.user_id
     WHERE m.trip_id=? AND m.status='active'
     ORDER BY m.role DESC,u.name ASC`,
    [tripId]
  );
  res.json({ data: rows });
}));

// Aktifkan berbagi lokasi dan simpan koordinat awal.
r.post('/family/location/start', wrap(async (req, res) => {
  const tripId = Number(req.body?.tripId);
  const coords = parseCoordinates(req.body);
  if (!Number.isSafeInteger(tripId) || tripId <= 0 || !coords) {
    return res.status(400).json({ message: 'Trip ID atau koordinat GPS tidak valid' });
  }
  if (!await findActiveTripMember(tripId, req.user.id)) {
    return res.status(403).json({ message: 'Bukan anggota aktif perjalanan' });
  }

  await db.execute(
    `INSERT INTO family_locations
       (trip_id,user_id,latitude,longitude,accuracy,is_sharing,last_seen_at)
     VALUES(?,?,?,?,?,1,NOW())
     ON DUPLICATE KEY UPDATE latitude=VALUES(latitude),
       longitude=VALUES(longitude),accuracy=VALUES(accuracy),
       is_sharing=1,last_seen_at=NOW()`,
    [tripId, req.user.id, coords.latitude, coords.longitude, coords.accuracy]
  );
  res.json({ message: 'Berbagi lokasi berhasil diaktifkan' });
}));

// Update lokasi berkala selama berbagi lokasi aktif.
r.put('/family/location', wrap(async (req, res) => {
  const tripId = Number(req.body?.tripId);
  const coords = parseCoordinates(req.body);
  if (!Number.isSafeInteger(tripId) || tripId <= 0 || !coords) {
    return res.status(400).json({ message: 'Trip ID atau koordinat GPS tidak valid' });
  }
  if (!await findActiveTripMember(tripId, req.user.id)) {
    return res.status(403).json({ message: 'Bukan anggota aktif perjalanan' });
  }

  const [result] = await db.execute(
    `UPDATE family_locations
     SET latitude=?,longitude=?,accuracy=?,last_seen_at=NOW()
     WHERE trip_id=? AND user_id=? AND is_sharing=1`,
    [coords.latitude, coords.longitude, coords.accuracy, tripId, req.user.id]
  );
  if (!result.affectedRows) {
    return res.status(409).json({ message: 'Aktifkan berbagi lokasi terlebih dahulu' });
  }
  res.json({ message: 'Lokasi berhasil diperbarui' });
}));

r.post('/family/location/stop', wrap(async (req, res) => {
  const tripId = Number(req.body?.tripId);
  if (!Number.isSafeInteger(tripId) || tripId <= 0) {
    return res.status(400).json({ message: 'Trip ID tidak valid' });
  }
  if (!await findActiveTripMember(tripId, req.user.id)) {
    return res.status(403).json({ message: 'Bukan anggota aktif perjalanan' });
  }

  await db.execute(
    'UPDATE family_locations SET is_sharing=0 WHERE trip_id=? AND user_id=?',
    [tripId, req.user.id]
  );
  res.json({ message: 'Berbagi lokasi berhasil dihentikan' });
}));

r.get('/family/trips/:id/locations', wrap(async (req, res) => {
  const tripId = Number(req.params.id);
  if (!await findActiveTripMember(tripId, req.user.id)) {
    return res.status(403).json({ message: 'Akses perjalanan ditolak' });
  }

  const [rows] = await db.execute(
    `SELECT u.id AS userId,u.name,l.latitude,l.longitude,
       l.accuracy,l.last_seen_at AS lastSeenAt
     FROM family_locations l
     JOIN users u ON u.id=l.user_id
     JOIN family_trip_members m
       ON m.trip_id=l.trip_id AND m.user_id=l.user_id
     WHERE l.trip_id=? AND l.is_sharing=1 AND m.status='active'
     ORDER BY l.last_seen_at DESC`,
    [tripId]
  );
  res.json({ data: rows });
}));

r.post('/family/trips/:id/leave', wrap(async (req, res) => {
  const tripId = Number(req.params.id);
  const member = await findActiveTripMember(tripId, req.user.id);
  if (!member) return res.status(404).json({ message: 'Keanggotaan tidak ditemukan' });
  if (member.role === 'owner') {
    return res.status(400).json({ message: 'Pemilik tidak dapat keluar. Akhiri perjalanan terlebih dahulu.' });
  }

  await db.execute(
    `UPDATE family_trip_members SET status='left'
     WHERE trip_id=? AND user_id=?`,
    [tripId, req.user.id]
  );
  await db.execute(
    'UPDATE family_locations SET is_sharing=0 WHERE trip_id=? AND user_id=?',
    [tripId, req.user.id]
  );
  res.json({ message: 'Berhasil keluar dari perjalanan' });
}));

r.post('/family/trips/:id/end', wrap(async (req, res) => {
  const tripId = Number(req.params.id);
  const member = await findActiveTripMember(tripId, req.user.id);
  if (!member || member.role !== 'owner') {
    return res.status(403).json({ message: 'Hanya pemilik yang dapat mengakhiri perjalanan' });
  }

  await db.execute('UPDATE family_trips SET status=? WHERE id=?', ['ended', tripId]);
  await db.execute('UPDATE family_locations SET is_sharing=0 WHERE trip_id=?', [tripId]);
  await db.execute('UPDATE family_trip_members SET status=? WHERE trip_id=?', ['left', tripId]);
  res.json({ message: 'Perjalanan berhasil diakhiri' });
}));


module.exports = r;
