require('dotenv').config();

const express = require('express');
const http = require('http');
const cors = require('cors');
const helmet = require('helmet');
const jwt = require('jsonwebtoken');
const { Server } = require('socket.io');
const pool = require('./db');
const routes = require('./routes');

const app = express();
app.use(helmet());
app.use(cors({
  origin: process.env.CORS_ORIGIN === '*' ? true : process.env.CORS_ORIGIN,
}));
app.use(express.json({ limit: '10mb' }));

app.get('/health', async (req, res) => {
  try {
    await pool.query('SELECT 1');
    res.json({ status: 'ok', database: 'connected' });
  } catch (error) {
    res.status(503).json({ status: 'error', database: 'disconnected' });
  }
});

app.use('/api', routes);

app.use((error, req, res, next) => {
  console.error(error);
  if (error && error.name === 'ZodError') {
    return res.status(400).json({
      message: 'Validasi data gagal',
      details: error.issues,
    });
  }
  res.status(500).json({ message: 'Terjadi kesalahan server' });
});

const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: process.env.CORS_ORIGIN === '*' ? true : process.env.CORS_ORIGIN,
  },
});

// Socket.IO memakai JWT yang sama dengan REST API.
// Client mengirim token melalui auth: { token: 'JWT' }.
io.use((socket, next) => {
  try {
    const token = socket.handshake.auth?.token;
    if (!token) return next(new Error('Token autentikasi diperlukan'));

    const decoded = jwt.verify(token, process.env.JWT_SECRET);
    if (!decoded?.id) return next(new Error('Token tidak valid'));

    socket.data.userId = Number(decoded.id);
    next();
  } catch (error) {
    next(new Error('Autentikasi Socket.IO gagal'));
  }
});

io.on('connection', (socket) => {
  // Bergabung ke ruang perjalanan hanya jika user anggota aktif.
  socket.on('family:join', async (payload, acknowledge) => {
    const reply = typeof acknowledge === 'function' ? acknowledge : () => {};
    try {
      const tripId = Number(payload?.tripId);
      if (!Number.isSafeInteger(tripId) || tripId <= 0) {
        return reply({ ok: false, message: 'Trip ID tidak valid' });
      }

      const [members] = await pool.execute(
        `SELECT id FROM family_trip_members
         WHERE trip_id=? AND user_id=? AND status='active' LIMIT 1`,
        [tripId, socket.data.userId]
      );
      if (!members.length) {
        return reply({ ok: false, message: 'Bukan anggota aktif perjalanan' });
      }

      socket.join(`family:${tripId}`);
      reply({ ok: true, tripId });
    } catch (error) {
      console.error('family:join error:', error);
      reply({ ok: false, message: 'Gagal bergabung ke ruang perjalanan' });
    }
  });

  // Lokasi divalidasi, disimpan hanya jika sharing aktif,
  // lalu dikirim ke anggota lain di ruang perjalanan.
  socket.on('family:location:update', async (payload, acknowledge) => {
    const reply = typeof acknowledge === 'function' ? acknowledge : () => {};
    try {
      const tripId = Number(payload?.tripId);
      const latitude = Number(payload?.latitude);
      const longitude = Number(payload?.longitude);
      const accuracy = payload?.accuracy == null ? null : Number(payload.accuracy);

      if (!Number.isSafeInteger(tripId) || tripId <= 0 ||
          !Number.isFinite(latitude) || latitude < -90 || latitude > 90 ||
          !Number.isFinite(longitude) || longitude < -180 || longitude > 180 ||
          (accuracy !== null && (!Number.isFinite(accuracy) || accuracy < 0))) {
        return reply({ ok: false, message: 'Data koordinat tidak valid' });
      }

      const [result] = await pool.execute(
        `UPDATE family_locations fl
         JOIN family_trip_members fm
           ON fm.trip_id=fl.trip_id AND fm.user_id=fl.user_id
         SET fl.latitude=?,fl.longitude=?,fl.accuracy=?,fl.last_seen_at=NOW()
         WHERE fl.trip_id=? AND fl.user_id=? AND fl.is_sharing=1
           AND fm.status='active'`,
        [latitude, longitude, accuracy, tripId, socket.data.userId]
      );

      if (!result.affectedRows) {
        return reply({
          ok: false,
          message: 'Aktifkan berbagi lokasi melalui API terlebih dahulu',
        });
      }

      const update = {
        tripId,
        userId: socket.data.userId,
        latitude,
        longitude,
        accuracy,
        updatedAt: new Date().toISOString(),
      };
      socket.to(`family:${tripId}`).emit('family:location:updated', update);
      reply({ ok: true });
    } catch (error) {
      console.error('family:location:update error:', error);
      reply({ ok: false, message: 'Gagal memperbarui lokasi' });
    }
  });

  socket.on('family:leave', (payload) => {
    const tripId = Number(payload?.tripId);
    if (Number.isSafeInteger(tripId) && tripId > 0) {
      socket.leave(`family:${tripId}`);
    }
  });

  socket.on('disconnect', () => {
    // Tidak mengubah status sharing otomatis; status dikendalikan
    // oleh tombol berhenti berbagi di aplikasi.
  });
});

const port = Number(process.env.PORT || 3000);
server.listen(port, () => {
  console.log(`SHAFARAH API listening on ${port}`);
});
