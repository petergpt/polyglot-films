"""Serve the website on loopback, with byte ranges for the movie players."""
import argparse
from functools import partial
from http.server import SimpleHTTPRequestHandler,ThreadingHTTPServer
from pathlib import Path
import re,shutil

class Preview(SimpleHTTPRequestHandler):
    def send_head(self):
        self.window=None
        p=Path(self.translate_path(self.path))
        header=self.headers.get('Range','')
        match=re.fullmatch(r'bytes=(\d+)-(\d*)',header)
        if not match or not p.is_file() or p.suffix!='.mp4':
            return super().send_head()
        size=p.stat().st_size
        first=int(match[1])
        last=min(size-1,int(match[2] or size-1))
        if first>last:
            self.send_error(416)
            return None
        f=p.open('rb')
        f.seek(first)
        self.window=last-first+1
        self.send_response(206)
        self.send_header('Content-Type','video/mp4')
        self.send_header('Content-Range',f'bytes {first}-{last}/{size}')
        self.send_header('Content-Length',str(self.window))
        self.end_headers()
        return f
    def end_headers(self):
        self.send_header('Accept-Ranges','bytes')
        self.send_header('Cache-Control','no-cache')
        super().end_headers()
    def copyfile(self,source,dest):
        try:
            if self.window is None:
                return shutil.copyfileobj(source,dest)
            while self.window>0:
                data=source.read(min(self.window,128*1024))
                if not data: break
                dest.write(data)
                self.window-=len(data)
        except (ConnectionResetError,BrokenPipeError):
            pass
    def log_request(self,code='-',size='-'):
        if isinstance(code,int) and code>=400:
            super().log_request(code,size)

if __name__=='__main__':
    arg=argparse.ArgumentParser(description=__doc__)
    arg.add_argument('--port',type=int,default=8134)
    arg.add_argument('--directory',type=Path,default=Path(__file__).resolve().parents[1]/'dist')
    options=arg.parse_args()
    if not (options.directory/'index.html').is_file():
        arg.error('Build the website with tools/site.py first.')
    with ThreadingHTTPServer(('127.0.0.1',options.port),partial(Preview,directory=str(options.directory))) as srv:
        print('Local http://127.0.0.1:'+str(srv.server_port)+'/',flush=True)
        try:
            srv.serve_forever()
        except KeyboardInterrupt:
            pass
