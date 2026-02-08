const btn = document.getElementById('add');
const container = document.getElementById('container');
const clear = document.getElementById('clear');

function showCount(value) {
    const v = (typeof value === 'number') ? value : 0;
    container.innerText = v;
}

async function fetchCount() {
    try {
        const res = await fetch('/api/count');
        const data = await res.json();
        showCount(data && typeof data.value !== 'undefined' ? Number(data.value) : 0);
    } catch (err) {
        console.error('fetchCount error', err);
        showCount(0);
    }
}

btn.addEventListener('click', async () => {
    try {
        const res = await fetch('/api/increment', { method: 'POST' });
        const data = await res.json();
        showCount(data && typeof data.value !== 'undefined' ? Number(data.value) : 0);
    } catch (err) {
        console.error('increment error', err);
    }
});

clear.addEventListener('click', async () => {
    try {
        const res = await fetch('/api/reset', { method: 'POST' });
        const data = await res.json();
        showCount(data && typeof data.value !== 'undefined' ? Number(data.value) : 0);
    } catch (err) {
        console.error('reset error', err);
    }
});

fetchCount();