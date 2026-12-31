import {createServer} from 'node:http';
import {readFile} from 'node:fs/promises';
import {extname, resolve, sep} from 'node:path';

const mime = {
  '.html': 'text/html', '.js': 'text/javascript', '.mjs': 'text/javascript',
  '.json': 'application/json', '.wasm': 'application/wasm', '.png': 'image/png',
  '.ico': 'image/x-icon', '.xml': 'application/xml', '.svg': 'image/svg+xml',
  '.css': 'text/css', '.md': 'text/markdown', '.txt': 'text/plain',
  '.otf': 'font/otf', '.ttf': 'font/ttf', '.ogg': 'audio/ogg', '.csv': 'text/csv',
};

export async function serve(root, basePath = '/', port = 0) {
  const directory = resolve(root);
  const server = createServer(async (req, res) => {
    try {
      const {pathname} = new URL(req.url, 'http://localhost');
      if (port === 0 && pathname === '/fixture') {
        return res.writeHead(200, {'Content-Type': 'text/html'}).end('<title>QA</title>');
      }
      if (!pathname.startsWith(basePath)) return res.writeHead(404).end();
      const rel = decodeURIComponent(pathname.slice(basePath.length));
      if (rel === 'index.html') return res.writeHead(308, {Location: basePath}).end();
      const path = resolve(directory, rel || 'index.html');
      if (!path.startsWith(directory + sep)) return res.writeHead(404).end();
      const bytes = await readFile(path);
      res.writeHead(200, {'Content-Type': mime[extname(path)] ?? 'application/octet-stream'}).end(bytes);
    } catch {
      res.writeHead(404).end();
    }
  });
  await new Promise((ok, fail) => {
    server.once('error', fail);
    server.listen(port, '127.0.0.1', ok);
  });
  const origin = 'http://127.0.0.1:' + server.address().port;
  return {server, origin};
}
