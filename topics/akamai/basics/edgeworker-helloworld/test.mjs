// Runs the handlers locally with stand-in objects: node test.mjs
import assert from 'node:assert';
import { readFile } from 'node:fs/promises';

const source = await readFile(new URL('./main.js', import.meta.url), 'utf8');
const worker = await import('data:text/javascript,' + encodeURIComponent(source));

const answers = [];
const request = (path) => ({ path, respondWith: (...args) => answers.push(args) });

worker.onClientRequest(request('/edge-health'));
worker.onClientRequest(request('/products'));
assert.equal(answers.length, 1, 'only /edge-health is answered at the edge');
assert.equal(answers[0][0], 200);

const headers = {};
worker.onClientResponse(request('/products'), { setHeader: (k, v) => (headers[k] = v) });
assert.equal(headers['X-Content-Type-Options'], 'nosniff');

console.log('all checks passed');
