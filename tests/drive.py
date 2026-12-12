# Boots build/Zevix.iso in QEMU, types each argument as a line at the shell, and prints the serial output.
# usage: python3 tests/drive.py "ls /bin" "echo hi"
import socket,subprocess,time,sys,os
sock='build/serial.sock'
try: os.unlink(sock)
except: pass
q=subprocess.Popen(['qemu-system-x86_64','-m','256M','-serial','unix:%s,server,nowait'%sock,'-display','none','-no-reboot','-cdrom','build/Zevix.iso'],stdout=subprocess.DEVNULL,stderr=subprocess.DEVNULL)
for _ in range(50):
    if os.path.exists(sock): break
    time.sleep(0.2)
time.sleep(0.3)
s=socket.socket(socket.AF_UNIX); s.connect(sock); s.settimeout(0.5)
out=b''
def rd(t):
    global out
    end=time.time()+t
    while time.time()<end:
        try:
            d=s.recv(4096)
            if d: out+=d
        except socket.timeout: pass
rd(3)
for c in sys.argv[1:]:
    s.send((c+'\r').encode()); rd(1.5)
q.kill()
print(out.decode(errors='replace').replace('\r',''))
