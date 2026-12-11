# Challenges — build on top of what you made

Each challenge adds something **real** to your server. You don't get the code,
but you do get exactly what to build. Use the existing roles as examples: almost
everything you need already appears somewhere in `roles/`.

**Done means all three of these:**
1. `ansible-playbook site.yml` finishes with `failed=0`.
2. Running it **again** gives `changed=0`.
3. You can **prove** it with the check command listed in the challenge.

Commit each challenge with Git when it works.

**Build it the Unix way:** each new role does **one job**. The scoreboard role
serves the scoreboard. It doesn't install nginx again, because the webserver
role already does that. Settings go in `defaults/`, steps go in `tasks/`.

Useful everywhere:
- `ansible-doc <module>` shows the manual and examples for a module, e.g. `ansible-doc ansible.builtin.user`.
- "On the target" means `ssh debian@TARGET_IP` from your laptop VM.

---

## 1. (Easy) Two more kernel settings

Add these two settings to the `sysctl_hardening` list in
`roles/hardening/defaults/main.yml`:

| Setting | Value | What it does |
|---|---|---|
| `kernel.yama.ptrace_scope` | `2` | Only root can attach a debugger (`gdb -p`, `strace -p`) to another process, so a hacked account can't read other programs' memory |
| `kernel.kptr_restrict` | `2` | Hides kernel memory addresses from every user, so exploits can't read where the kernel lives |

**Prove it (on the target):**
```bash
sudo sysctl kernel.yama.ptrace_scope kernel.kptr_restrict
```
Also run `ansible-playbook tests/verify.yml`. It checks your new settings
automatically. Why?

**Think:** you didn't touch `tasks/sysctl.yml` at all. Why did it still work?

---

## 2. (Medium) A `users` role: accounts for your team

Make a new role, `roles/users/`, that creates:

| What | Details |
|---|---|
| Group | `ctf` |
| User `alice` | shell `/bin/bash`, groups `ctf` **and** `sudo` (she's the team captain) |
| User `bob` | shell `/bin/bash`, group `ctf` |

Rules:
- Put the list of users in `roles/users/defaults/main.yml` as a variable
  called `lab_users`. The task should **loop** over it, so adding a third person
  means adding one line of data and no new tasks.
- Add a third play to `site.yml` that runs the role, with the tag `users`.

**Prove it (on the target):**
```bash
id alice     # groups should include ctf and sudo
id bob       # groups should include ctf only
```

**Hints:** `ansible-doc ansible.builtin.group`, `ansible-doc ansible.builtin.user`
(look at `groups` and `append`). For the loop, look at how `tasks/sysctl.yml`
does it.

---

## 3. (Medium) A second website: the CTF scoreboard

Make a new role, `roles/scoreboard/`, that serves a second site **next to** the
first one:

| What | Value |
|---|---|
| Port | `8080` |
| Files folder | `/var/www/scoreboard` |
| Nginx config name | `scoreboard` (in `sites-available`, linked in `sites-enabled`) |
| Page | `index.html` built from a template `scoreboard.html.j2` |

The page must show a table of teams built from this variable in
`roles/scoreboard/defaults/main.yml`:

```yaml
scoreboard_teams:
  - name: Red Team
    points: 300
  - name: Blue Team
    points: 450
  - name: Purple Team
    points: 200
```

Don't forget the firewall. Port 8080 is closed until you open it.

**Prove it:**
```bash
curl http://TARGET_IP:8080      # shows all three teams
nmap -Pn TARGET_IP              # 22, 80 and 8080 open
```

**Hints:**
- Copy the shape of `roles/webserver/`: tasks, templates, handlers, defaults.
- A Jinja2 loop in a template looks like this:
  ```
  {% for team in scoreboard_teams %} ... {{ team.name }} ... {% endfor %}
  ```
- A role can only use its **own** handlers, unless it runs in the same play.

**Bonus:** sort the teams so the highest score is first. Look up the Jinja2
`sort` filter.

---

## 4. (Hard) A file server with Samba

CTF players enumerate SMB shares all the time. Now **you** run one. Make a new
role, `roles/fileserver/`, that:

1. Installs the `samba` package.
2. Creates the folder `/srv/share` with a file `README.txt` inside, built from a
   template, that says: `Welcome to the file share on <the target's hostname>`.
3. Writes `/etc/samba/smb.conf` from a template with one share:

   | Setting | Value |
   |---|---|
   | Share name | `labshare` |
   | Path | `/srv/share` |
   | Read only | yes |
   | Guests (no password) allowed | yes |

4. Checks the config **before** installing it. Samba's checker is
   `testparm -s <file>`. (Which task in the hardening role does exactly this for SSH?)
5. Opens port `445/tcp` in the firewall.
6. Makes sure the `smbd` service is running and enabled, and restarts it
   through a handler when the config changes.

**Prove it (from your laptop VM):**
```bash
sudo apt install -y smbclient
smbclient -L //TARGET_IP -N                              # lists "labshare"
smbclient //TARGET_IP/labshare -N -c 'get README.txt -'  # prints the welcome line
```

**Hints:**
- In `[global]`, guests need `map to guest = bad user`.
- In the share, use `guest ok = yes` and `read only = yes`.
- `man smb.conf` has everything.

**Think like an attacker:** you just made an anonymous, read-only share. What
would a CTF player look for in one? Why is "read only" so important here?

---

## 5. (Medium) Nightly backups

Add a role, `roles/backup/`, that backs up the websites every night:

| What | Value |
|---|---|
| Backup folder | `/var/backups/www` (owner root, mode `0700`) |
| Cron job name | `backup websites` |
| When | every day at **02:00** |
| Command | `tar czf /var/backups/www/www-$(date +\%F).tar.gz /var/www` |

**Prove it (on the target):**
```bash
sudo crontab -l     # shows "#Ansible: backup websites" and your job
```
Then run the command once by hand with `sudo` and check that a `.tar.gz`
appears.

**Hints:** `ansible-doc ansible.builtin.cron`. Why is there a `\` before the
`%`? (Search "cron percent sign".)

---

## 6. (Stretch) test what you built

Good engineers prove their work. Add checks to `tests/verify.yml` for
challenges 2–5:

- The scoreboard page on port 8080 contains `Blue Team`.
- `id alice` includes the `ctf` and `sudo` groups.
- `smbclient -L` from the laptop lists `labshare`. (Run it with `delegate_to: localhost`.)
- root's crontab contains `backup websites`.

`ansible-playbook tests/verify.yml` must pass. Then break something on purpose,
for example stop smbd on the target, and watch your test catch it.
