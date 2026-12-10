import { randomBytes } from 'node:crypto';
import { writeFile } from 'node:fs/promises';
import { setTimeout } from 'node:timers/promises';
import { infrastructure } from './aws.mjs';

if (process.argv.includes('--prepare')) {
  const environment = [
    'AWS_REGION=us-east-1', `AWS_ACCESS_KEY_ID=field${randomBytes(12).toString('hex')}`,
    `AWS_SECRET_ACCESS_KEY=${randomBytes(28).toString('hex')}`,
    `INSPECTION_ACCESS_KEY=${randomBytes(32).toString('hex')}`,
    'INSPECTION_TEAM=fixture', 'INSPECTION_TABLE=field_inspection', 'INSPECTION_BUCKET=field-inspection-private',
    'INSPECTION_DDB_URL=http://127.0.0.1:18097', 'INSPECTION_S3_URL=http://127.0.0.1:19097',
    'INSPECTION_PORT=8797', 'INSPECTION_BIND=127.0.0.1',
  ].join('\n');
  try {
    await writeFile(new URL('.env',import.meta.url),environment + '\n',{ flag: 'wx',mode: 0o600 });
    console.log('Created the ignored local fixture environment.');
  } catch (error) {
    if (error.code !== 'EEXIST') throw error;
    console.log('Kept the existing local fixture environment.');
  }
} else {
  const storage = infrastructure();
  try {
    for (let attempt = 1; attempt <= 25; attempt++) {
      try {
        await storage.configure();
        console.log('Local DynamoDB table and private evidence bucket are ready.');
        break;
      } catch (error) {
        if (attempt === 25) throw error;
        await setTimeout(1000);
      }
    }
  } finally {
    storage.close();
  }
}
