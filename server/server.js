const express = require('express');
const http = require('http');
const cors = require('cors');
const crypto = require('crypto');
const { Server } = require('socket.io');

const app = express();
app.use(cors());
app.get('/health', (_req, res) => {
  res.json({ name: 'Modren Screen Share AP signaling', status: 'ok' });
});

const server = http.createServer(app);
const io = new Server(server, {
  cors: {
    origin: process.env.ALLOWED_ORIGIN || '*',
    methods: ['GET', 'POST'],
  },
});
const rooms = new Map();

function makePin() {
  return String(crypto.randomInt(100000, 1000000));
}

io.on('connection', (socket) => {
  socket.on('room:create', (ack = () => {}) => {
    let pin = makePin();
    while (rooms.has(pin)) pin = makePin();
    rooms.set(pin, {
      host: socket.id,
      peers: new Set([socket.id]),
      createdAt: Date.now(),
    });
    socket.join(pin);
    ack({ ok: true, pin });
  });

  socket.on('room:join', ({ pin }, ack = () => {}) => {
    const room = rooms.get(String(pin || ''));
    if (!room || Date.now() - room.createdAt > 30 * 60 * 1000) {
      return ack({ ok: false, error: 'Room not found or expired' });
    }
    if (room.peers.size >= 3) {
      return ack({ ok: false, error: 'Room is full' });
    }
    room.peers.add(socket.id);
    socket.join(String(pin));
    socket.to(String(pin)).emit('peer:joined', { peerId: socket.id });
    ack({ ok: true, hostId: room.host });
  });

  for (const event of ['webrtc:offer', 'webrtc:answer', 'webrtc:ice']) {
    socket.on(event, ({ pin, payload }) => {
      if (typeof pin !== 'string' || !rooms.has(pin)) return;
      socket.to(pin).emit(event, { from: socket.id, payload });
    });
  }

  socket.on('disconnect', () => {
    for (const [pin, room] of rooms) {
      if (room.peers.delete(socket.id)) {
        socket.to(pin).emit('peer:left', { peerId: socket.id });
        if (room.peers.size === 0) rooms.delete(pin);
      }
    }
  });
});

const port = process.env.PORT || 3000;
server.listen(port, '0.0.0.0', () => {
  console.log(`Signaling server listening on ${port}`);
});
