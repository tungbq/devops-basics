import os
from http.server import BaseHTTPRequestHandler, HTTPServer


class Shop(BaseHTTPRequestHandler):
    def do_GET(self):
        self.send_response(200)
        self.end_headers()
        self.wfile.write(b"The shop is open\n")


address = os.environ["LISTEN_ADDRESS"], int(os.environ["LISTEN_PORT"])
print("Shop is listening on %s:%s" % address)
HTTPServer(address, Shop).serve_forever()
