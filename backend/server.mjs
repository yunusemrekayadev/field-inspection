import { createServer } from 'node:http';
import { pathToFileURL } from 'node:url';
import { infrastructure } from './aws.mjs';
import { accessHash, authorize, isId, isKey, Problem, reportInput } from './protocol.mjs';

async function parse(request) {
  if (request.headers['content-type']?.split(';')[0].trim().toLowerCase() !== 'application/json') {
    throw new Problem(415, 'invalid');
  }
  let size = 0;
  const chunks = [];
  for await (const chunk of request) {
    size += chunk.length;
    if (size > 12000) throw new Problem(413, 'invalid');
    chunks.push(chunk);
  }
  try {
    return JSON.parse(new TextDecoder('utf-8',{ fatal: true }).decode(Buffer.concat(chunks)));
  } catch {
    throw new Problem(400, 'invalid');
  }
}

export function createApi(storage, key) {
  if (!isKey(key)) throw new Error('Set INSPECTION_ACCESS_KEY to 64 lowercase hexadecimal digits.');
  const auth = accessHash(key);
  return createServer({ headersTimeout: 6500, requestTimeout: 16000 }, async (req,res) => {
    function send(status, body) {
      if (res.destroyed) return;
      res.writeHead(status, { 'Content-Type': 'application/json; charset=utf-8',
        'Cache-Control': 'no-store', 'X-Content-Type-Options': 'nosniff' });
      res.end(JSON.stringify(body));
    }
    try {
      if (req.method === 'GET' && req.url === '/health') return send(200,{ ok: true });
      if (req.method === 'GET' && req.url === '/v1/session') {
        authorize(req.headers,auth);
        return send(200,{ ok: true });
      }
      if (req.method === 'POST' && ['/v1/prepare','/v1/complete'].includes(req.url)) {
        authorize(req.headers,auth);
        const body = await parse(req);
        if (req.url === '/v1/prepare') return send(200,await storage.prepare(reportInput(body,Date.now())));
        if (!isId(body?.id)) throw new Problem(400,'invalid');
        return send(200,{ receipt: await storage.complete(body.id) });
      }
      send(404,{ code: 'missing' });
    } catch (error) {
      if (error instanceof Problem) {
        send(error.status,{ code: error.code });
      } else {
        console.error('Inspection request failed', { type: error?.constructor.name, status: error?.$metadata?.httpStatusCode });
        send(503,{ code: 'unavailable' });
      }
    }
  });
}

if (process.argv[1] && import.meta.url === pathToFileURL(process.argv[1]).href) {
  const storage = infrastructure();
  const app = createApi(storage,process.env.INSPECTION_ACCESS_KEY);
  app.listen(Number(process.env.INSPECTION_PORT ?? 8797),process.env.INSPECTION_BIND ?? '127.0.0.1',
    () => console.log('Field Inspection API is listening.'));
  for (const signal of ['SIGINT','SIGTERM']) process.once(signal,() => app.close(() => storage.close()));
}
