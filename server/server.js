const express = require('express');
const http = require('http');
const cors = require('cors');
const crypto = require('crypto');
const { Server } = require('socket.io');

const app = express();
app.disable('x-powered-by');
app.use(cors({
  origin: process.env.ALLOWED_ORIGIN || '*',
  methods: ['GET'],
}));
app.get('/health', (_req, res) => {
  res.json({
    name: 'Modren Screen Share AP signaling',
    status: 'ok',
    activeRooms: rooms.size,
  });
});

const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: process.env.ALLOWED_ORIGIN || '*',
    methods: ['GET', 'POST'],
  },
  maxHttpBufferSize: 1e6,
  pingInterval: 25000,
  pingTimeout: 20000,
});
const rooms = new Map();
const ROOM_TTL_MS = 30 * 60 * 1000;
const MAX_PEERS = 3;

function makePin() {
  return String(crypto.randomInt(100000, 1000000));
}

function sendAck(ack, data) {
  if (typeof ack === 'function') ack(data);
}

io.on('connection', (socket) => {
  socket.on('room:create', (_payload, ack) => {
    let pin = makePin();
    while (rooms.has(pin)) pin = makePin();

    rooms.set(pin, {
      host: socket.id,
      peers: new Set([socket.id]),
      createdAt: Date.now(),
    });
    socket.join(pin);
    sendAck(ack, { ok: true, pin });
  });

  socket.on('room:join', (payload = {}, ack) => {
    const pin = String(payload.pin || '');
    if (!/^\d{6}$/.test(pin)) {
      return sendAck(ack, { ok: false, error: 'PIN must contain six digits' });
    }

    const room = rooms.get(pin);
    if (!room || Date.now() - room.createdAt > ROOM_TTL_MS) {
      rooms.delete(pin);
      return sendAck(ack, { ok: false, error: 'Room not found or expired' });
    }
    if (room.peers.size >= MAX_PEERS) {
      return sendAck(ack, { ok: false, error: 'Room is full' });
    }

    room.peers.add(socket.id);
    socket.join(pin);
    socket.to(pin).emit('peer:joined', { peerId: socket.id });
    sendAck(ack, { ok: true, hostId: room.host });
  });

  for (const event of ['webrtc:offer', 'webrtc:answer', 'webrtc:ice']) {
    socket.on(event, (payload = {}) => {
      const pin = String(payload.pin || '');
      if (!/^\d{6}$/.test(pin) || !rooms.has(pin)) return;
      const room = rooms.get(pin);
      if (!room.peers.has(socket.id)) return;
      socket.to(pin).emit(event, { from: socket.id, payload: payload.payload });
    });
  }

  socket.on('disconnect', () => {
    for (const [pin, room] of rooms) {
      if (!room.peers.delete(socket.id)) continue;
      socket.to(pin).emit('peer:left', { peerId: socket.id });
      // A room cannot be used once its creator has left.
      if (room.host === socket.id || room.peers.size === 0) {
        rooms.delete(pin);
        io.to(pin).emit('room:closed', { reason: 'Host disconnected' });
      }
    }
  });
});

const port = Number(process.env.PORT || 3000);
server.listen(port, '0.0.0.0', () => {
  console.log(`Signaling server listening on 0.0.0.0:${port}`);
});
