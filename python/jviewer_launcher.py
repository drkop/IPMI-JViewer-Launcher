#!/usr/bin/env python3

import argparse
import getpass
import os
import re
import sys
import tempfile
import urllib3
from urllib.parse import urlencode
import requests
import subprocess

urllib3.disable_warnings(urllib3.exceptions.InsecureRequestWarning)

def prompt_input(prompt):
    try:
        return input(prompt)
    except KeyboardInterrupt:
        print("\n[!] Interrupted by user")
        sys.exit(1)

def login_bmc(ip, username, password):
    url = f"https://{ip}/rpc/WEBSES/create.asp"
    data = urlencode({
        "WEBVAR_USERNAME": username,
        "WEBVAR_PASSWORD": password
    })
    headers = {
        "Content-Type": "application/x-www-form-urlencoded"
    }

    try:
        r = requests.post(url, headers=headers, data=data, verify=False, timeout=10)
    except requests.RequestException as e:
        print(f"[!] Connection error: {e}")
        sys.exit(1)

    match = re.search(r"'SESSION_COOKIE' : '([^']+)'", r.text)
    if not match:
        print("[!] Login failed: SESSION_COOKIE not found")
        sys.exit(1)

    session = match.group(1).strip()
    if session.startswith("Failure_"):
        print(f"[!] Login failed: {session}")
        sys.exit(1)

    return session

def download_jnlp(ip, session, username):
    url = f"https://{ip}/Java/jviewer.jnlp"
    headers = {
        "Cookie": f"SessionCookie={session}; Username={username}; test=1;"
    }

    try:
        r = requests.get(url, headers=headers, verify=False, timeout=10)
    except requests.RequestException as e:
        print(f"[!] Failed to download jviewer.jnlp: {e}")
        sys.exit(2)

    if not r.text.strip().startswith("<?xml"):
        print("[!] Invalid JNLP content")
        sys.exit(2)

    tmp_path = os.path.join(tempfile.gettempdir(), f"jviewer_{ip.replace('.', '_')}.jnlp")
    with open(tmp_path, "w", encoding="utf-8") as f:
        f.write(r.text)

    return tmp_path

def main():
    parser = argparse.ArgumentParser(description="IPMI JViewer Launcher")
    parser.add_argument("ip", help="BMC IP address")
    parser.add_argument("username", help="Username")
    parser.add_argument("--password", help="Password (or will prompt securely)", default=None)
    args = parser.parse_args()

    password = args.password or getpass.getpass("Password: ")

    print(f"[*] Connecting to {args.ip} as {args.username}...")
    session = login_bmc(args.ip, args.username, password)

    print(f"[+] Authenticated. SessionCookie: {session}")
    jnlp_path = download_jnlp(args.ip, session, args.username)

    print(f"[✓] JNLP downloaded: {jnlp_path}")
    print("[*] Launching javaws...")
    try:
        subprocess.run(["javaws", jnlp_path], check=True)
    except Exception as e:
        print(f"[!] Failed to launch JavaWS: {e}")
        sys.exit(3)

if __name__ == "__main__":
    main()
