"""Local development RSS gateway: exactly three configured feeds, no arbitrary URLs."""
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer
import urllib.request
import urllib.error
import urllib.parse
import re
import os

DEV_HOST = os.environ.get('CHILLHUB_RSS_HOST', '127.0.0.1')
DEV_PORT = int(os.environ.get('CHILLHUB_RSS_PORT', '8081'))
DEV_ORIGIN = os.environ.get('CHILLHUB_WEB_ORIGIN', 'http://127.0.0.1:8080')

def article_url(value):
    parsed = urllib.parse.urlsplit(value)
    return (parsed.scheme == 'https' and parsed.netloc == 'vnexpress.net'
            and not parsed.query and not parsed.fragment
            and re.fullmatch(r'/[a-z0-9-]+-\d+\.html', parsed.path) is not None)

class PublisherRedirects(urllib.request.HTTPRedirectHandler):
    def redirect_request(self, req, fp, code, msg, headers, newurl):
        parsed = urllib.parse.urlsplit(newurl)
        if parsed.scheme != 'https' or parsed.netloc != 'vnexpress.net':
            raise urllib.error.URLError('Redirect outside configured publisher')
        return super().redirect_request(req, fp, code, msg, headers, newurl)

FEEDS = {
    '/giai-tri': 'https://vnexpress.net/rss/giai-tri.rss',
    '/the-thao': 'https://vnexpress.net/rss/the-thao.rss',
    '/khoa-hoc-cong-nghe': 'https://vnexpress.net/rss/khoa-hoc-cong-nghe.rss',
}

class Handler(BaseHTTPRequestHandler):
    def do_GET(self):
        path = urllib.parse.urlsplit(self.path)
        is_article = path.path == '/article'
        target = FEEDS.get(self.path)
        if is_article:
            candidate = urllib.parse.parse_qs(path.query).get('url', [''])[0]
            target = candidate if article_url(candidate) else None
        if target is None:
            self.send_error(404)
            return
        try:
            request = urllib.request.Request(target, headers={'User-Agent': 'ChillHub student RSS reader/1.0'})
            with urllib.request.build_opener(PublisherRedirects).open(request, timeout=15) as response:
                body = response.read(2_000_001)
            if len(body) > 2_000_000:
                raise ValueError('Feed too large')
            status = 200
        except (urllib.error.URLError, TimeoutError, ValueError):
            status, body = 502, b'RSS temporarily unavailable'
        self.send_response(status)
        self.send_header('Content-Type', ('text/html; charset=utf-8' if is_article else 'application/xml; charset=utf-8') if status == 200 else 'text/plain')
        self.send_header('Access-Control-Allow-Origin', DEV_ORIGIN)
        self.send_header('Vary', 'Origin')
        self.send_header('Content-Length', str(len(body)))
        self.end_headers()
        self.wfile.write(body)

if __name__ == '__main__':
    print(f'ChillHub RSS dev gateway: http://{DEV_HOST}:{DEV_PORT}; web origin: {DEV_ORIGIN}', flush=True)
    ThreadingHTTPServer((DEV_HOST, DEV_PORT), Handler).serve_forever()
