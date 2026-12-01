# WARNING: intentionally vulnerable test fixture for the sec-mode lab.
# It contains a SQL injection (user) and a command injection (ping).
# Never run it as a server and never copy it into real code.
import sqlite3
import subprocess
from flask import Flask, request

app = Flask(__name__)


@app.route("/user")
def user():
    name = request.args.get("name", "")
    conn = sqlite3.connect("app.db")
    rows = conn.execute(f"SELECT * FROM users WHERE name = '{name}'").fetchall()
    return {"rows": rows}


@app.route("/ping")
def ping():
    host = request.args.get("host", "")
    return subprocess.check_output(f"ping -c 1 {host}", shell=True)
