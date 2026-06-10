const https = require('https');

const projectId = 'shater-app-9719c';
const collections = [
    'admins', 'announcements', 'applications', 'counters', 
    'interviewSchedules', 'kids', 'materials', 'quiz_results', 
    'schools', 'students', 'users'
];

async function inspect(collection) {
    const url = `https://firestore.googleapis.com/v1/projects/${projectId}/databases/(default)/documents/${collection}?pageSize=1`;
    
    return new Promise((resolve) => {
        https.get(url, (res) => {
            let data = '';
            res.on('data', (chunk) => data += chunk);
            res.on('end', () => {
                try {
                    const json = JSON.parse(data);
                    if (json.documents && json.documents.length > 0) {
                        const fields = json.documents[0].fields;
                        const fieldNames = Object.keys(fields).join(' - ');
                        console.log(`* **${collection}** (${fieldNames})`);
                    } else {
                        console.log(`* **${collection}** (Empty)`);
                    }
                } catch (e) {
                    // console.log(`Error parsing ${collection}: ${e.message}`);
                }
                resolve();
            });
        }).on('error', (err) => {
            resolve();
        });
    });
}

async function run() {
    for (const coll of collections) {
        await inspect(coll);
    }
}

run();
