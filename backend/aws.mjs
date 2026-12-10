import {
  DynamoDBClient, GetItemCommand, PutItemCommand, UpdateItemCommand, CreateTableCommand, DescribeTableCommand,
} from '@aws-sdk/client-dynamodb';
import {
  S3Client, CreateBucketCommand, HeadBucketCommand, HeadObjectCommand, GetObjectCommand, PutObjectCommand,
} from '@aws-sdk/client-s3';
import { getSignedUrl } from '@aws-sdk/s3-request-presigner';
import { digest, Problem } from './protocol.mjs';

const str = (value) => ({ S: value });
const draft = 'prepared';
const submitted = 'submitted';
const absent = (error) => error?.$metadata?.httpStatusCode === 404;
const conditional = (error) => error?.name === 'ConditionalCheckFailedException';

function localEndpoint(value, allowed) {
  if (!value) return undefined;
  const url = new URL(value);
  if (url.protocol !== 'http:' || !allowed.includes(url.hostname) ||
      url.username || url.password || url.pathname !== '/' || url.search || url.hash) {
    throw new Error('Local fixture endpoints must use a loopback override.');
  }
  return url.href;
}

export function infrastructure(env = process.env) {
  const region = env.AWS_REGION ?? 'us-east-1';
  const table = env.INSPECTION_TABLE;
  const bucket = env.INSPECTION_BUCKET;
  const team = env.INSPECTION_TEAM ?? 'crew';
  if (!/^[a-zA-Z0-9_-]{3,100}$/.test(table ?? '') ||
      !/^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$/.test(bucket ?? '') ||
      !/^[a-z0-9-]{1,32}$/.test(team)) throw new Error('Set a valid inspection table, bucket and team.');

  const localDdb = localEndpoint(env.INSPECTION_DDB_URL, ['127.0.0.1','localhost']);
  const localS3 = localEndpoint(env.INSPECTION_S3_URL, ['127.0.0.1','localhost']);
  const signEndpoint = localEndpoint(env.INSPECTION_S3_SIGN_ENDPOINT, ['127.0.0.1','localhost','10.0.2.2']);
  if (Boolean(localDdb) !== Boolean(localS3) || signEndpoint && !localS3) {
    throw new Error('Configure both local storage endpoints together.');
  }
  const s3Settings = { region, requestChecksumCalculation: 'WHEN_REQUIRED', maxAttempts: 2 };
  const db = new DynamoDBClient({ region, endpoint: localDdb, maxAttempts: 2 });
  const objects = new S3Client({ ...s3Settings, endpoint: localS3, forcePathStyle: Boolean(localS3) });
  const signer = signEndpoint && signEndpoint !== localS3
    ? new S3Client({ ...s3Settings, endpoint: signEndpoint, forcePathStyle: true }) : objects;
  const pk = (id) => ({ pk: str(`${team}#${id}`) });
  const photoKey = (id) => `evidence/${team}/${id}.jpg`;

  async function get(id) {
    const { Item } = await db.send(new GetItemCommand({ TableName: table, Key: pk(id), ConsistentRead: true }));
    if (!Item) return null;
    return {
      body: JSON.parse(Item.body.S), fingerprint: Item.fingerprint.S,
      state: Item.state.S, submittedAt: Item.submittedAt?.S,
    };
  }

  function receipt(row) {
    return { id: row.body.id, submittedAt: row.submittedAt };
  }

  async function verified(body) {
    const access = { Bucket: bucket, Key: photoKey(body.id) };
    let head;
    try {
      head = await objects.send(new HeadObjectCommand(access));
    } catch (error) {
      if (absent(error)) return false;
      throw error;
    }
    if (head.ContentLength !== body.photo.bytes || head.ContentType !== 'image/jpeg') {
      throw new Problem(409, 'photoMismatch');
    }
    const result = await objects.send(new GetObjectCommand(access));
    let size = 0;
    const chunks = [];
    for await (const chunk of result.Body) {
      size += chunk.length;
      if (size > body.photo.bytes) throw new Problem(409, 'photoMismatch');
      chunks.push(chunk);
    }
    const bytes = Buffer.concat(chunks);
    if (bytes.length !== body.photo.bytes || bytes[0] !== 0xff || bytes[1] !== 0xd8 ||
        bytes.at(-2) !== 0xff || bytes.at(-1) !== 0xd9 || digest(bytes) !== body.photo.sha256) {
      throw new Problem(409, 'photoMismatch');
    }
    return true;
  }

  async function prepare(body, expiresIn = 120) {
    const fingerprint = digest(JSON.stringify(body));
    try {
      await db.send(new PutItemCommand({
        TableName: table, ConditionExpression: 'attribute_not_exists(pk)',
        Item: { ...pk(body.id), body: str(JSON.stringify(body)), fingerprint: str(fingerprint), state: str(draft) },
      }));
    } catch (error) {
      if (!conditional(error)) throw error;
      const existing = await get(body.id);
      if (!existing || existing.fingerprint !== fingerprint) throw new Problem(409, 'conflict');
      if (existing.state === submitted) return { stage: 'submitted', receipt: receipt(existing) };
    }
    if (await verified(body)) return { stage: 'ready' };
    const headers = {
      'content-type': 'image/jpeg', 'content-length': String(body.photo.bytes),
      'x-amz-checksum-sha256': body.photo.sha256, 'if-none-match': '*',
    };
    const upload = new PutObjectCommand({
      Bucket: bucket, Key: photoKey(body.id), ContentType: headers['content-type'],
      ContentLength: body.photo.bytes, ChecksumSHA256: body.photo.sha256, IfNoneMatch: '*',
    });
    const url = await getSignedUrl(signer,upload,{
      expiresIn, signableHeaders: new Set(Object.keys(headers)), unhoistableHeaders: new Set(['x-amz-checksum-sha256']),
    });
    return { stage: 'upload', url, headers };
  }

  async function complete(id) {
    const row = await get(id);
    if (!row) throw new Problem(404, 'missing');
    if (row.state === submitted) return receipt(row);
    if (!await verified(row.body)) throw new Problem(409, 'photoMissing');
    const submittedAt = new Date().toISOString();
    try {
      await db.send(new UpdateItemCommand({
        TableName: table, Key: pk(id), UpdateExpression: 'SET #state = :submitted, submittedAt = :time',
        ConditionExpression: '#state = :draft AND fingerprint = :fingerprint',
        ExpressionAttributeNames: { '#state': 'state' },
        ExpressionAttributeValues: {
          ':draft': str(draft), ':submitted': str(submitted), ':time': str(submittedAt), ':fingerprint': str(row.fingerprint),
        },
      }));
    } catch (error) {
      if (!conditional(error)) throw error;
      const existing = await get(id);
      if (!existing || existing.state !== submitted) throw new Problem(409, 'conflict');
      return receipt(existing);
    }
    return receipt({ body: row.body, submittedAt });
  }

  async function configure() {
    if (!localDdb || !localS3) throw new Error('Fixture provisioning requires local endpoints.');
    await db.send(new DescribeTableCommand({ TableName: table })).catch(async (error) => {
      if (error.name !== 'ResourceNotFoundException') throw error;
      await db.send(new CreateTableCommand({
        TableName: table, BillingMode: 'PAY_PER_REQUEST',
        KeySchema: [{ AttributeName: 'pk', KeyType: 'HASH' }],
        AttributeDefinitions: [{ AttributeName: 'pk', AttributeType: 'S' }],
      }));
    });
    await objects.send(new HeadBucketCommand({ Bucket: bucket })).catch(async (error) => {
      if (!absent(error)) throw error;
      await objects.send(new CreateBucketCommand({ Bucket: bucket }));
    });
  }

  return { prepare, complete, configure, bucket, table, photoKey, db, objects,
    close() { db.destroy(); objects.destroy(); if (signer !== objects) signer.destroy(); } };
}
