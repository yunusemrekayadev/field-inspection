import { createHash, timingSafeEqual } from 'node:crypto';

export const MAX_EVIDENCE_BYTES = 1_200_000;
export const isId = (value) => typeof value === 'string' && /^[a-f0-9]{32}$/.test(value);
export const isKey = (value) => typeof value === 'string' && /^[a-f0-9]{64}$/.test(value);
const types = new Set(['maintenance', 'safety', 'quality']);
const severities = new Set(['low', 'medium', 'high']);
const hash = (value) => createHash('sha256').update(value).digest();
export const digest = (value) => hash(value).toString('base64');
export const accessHash = (key) => hash(`Bearer ${key}`);

export class Problem extends Error {
  constructor(status, code) {
    super(code);
    this.status = status;
    this.code = code;
  }
}

export function authorize(headers, expected) {
  const bearer = headers.authorization;
  if (typeof bearer !== 'string' || !timingSafeEqual(hash(bearer), expected)) {
    throw new Problem(401, 'unauthorized');
  }
}

function text(value, max, multiline = false) {
  if (typeof value !== 'string') throw new Problem(400, 'invalid');
  const normalized = value.trim().normalize('NFC').replace(/\r\n?/g, '\n');
  const controlText = multiline ? normalized.replaceAll('\n', '') : normalized;
  if (!normalized || normalized.length > max || /[\p{Cc}\p{Cf}]/u.test(controlText)) {
    throw new Problem(400, 'invalid');
  }
  return normalized;
}

export function reportInput(body, now) {
  const { id, category, severity, observedAt, photo } = body ?? {};
  const time = typeof observedAt === 'string' && /^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d(?:\.\d{1,6})?Z$/.test(observedAt)
    ? Date.parse(observedAt) : NaN;
  const checksum = photo?.sha256;
  if (!isId(id) || !types.has(category) || !severities.has(severity) ||
      !Number.isFinite(time) || time < Date.UTC(2020,0,1) || time > now + 300000 ||
      !Number.isSafeInteger(photo?.bytes) || photo.bytes < 4 || photo.bytes > MAX_EVIDENCE_BYTES ||
      typeof checksum !== 'string' || !/^[A-Za-z0-9+/]{43}=$/.test(checksum) ||
      Buffer.from(checksum,'base64').toString('base64') !== checksum) {
    throw new Problem(400, 'invalid');
  }
  return {
    id, site: text(body.site, 80), notes: text(body.notes, 1500, true), category, severity,
    observedAt: new Date(time).toISOString(), photo: { bytes: photo.bytes, sha256: checksum },
  };
}
