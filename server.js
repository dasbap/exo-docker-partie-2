const express = require('express');
const cors = require('cors');
const mysql = require('mysql2/promise');
const path = require('path');

const PORT = process.env.PORT || 3000;

const app = express();
app.use(cors());
app.use(express.json());
// Serve static frontend files from the `src` directory
app.use(express.static(path.join(__dirname, 'src')));

// Ensure root serves the main HTML
app.get('/', (req, res) => {
    res.sendFile(path.join(__dirname, 'src', 'main.html'));
});

const dbConfig = {
    host: process.env.DB_HOST || 'localhost',
    user: process.env.DB_USER || 'root',
    password: process.env.DB_PASSWORD || 'example',
    database: process.env.DB_NAME || 'counterdb',
};

let pool;

async function initDb() {
    pool = mysql.createPool({
        host: dbConfig.host,
        user: dbConfig.user,
        password: dbConfig.password,
        database: dbConfig.database,
        waitForConnections: true,
        connectionLimit: 10,
        queueLimit: 0,
    });
}

app.get('/api/count', async (req, res) => {
    try {
        const [rows] = await pool.query('SELECT value FROM counter WHERE id = 1');
        const value = rows.length ? rows[0].value : 0;
    res.json({ value });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'db error' });
    }
});

app.post('/api/increment', async (req, res) => {
    try {
        await pool.query('UPDATE counter SET value = value + 1 WHERE id = 1');
        const [rows] = await pool.query('SELECT value FROM counter WHERE id = 1');
        res.json({ value: rows[0].value });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'db error' });
    }
});

app.post('/api/reset', async (req, res) => {
    try {
        await pool.query('UPDATE counter SET value = 0 WHERE id = 1');
        res.json({ value: 0 });
    } catch (err) {
        console.error(err);
        res.status(500).json({ error: 'db error' });
    }
});

app.post('/', async (req, res) => {
    res.sendFile(__dirname + '/main.html');
});

initDb().then(() => {
    app.listen(PORT, () => console.log(`Server listening on ${PORT}`));
}).catch(err => {
    console.error('Failed to initialize DB pool', err);
    process.exit(1);
});

