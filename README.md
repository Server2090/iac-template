# CS3 IaC Lab: Infrastructure as Code with Ansible

Turn a plain Debian or Kali server into a **hardened web server**, using one
command and code you can read, version and test.

- **hardening** role: SSH keys only, a firewall, fail2ban, kernel settings, and a login banner.
- **webserver** role: nginx with security headers and a page built from server facts.
- **tests/verify.yml**: proves the server really ended up that way.

## The lab: two computers

```
 ┌───────────────────┐        SSH (key)        ┌───────────────────┐
 │  control          │ ──────────────────────▶ │  target           │
 │  you + Ansible    │   "make it look like    │  the server being │
 │  + this repo      │    site.yml says"       │  set up           │
 └───────────────────┘                         └───────────────────┘
```

Start with **[labs/00-install.md](labs/00-install.md)** (Ansible + VSCodium), then [Lab 1](labs/01-setup.md),
[Lab 2](labs/02-first-run.md), [Lab 3](labs/03-make-a-change.md), and the
[challenges](labs/challenges.md).

No lab VMs? Build both from code with [Vagrant](https://developer.hashicorp.com/vagrant) and VirtualBox:

```bash
vagrant up    # "debian" laptop (desktop) = 192.168.56.10, fresh target = 192.168.56.11
              # both log in as  debian / debian
```

## Everyday commands (run on the control node)

```bash
ansible all -m ping                              # can Ansible reach the target?
ansible-playbook site.yml                        # build and fix everything
ansible-playbook site.yml --check --diff         # dry run (works after the first real run)
ansible-playbook site.yml --tags webserver       # run just one role
ansible-playbook site.yml --tags hardening_ssh   # or just one part of it
ansible-playbook site.yml --list-tasks           # list every task, run nothing
ansible-playbook tests/verify.yml                # check the result
./scripts/test.sh                                # lint + apply + idempotence + verify
```

Every run first asks `BECOME password:`. That's the target's sudo password (set in `ansible.cfg`).

## What's where

```
ansible.cfg              Ansible settings for this folder (which inventory, roles path)
inventory/hosts.yml      WHICH machines: the target's IP and user   ← edit this
site.yml                 WHAT to do: apply the hardening, then the webserver role
roles/
  hardening/
    defaults/main.yml    every setting (ports, fail2ban limits, sysctl list)  ← tweak these
    tasks/main.yml       table of contents → packages, sysctl, ssh, fail2ban, firewall, motd
    templates/           sshd_config.j2, ssh_jail.conf.j2 (files with {{ blanks }})
    handlers/main.yml    restart SSH or fail2ban, only when their config changed
  webserver/
    defaults/main.yml    port, folder, page title
    tasks/main.yml       → packages, firewall, configure, service
    templates/           nginx_site.conf.j2, index.html.j2
tests/verify.yml         read-only checks of the finished server
scripts/test.sh          the full test, in order
.github/workflows/       the same test on every push (GitHub Actions)
Vagrantfile              builds the two lab VMs
labs/                    step-by-step labs and challenges
```

## Rules of the road

This project follows the **Unix philosophy**: small pieces that each do one job
well, joined together through plain text.

| Piece | Its one job |
|---|---|
| a role | one service or concern (hardening, webserver, ...) |
| a task file | one step of that role (ssh.yml, firewall.yml, ...) |
| a task | one change, using one module |
| `defaults/main.yml` | the settings, as plain text, and nothing else |
| `tests/verify.yml` | only *looks*, never changes anything |
| `scripts/test.sh` | does no work itself; just chains small tools together |

1. **Settings go in `defaults/main.yml`.** Tasks never hard-code values. You
   can override any setting at run time: `-e nginx_port=8000`.
2. **Never fix the server by hand.** Change the code, then run the playbook.
3. **A second run must say `changed=0`.** If it doesn't, the code isn't
   idempotent yet.
4. **Commit every working change.** Git is the history of your server.

## Requirements

- Control node: Ansible 2.15 or newer (`sudo apt install ansible`). The
  Debian/Kali package already includes the two collections in
  `requirements.yml`. Anywhere else, run
  `ansible-galaxy collection install -r requirements.yml`.
- Target: Debian 12/13 or Kali, reachable over SSH with sudo rights.

Based on the `common` role of [CS3-Infra](https://github.com/Server2090/CS3-Infra).
