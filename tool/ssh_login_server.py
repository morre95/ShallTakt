"""A server for logging in with a password or a one-time code.

OpenSSH can only check those with root, so tool/ssh_check.sh starts this one
beside it. It listens on 127.0.0.1 and never opens a real shell. The accounts
and their secrets are made up and come from the script.

- password: a password.
- questions: the same password, but only as the answer to a question.
- code: a known key, and then a one-time code.
"""
import asyncio
import os
import sys

import asyncssh

PORT = int(os.environ["SSH_LOGIN_PORT"])
PASSWORD = os.environ["SSH_LOGIN_PASSWORD"]
CODE = os.environ["SSH_LOGIN_CODE"]


class LoginServer(asyncssh.SSHServer):
    def __init__(self, known_key):
        self._known_key = known_key
        self._username = None
        self._has_shown_key = False

    def begin_auth(self, username):
        self._username = username
        return True

    def password_auth_supported(self):
        return self._username == "password"

    def validate_password(self, username, password):
        return password == PASSWORD

    def public_key_auth_supported(self):
        return self._username == "code"

    def validate_public_key(self, username, key):
        # The library has no way to ask for one more step, so the key is
        # remembered and refused. The client then goes on to the code.
        self._has_shown_key = key == self._known_key
        return False

    def kbdint_auth_supported(self):
        return self._username in ("code", "questions")

    def get_kbdint_challenge(self, username, lang, submethods):
        if username == "questions":
            return "", "", "", [("Password: ", False)]
        return "", "Second step", "", [("Verification code: ", True)]

    def validate_kbdint_response(self, username, responses):
        if username == "questions":
            return list(responses) == [PASSWORD]
        return self._has_shown_key and list(responses) == [CODE]


async def greet(process):
    process.stdout.write("check$ ")
    await process.stdin.read()


async def main(host_key, known_key):
    key = asyncssh.read_public_key(known_key)
    server = await asyncssh.listen(
        "127.0.0.1",
        PORT,
        server_factory=lambda: LoginServer(key),
        server_host_keys=[host_key],
        process_factory=greet,
    )
    await server.wait_closed()


asyncio.run(main(*sys.argv[1:]))
