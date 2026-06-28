require('dotenv').config();
const express = require('express');
const cors = require('cors');
const morgan = require('morgan');
const connectDB = require('./config/db');

const app = express();
const PORT = process.env.PORT || 8080;

app.use(cors({ origin: true, credentials: true }));
app.use(express.json());
app.use(morgan('dev'));

const demoZones = [
  {
    id: 'zone-building-a',
    name: 'Building A',
    description: 'Main office building',
    type: 'BUILDING',
    parentZoneId: null,
    childZoneIds: ['zone-floor-1', 'zone-floor-2'],
    nodeIds: ['node-101', 'node-102'],
    createdAt: new Date().toISOString(),
    children: [
      {
        id: 'zone-floor-1',
        name: 'Floor 1',
        description: 'North wing',
        type: 'FLOOR',
        parentZoneId: 'zone-building-a',
        childZoneIds: ['zone-room-101', 'zone-room-102', 'zone-room-103'],
        nodeIds: ['node-101'],
        createdAt: new Date().toISOString(),
        children: [
          {
            id: 'zone-room-101',
            name: 'Room 101',
            description: 'Conference room',
            type: 'ROOM',
            parentZoneId: 'zone-floor-1',
            childZoneIds: [],
            nodeIds: ['node-101'],
            createdAt: new Date().toISOString(),
          },
        ],
      },
    ],
  },
];

const demoOccupancy = [
  {
    id: 'occ-001',
    employeeId: 'emp-001',
    employeeName: 'John Doe',
    zoneName: 'Room 101',
    zoneId: 'zone-room-101',
    gateId: 'gate-101',
    entryTime: new Date().toISOString(),
    exitTime: null,
    status: 'INSIDE',
  },
];

app.get('/api/health', (_req, res) => {
  res.json({
    status: 'ok',
    timestamp: new Date().toISOString(),
    mongodb: process.env.MONGODB_URI || 'mongodb://127.0.0.1:27017/sentinel',
  });
});

app.post('/api/auth/login', (req, res) => {
  const { email, password } = req.body || {};

  if (email === 'test@gmail.com' && password === '12345678') {
    return res.json({
      token: 'demo-token',
      user: {
        id: 'demo-admin',
        name: 'Demo Admin',
        email,
        role: 'Admin',
        department: 'Security Operations',
        status: 'ACTIVE',
      },
    });
  }

  return res.status(401).json({ message: 'Invalid email or password.' });
});

app.get('/api/auth/me', (req, res) => {
  const token = req.headers.authorization?.split(' ')[1];
  if (token === 'demo-token') {
    return res.json({
      id: 'demo-admin',
      name: 'Demo Admin',
      email: 'test@gmail.com',
      role: 'Admin',
      department: 'Security Operations',
      status: 'ACTIVE',
    });
  }

  return res.status(401).json({ message: 'Unauthorized' });
});

app.get('/api/alerts', (_req, res) => res.json([]));
app.get('/api/sensors', (_req, res) => res.json([]));
app.get('/api/sensors/latest', (_req, res) => res.json({}));
app.get('/api/devices', (_req, res) => res.json([]));
app.get('/api/access/logs', (_req, res) => res.json([]));

app.get('/api/zones', (_req, res) => res.json(demoZones));
app.get('/api/zones/tree', (_req, res) => res.json({ zones: demoZones }));
app.get('/api/zones/:id/nodes', (req, res) => {
  const zone = demoZones.flatMap((z) => [z, ...(z.children || [])]).find((item) => item.id === req.params.id);
  res.json({ zoneId: req.params.id, nodes: zone?.nodeIds?.map((id) => ({ id, name: id, status: 'ACTIVE' })) || [] });
});

app.get('/api/occupancy', (_req, res) => res.json({ occupancy: demoOccupancy, totalOccupants: demoOccupancy.length }));
app.get('/api/occupancy/zone/:zoneId', (req, res) => res.json({ zoneId: req.params.zoneId, zoneName: 'Room 101', occupancy: demoOccupancy, totalOccupants: demoOccupancy.length }));
app.post('/api/occupancy/checkin', (req, res) => res.json({ ok: true, occupancy: req.body }));
app.post('/api/occupancy/checkout', (req, res) => res.json({ ok: true, occupancy: req.body }));

app.use((req, res) => {
  res.status(404).json({ message: `Route ${req.method} ${req.originalUrl} not found.` });
});

app.use((err, _req, res, _next) => {
  console.error('Unhandled error:', err);
  res.status(500).json({ message: 'Internal server error.' });
});

const start = async () => {
  await connectDB();
  app.listen(PORT, '0.0.0.0', () => {
    console.log(`🚀 Sentinel API running on http://localhost:${PORT}`);
    console.log(`   Health check: http://localhost:${PORT}/api/health`);
  });
};

start();
