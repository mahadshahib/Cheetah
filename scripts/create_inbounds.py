#!/usr/bin/env python3
"""
x-ui 20 Inbound Creator — 95.182.114.109
Run as root directly on the server: python3 create_inbounds.py
"""

import json, sqlite3, subprocess, uuid, os, random, string, sys, re

SERVER_IP = "95.182.114.109"
SUB_ID    = "cheetahtest2025"   # all 20 configs share this one subscription ID

SNIFFING = json.dumps({
    "enabled": True,
    "destOverride": ["http", "tls", "quic", "fakedns"],
    "metadataOnly": False,
    "routeOnly": False
})

# ── helpers ────────────────────────────────────────────────────────────────────

def run(cmd):
    r = subprocess.run(cmd, shell=True, capture_output=True, text=True)
    return r.stdout.strip(), r.stderr.strip()

def gen_uuid():
    return str(uuid.uuid4())

def gen_password(n=20):
    return ''.join(random.choices(string.ascii_letters + string.digits, k=n))

def gen_short_id(n=8):
    return ''.join(random.choices('0123456789abcdef', k=n))

def find_db():
    for p in ["/etc/x-ui/x-ui.db", "/usr/local/x-ui/x-ui.db", "/root/x-ui/x-ui.db"]:
        if os.path.exists(p):
            return p
    out, _ = run("find / -maxdepth 7 -name 'x-ui.db' 2>/dev/null")
    return out.split('\n')[0] if out else None

def find_xray():
    for p in ["/usr/local/x-ui/bin/xray", "/usr/local/bin/xray", "/usr/bin/xray"]:
        if os.path.exists(p):
            return p
    out, _ = run("which xray 2>/dev/null")
    return out if out else None

def gen_reality_keys(xray_bin):
    out, _ = run(f"{xray_bin} x25519")
    if not out:
        return None, None
    priv = pub = None
    for line in out.split('\n'):
        if 'Private' in line: priv = line.split(':')[-1].strip()
        if 'Public'  in line: pub  = line.split(':')[-1].strip()
    return priv, pub

def get_existing_ports(conn):
    return {row[0] for row in conn.execute("SELECT port FROM inbounds").fetchall()}

def free_ports(existing, start=10001, count=20):
    ports, p = [], start
    while len(ports) < count:
        if p not in existing:
            ports.append(p)
        p += 1
    return ports

def get_cert(conn):
    """Pull cert paths from x-ui settings table if present."""
    try:
        crt = conn.execute("SELECT value FROM settings WHERE key='webCertFile'").fetchone()
        key = conn.execute("SELECT value FROM settings WHERE key='webKeyFile'").fetchone()
        crt = crt[0] if crt else ""
        key = key[0] if key else ""
        if crt and key and os.path.exists(crt) and os.path.exists(key):
            return crt, key
    except Exception:
        pass
    for crt, key in [
        ("/root/cert/server.crt",   "/root/cert/server.key"),
        ("/etc/ssl/certs/x-ui.crt", "/etc/ssl/private/x-ui.key"),
    ]:
        if os.path.exists(crt) and os.path.exists(key):
            return crt, key
    return "", ""

# ── settings builders ──────────────────────────────────────────────────────────

def client_vless(uid, flow="xtls-rprx-vision", email="user"):
    return {
        "clients": [{
            "id": uid, "flow": flow, "email": email,
            "limitIpCount": 0, "totalGB": 0, "expiryTime": 0,
            "enable": True, "tgId": "", "subId": SUB_ID
        }],
        "decryption": "none", "fallbacks": []
    }

def client_vmess(uid, email="user"):
    return {
        "clients": [{
            "id": uid, "alterId": 0, "email": email,
            "limitIpCount": 0, "totalGB": 0, "expiryTime": 0,
            "enable": True, "tgId": "", "subId": SUB_ID
        }]
    }

def client_trojan(pwd, email="user"):
    return {
        "clients": [{
            "password": pwd, "flow": "", "email": email,
            "limitIpCount": 0, "totalGB": 0, "expiryTime": 0,
            "enable": True, "tgId": "", "subId": SUB_ID
        }],
        "fallbacks": []
    }

def client_ss(pwd, method="chacha20-ietf-poly1305"):
    return {"method": method, "password": pwd, "network": "tcp,udp"}

def tls_block(cert_file, key_file, alpn=None):
    alpn = alpn or ["h2", "http/1.1"]
    certs = []
    if cert_file and key_file:
        certs = [{"certificateFile": cert_file, "keyFile": key_file,
                  "ocspStapling": 3600, "oneTimeLoading": False, "usage": "encipherment"}]
    return {
        "serverName": SERVER_IP, "minVersion": "1.2", "maxVersion": "1.3",
        "cipherSuites": "", "rejectUnknownSni": False,
        "disableSystemRoot": False, "enableSessionResumption": False,
        "certificates": certs, "alpn": alpn
    }

def reality_block(priv, pub, dest_host, sni_list, short_id, fingerprint="chrome"):
    return {
        "show": False, "xver": 0,
        "dest": f"{dest_host}:443",
        "serverNames": sni_list,
        "privateKey": priv,
        "minClient": "", "maxClient": "", "maxTimediff": 0,
        "shortIds": [short_id],
        "settings": {
            "publicKey": pub,
            "fingerprint": fingerprint,
            "serverName": sni_list[0],
            "spiderX": "/"
        }
    }

# stream_settings assembler
def stream(network, security, cert_file, key_file,
           reality=None, ws_path=None, grpc_svc=None,
           http_path=None, tcp_http_obfs=False):
    s = {"network": network, "security": security, "externalProxy": []}
    if security == "tls":
        alpn = ["h2"] if network in ("grpc", "http") else ["h2", "http/1.1"]
        s["tlsSettings"] = tls_block(cert_file, key_file, alpn)
    elif security == "reality":
        s["realitySettings"] = reality
    if network == "tcp":
        if tcp_http_obfs:
            s["tcpSettings"] = {
                "acceptProxyProtocol": False,
                "header": {
                    "type": "http",
                    "request": {
                        "version": "1.1", "method": "GET", "path": ["/"],
                        "headers": {
                            "Host": [SERVER_IP],
                            "User-Agent": ["Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36"],
                            "Accept-Encoding": ["gzip, deflate"],
                            "Connection": ["keep-alive"]
                        }
                    },
                    "response": {
                        "version": "1.1", "status": "200", "reason": "OK",
                        "headers": {
                            "Content-Type": ["application/octet-stream"],
                            "Transfer-Encoding": ["chunked"],
                            "Connection": ["keep-alive"]
                        }
                    }
                }
            }
        else:
            s["tcpSettings"] = {"acceptProxyProtocol": False, "header": {"type": "none"}}
    elif network == "ws":
        s["wsSettings"] = {"acceptProxyProtocol": False, "path": ws_path or "/ws", "host": "", "headers": {}}
    elif network == "grpc":
        s["grpcSettings"] = {
            "serviceName": grpc_svc or "grpc",
            "multiMode": False, "idle_timeout": 60,
            "health_check_timeout": 20, "initial_windows_size": 35538
        }
    elif network == "http":
        s["httpSettings"] = {
            "host": [SERVER_IP], "path": http_path or "/h2",
            "method": "PUT", "headers": {}
        }
    return s

# ── main ───────────────────────────────────────────────────────────────────────

def main():
    print("=" * 62)
    print("  x-ui 20-Inbound Creator")
    print("=" * 62)

    db_path = find_db()
    if not db_path:
        sys.exit("ERROR: Cannot locate x-ui.db")
    print(f"[+] DB:   {db_path}")

    xray = find_xray()
    if not xray:
        sys.exit("ERROR: Cannot locate xray binary")
    print(f"[+] Xray: {xray}")

    conn = sqlite3.connect(db_path)

    existing = get_existing_ports(conn)
    print(f"[+] Existing ports: {sorted(existing)}")

    ports = free_ports(existing)
    print(f"[+] New ports:      {ports}\n")

    cert_file, key_file = get_cert(conn)
    if cert_file:
        print(f"[+] TLS cert found: {cert_file}")
    else:
        print("[!] No TLS cert found — TLS inbounds will use empty cert paths")
        print("    (clients must set allowInsecure=true or install cert)")

    # ── shared credentials ────────────────────────────────────────────────────
    vless_uuid  = gen_uuid()
    vmess_uuid  = gen_uuid()
    trojan_pass = gen_password(24)
    ss_pass_cc  = gen_password(20)
    ss_pass_aes = gen_password(20)
    ss_pass_ws  = gen_password(20)

    # ── Reality keypairs ──────────────────────────────────────────────────────
    print("[+] Generating Reality keypairs...")
    reality_configs = []
    for sni, fp in [
        ("www.microsoft.com", "chrome"),
        ("www.apple.com",     "safari"),
        ("cloudflare.com",    "firefox"),
        ("dl.google.com",     "edge"),
    ]:
        priv, pub = gen_reality_keys(xray)
        if priv:
            sid = gen_short_id(8)
            reality_configs.append((sni, fp, priv, pub, sid))
            print(f"    {sni:25s}  pub={pub[:24]}…  sid={sid}")
        else:
            print(f"    WARNING: keygen failed for {sni}")

    # ── build 20 inbound definitions ──────────────────────────────────────────
    defs = []

    # 1-4: VLESS + Reality (one per SNI)
    for idx, (sni, fp, priv, pub, sid) in enumerate(reality_configs):
        name = sni.replace("www.", "").split(".")[0].capitalize()
        defs.append({
            "remark": f"VLESS-Reality-{name}-Vision",
            "protocol": "vless",
            "settings": client_vless(vless_uuid, "xtls-rprx-vision"),
            "stream": stream(
                "tcp", "reality", cert_file, key_file,
                reality=reality_block(priv, pub, sni, [sni], sid, fp)
            )
        })

    # 5: VLESS + WebSocket + TLS
    defs.append({
        "remark": "VLESS-WS-TLS",
        "protocol": "vless",
        "settings": client_vless(vless_uuid, ""),
        "stream": stream("ws", "tls", cert_file, key_file, ws_path="/vless-ws")
    })

    # 6: VLESS + gRPC + TLS
    defs.append({
        "remark": "VLESS-gRPC-TLS",
        "protocol": "vless",
        "settings": client_vless(vless_uuid, ""),
        "stream": stream("grpc", "tls", cert_file, key_file, grpc_svc="vless-grpc")
    })

    # 7: VLESS + HTTP/2 + TLS
    defs.append({
        "remark": "VLESS-H2-TLS",
        "protocol": "vless",
        "settings": client_vless(vless_uuid, ""),
        "stream": stream("http", "tls", cert_file, key_file, http_path="/vless-h2")
    })

    # 8: VLESS + TCP + TLS
    defs.append({
        "remark": "VLESS-TCP-TLS",
        "protocol": "vless",
        "settings": client_vless(vless_uuid, ""),
        "stream": stream("tcp", "tls", cert_file, key_file)
    })

    # 9: VMess + WebSocket + TLS
    defs.append({
        "remark": "VMess-WS-TLS",
        "protocol": "vmess",
        "settings": client_vmess(vmess_uuid),
        "stream": stream("ws", "tls", cert_file, key_file, ws_path="/vmess-ws")
    })

    # 10: VMess + gRPC + TLS
    defs.append({
        "remark": "VMess-gRPC-TLS",
        "protocol": "vmess",
        "settings": client_vmess(vmess_uuid),
        "stream": stream("grpc", "tls", cert_file, key_file, grpc_svc="vmess-grpc")
    })

    # 11: VMess + HTTP/2 + TLS
    defs.append({
        "remark": "VMess-H2-TLS",
        "protocol": "vmess",
        "settings": client_vmess(vmess_uuid),
        "stream": stream("http", "tls", cert_file, key_file, http_path="/vmess-h2")
    })

    # 12: VMess + TCP + TLS
    defs.append({
        "remark": "VMess-TCP-TLS",
        "protocol": "vmess",
        "settings": client_vmess(vmess_uuid),
        "stream": stream("tcp", "tls", cert_file, key_file)
    })

    # 13: VMess + TCP + HTTP obfuscation (no TLS — looks like plain HTTP)
    defs.append({
        "remark": "VMess-TCP-HTTP-Obfs",
        "protocol": "vmess",
        "settings": client_vmess(vmess_uuid),
        "stream": stream("tcp", "none", "", "", tcp_http_obfs=True)
    })

    # 14: Trojan + WebSocket + TLS
    defs.append({
        "remark": "Trojan-WS-TLS",
        "protocol": "trojan",
        "settings": client_trojan(trojan_pass),
        "stream": stream("ws", "tls", cert_file, key_file, ws_path="/trojan-ws")
    })

    # 15: Trojan + gRPC + TLS
    defs.append({
        "remark": "Trojan-gRPC-TLS",
        "protocol": "trojan",
        "settings": client_trojan(trojan_pass),
        "stream": stream("grpc", "tls", cert_file, key_file, grpc_svc="trojan-grpc")
    })

    # 16: Trojan + TCP + TLS
    defs.append({
        "remark": "Trojan-TCP-TLS",
        "protocol": "trojan",
        "settings": client_trojan(trojan_pass),
        "stream": stream("tcp", "tls", cert_file, key_file)
    })

    # 17: Shadowsocks chacha20-ietf-poly1305 + TCP
    defs.append({
        "remark": "SS-TCP-ChaCha20",
        "protocol": "shadowsocks",
        "settings": client_ss(ss_pass_cc, "chacha20-ietf-poly1305"),
        "stream": stream("tcp", "none", "", "")
    })

    # 18: Shadowsocks aes-256-gcm + TCP
    defs.append({
        "remark": "SS-TCP-AES256GCM",
        "protocol": "shadowsocks",
        "settings": client_ss(ss_pass_aes, "aes-256-gcm"),
        "stream": stream("tcp", "none", "", "")
    })

    # 19: Shadowsocks chacha20 + WebSocket (no TLS — for CDN scenarios)
    defs.append({
        "remark": "SS-WS-NoTLS",
        "protocol": "shadowsocks",
        "settings": client_ss(ss_pass_ws, "chacha20-ietf-poly1305"),
        "stream": stream("ws", "none", "", "", ws_path="/ss-ws")
    })

    # 20: VLESS + Reality (duplicate of #1 SNI but different flow=none for compatibility)
    if reality_configs:
        sni, fp, priv, pub, sid = reality_configs[0]
        priv2, pub2 = gen_reality_keys(xray)
        sid2 = gen_short_id(8)
        if priv2:
            defs.append({
                "remark": "VLESS-Reality-Compat-NoFlow",
                "protocol": "vless",
                "settings": client_vless(vless_uuid, ""),   # no flow — wider client compat
                "stream": stream(
                    "tcp", "reality", cert_file, key_file,
                    reality=reality_block(priv2, pub2, sni, [sni], sid2, fp)
                )
            })
        else:
            defs.append({
                "remark": "VLESS-TCP-NoSec",
                "protocol": "vless",
                "settings": client_vless(vless_uuid, ""),
                "stream": stream("tcp", "none", "", "")
            })

    # guarantee exactly 20
    defs = defs[:20]
    assert len(defs) == 20, f"Expected 20 defs, got {len(defs)}"

    # ── insert into DB ────────────────────────────────────────────────────────
    max_row = conn.execute("SELECT COALESCE(MAX(id),0) FROM inbounds").fetchone()
    tag_base = max_row[0] + 1

    print("\n[+] Inserting inbounds:")
    for i, (d, port) in enumerate(zip(defs, ports)):
        tag = f"inbound-{tag_base + i}"
        conn.execute("""
            INSERT INTO inbounds
                (user_id, up, down, total, remark, enable, expiry_time,
                 listen, port, protocol, settings, stream_settings, tag, sniffing)
            VALUES (1, 0, 0, 0, ?, 1, 0, '', ?, ?, ?, ?, ?, ?)
        """, (
            d["remark"], port, d["protocol"],
            json.dumps(d["settings"]),
            json.dumps(d["stream"]),
            tag, SNIFFING
        ))
        print(f"  [{i+1:2d}] port {port}  {d['remark']}")

    conn.commit()
    conn.close()

    # ── restart x-ui ──────────────────────────────────────────────────────────
    print("\n[+] Restarting x-ui...")
    out, err = run("systemctl restart x-ui && sleep 2 && systemctl is-active x-ui")
    print(f"    {out or err}")

    # ── summary ───────────────────────────────────────────────────────────────
    print("\n" + "=" * 62)
    print("  CREDENTIALS — save these")
    print("=" * 62)
    print(f"  VLESS UUID   : {vless_uuid}")
    print(f"  VMess UUID   : {vmess_uuid}")
    print(f"  Trojan pass  : {trojan_pass}")
    print(f"  SS (cc20)    : {ss_pass_cc}")
    print(f"  SS (aes-256) : {ss_pass_aes}")
    print(f"  SS (ws)      : {ss_pass_ws}")
    print()
    for sni, fp, priv, pub, sid in reality_configs:
        print(f"  Reality  SNI : {sni}")
        print(f"           pub : {pub}")
        print(f"           sid : {sid}")
        print()
    print(f"  Subscription ID : {SUB_ID}")
    print(f"  Sub URL (guess) : https://{SERVER_IP}:55867/79L9g1dsA1OgwrncLd/sub/{SUB_ID}")
    print("  (Enable sub in panel → Settings → Subscription if not already on)")
    print("=" * 62)
    print("[+] Done.")

if __name__ == "__main__":
    main()
