const express = require('express');
const cors = require('cors');
const admin = require('firebase-admin');

const serviceAccount = require('./serviceAccountKey.json');

admin.initializeApp({
    credential: admin.credential.cert(serviceAccount)
});

const db = admin.firestore();
const app = express();

app.use(cors());
app.use(express.json());

// Request logging middleware
app.use((req, res, next) => {
    console.log(`[${new Date().toISOString()}] ${req.method} ${req.url}`);
    if (Object.keys(req.body).length > 0) {
        console.log('Body:', JSON.stringify(req.body));
    }
    next();
});

// GET /api/feeders
app.get('/api/feeders', async (req, res) => {
    try {
        const { deviceId } = req.query;
        let query = db.collection('feeders');

        if (deviceId) {
            query = query.where('deviceId', '==', deviceId);
        }

        const snapshot = await query.get();
        let feeders = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() }));

        // Seed data if empty AND no deviceId filter (global seed for first run)
        if (feeders.length === 0 && !deviceId) {
            const initialFeeders = [
                { name: 'North Pond Feeder', location: 'Pond A', state: 'idle', feedLevelPercentage: 100.0, lastAmountGrams: 500, deviceId: 'default' },
                { name: 'South Pond Feeder', location: 'Pond B', state: 'idle', feedLevelPercentage: 100.0, lastAmountGrams: 500, deviceId: 'default' }
            ];
            for (const f of initialFeeders) {
                const docRef = await db.collection('feeders').add(f);
                feeders.push({ id: docRef.id, ...f });
            }
        }

        res.json(feeders);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// POST /api/feeders
app.post('/api/feeders', async (req, res) => {
    try {
        const { name, location, deviceId } = req.body;
        const docRef = await db.collection('feeders').add({
            name,
            location,
            deviceId: deviceId || 'default',
            state: 'idle',
            feedLevelPercentage: 100.0,
            lastAmountGrams: 500
        });
        res.status(201).json({ id: docRef.id, name, location, deviceId: deviceId || 'default', state: 'idle', feedLevelPercentage: 100.0, lastAmountGrams: 500 });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// PUT /api/feeders/:id
app.put('/api/feeders/:id', async (req, res) => {
    try {
        const updateData = req.body;
        await db.collection('feeders').doc(req.params.id).update(updateData);
        res.json({ success: true, message: 'Feeder updated successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// DELETE /api/feeders/:id
app.delete('/api/feeders/:id', async (req, res) => {
    try {
        const { id } = req.params;
        // Delete the feeder
        await db.collection('feeders').doc(id).delete();

        // Also delete associated schedules to keep db clean
        const schedulesSnapshot = await db.collection('schedules').where('feederId', '==', id).get();
        const batch = db.batch();
        schedulesSnapshot.docs.forEach(doc => {
            batch.delete(doc.ref);
        });
        await batch.commit();

        res.json({ success: true, message: 'Feeder deleted successfully' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// POST /api/feeders/:id/dispense
app.post('/api/feeders/:id/dispense', async (req, res) => {
    try {
        const { id } = req.params;
        const { amountGrams } = req.body;

        await db.collection('feeders').doc(id).update({
            state: 'dispensing',
            lastAmountGrams: amountGrams || 500
        });

        // Simulate dispensing duration and reset
        const durationSeconds = Math.ceil((amountGrams || 500) / 100.0);
        setTimeout(async () => {
            await db.collection('feeders').doc(id).update({ state: 'idle' });
        }, durationSeconds * 1000);

        res.json({ success: true, message: 'Dispensing started' });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// GET /api/feeders/:id/schedules
app.get('/api/feeders/:id/schedules', async (req, res) => {
    try {
        const snapshot = await db.collection('schedules').where('feederId', '==', req.params.id).get();
        const schedules = snapshot.docs.map(doc => ({ id: doc.id, ...doc.data() })).sort((a, b) => {
            if (a.hour !== b.hour) return a.hour - b.hour;
            return a.minute - b.minute;
        });
        res.json(schedules);
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// POST /api/feeders/:id/schedules
app.post('/api/feeders/:id/schedules', async (req, res) => {
    try {
        const { name, hour, minute, amountGrams, deviceId } = req.body;
        const { id: feederId } = req.params;
        const docRef = await db.collection('schedules').add({
            feederId,
            deviceId: deviceId || 'default',
            name,
            hour,
            minute,
            amountGrams,
            isEnabled: true
        });
        res.status(201).json({ id: docRef.id, feederId, deviceId: deviceId || 'default', name, hour, minute, amountGrams, isEnabled: true });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// DELETE /api/schedules/:id
app.delete('/api/schedules/:id', async (req, res) => {
    try {
        await db.collection('schedules').doc(req.params.id).delete();
        res.json({ success: true });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

// PUT /api/schedules/:id
app.put('/api/schedules/:id', async (req, res) => {
    try {
        const updateData = req.body;
        await db.collection('schedules').doc(req.params.id).update(updateData);
        res.json({ success: true });
    } catch (error) {
        res.status(500).json({ error: error.message });
    }
});

const PORT = process.env.PORT || 3000;
app.listen(PORT, '0.0.0.0', () => {
    console.log(`Server running on port ${PORT}`);
});
