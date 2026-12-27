import http.server, time
class H(http.server.SimpleHTTPRequestHandler):
    def do_POST(self):
        s = self.rfile.read(int(self.headers['content-length'])).decode()
        open('../out/safari.txt', 'a').write(time.strftime('%H:%M:%S ') + s + '\n'); self.send_response(204); self.end_headers()
http.server.ThreadingHTTPServer(('127.0.0.1', 8000), H).serve_forever()
