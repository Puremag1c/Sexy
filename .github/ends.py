# For the proof alone: does the program leave at once and in peace, whatever TDLib is doing?
import collections, concurrent.futures, os, random, subprocess, sys, tempfile, time
prog = os.path.abspath(sys.argv[1])
def once(way):
    with tempfile.TemporaryDirectory(ignore_cleanup_errors=True) as folder:
        p = subprocess.Popen([prog, "0"], stdin=subprocess.PIPE, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, cwd=folder)
        p.stdin.write(b'{"@type":"setTdlibParameters","database_directory":"db","use_message_database":true,"use_file_database":true,"use_chat_info_database":true,"api_id":1,"api_hash":"x","system_language_code":"en","device_model":"x","application_version":"1"}\n'); p.stdin.flush()
        time.sleep(random.random() * 0.6)
        began = time.time()
        if way == "exit": p.stdin.write(b"exit\n"); p.stdin.flush()
        if way == "closed first":
            p.stdin.write(b'{"@type":"close"}\n'); p.stdin.flush()
            for line in p.stdout:
                if b"authorizationStateClosed" in line: break
            began = time.time(); p.stdin.write(b"exit\n"); p.stdin.flush()
        if way == "nobody reads": p.stdout.close()
        if way in ("end of input", "nobody reads"): p.stdin.close()
        rest = p.stdout.read() if way != "nobody reads" else b""
        status = p.wait(20)
        return way, status, time.time() - began, rest[-200:]
ways = ["exit"] * 300 + ["end of input"] * 100 + ["closed first"] * 100 + ["nobody reads"] * 30
with concurrent.futures.ThreadPoolExecutor(8) as pool: results = list(pool.map(once, ways))
for way in dict.fromkeys(ways):
    mine = [r for r in results if r[0] == way]
    print(way, "| status:", dict(collections.Counter(r[1] for r in mine)), "| slowest %.2f s" % max(r[2] for r in mine))
bad = [r for r in results if r[1] not in ((0,) if r[0] != "nobody reads" else (0, -13))]
for r in bad[:5]: print("BAD", r)
sys.exit(bool(bad))
