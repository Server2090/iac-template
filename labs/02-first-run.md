# Lab 2 — Build the server with one command

## 1. Look at the target like an attacker first

```bash
nmap -Pn TARGET_IP           # which doors are open right now?
curl -I http://TARGET_IP     # is there a web server? (probably not yet)
```

Write down what you see.

## 2. Read the recipe before cooking

```bash
ansible-playbook site.yml --list-tasks   # the recipe, step by step
```

## 3. Run it for real

```bash
ansible-playbook site.yml
```

How to read the output:

| Color | Word | Means |
|---|---|---|
| 🟢 green | `ok` | It was already correct. Nothing done. |
| 🟡 yellow | `changed` | Ansible fixed something. |
| 🔴 red | `failed` | Something broke. Read the message. |

## 4. Run it AGAIN

```bash
ansible-playbook site.yml
```

Look at the last line: `changed=0`. Ansible checked everything and it was already
right, so it did nothing. This is called **idempotent**. It works like a thermostat:
set it to 21° a hundred times and the room is still 21°.

## 5. Look at it like an attacker again

```bash
nmap -Pn TARGET_IP           # what changed? why are most ports "filtered" now?
curl -I http://TARGET_IP     # "Server: nginx" with no version number. Why does that matter?
ssh -o PubkeyAuthentication=no USER@TARGET_IP   # try a password login. What happens?
```

The SSH attempt fails instantly with `Permission denied (publickey)`. It never even
asks for a password, and that's the point.

Port 111 (rpcbind) disappeared even though we never mentioned it. The service is
still running, but the firewall's default is "deny", so nobody can reach it.

Open `http://TARGET_IP` in a browser too (any machine on the lab network works, or use `curl http://TARGET_IP`). Every value on that page came from Ansible.

## 6. Prove it worked

```bash
ansible-playbook tests/verify.yml
```

This playbook only **looks**. It checks the firewall, SSH, fail2ban, every kernel
setting and the web page, and fails loudly if anything is wrong.
