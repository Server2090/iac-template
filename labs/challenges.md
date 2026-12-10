# Challenges — your turn

There's no step-by-step here. Use the hints, the comments in the code, and
`ansible-doc <module>`, for example `ansible-doc community.general.ufw`.

For every challenge, prove it worked:

1. The playbook finishes with `failed=0`.
2. Running it **again** gives `changed=0`.
3. You can show the result on the target, with a command or in the browser.

"On the target" means `ssh USER@TARGET_IP` from the control VM. Most checks need
`sudo`.

Commit each challenge with Git when it works.

---

### 🟢 1. No-edit title change
Change the web page title **without editing any file**.
*Hint:* look at the comments at the top of `roles/webserver/defaults/main.yml`.

### 🟢 2. Stricter bouncer
Make fail2ban ban an IP after **3** failed logins instead of 5, and for
**10 minutes** instead of 1 hour.
*Hint:* which file holds the "factory settings"? Prove it worked with
`sudo fail2ban-client get sshd maxretry` on the target.

### 🟡 3. One more kernel setting
Hide kernel memory addresses from normal users by setting `kernel.kptr_restrict` to `2`.
*Hint:* you should **not** need to touch any task file. Why not?

### 🟡 4. Move the website to port 8080
The site should load at `http://TARGET_IP:8080`.
*Hint:* the firewall rule follows the port by itself. Then run `nmap` again.
Is port 80 **still** open? Why would Ansible leave it open, and how do you close it?

### 🟡 5. Break it on purpose
In `roles/hardening/templates/sshd_config.j2`, change `Port {{ ssh_port }}` to
`Port banana`, then run the playbook.
What happened? Are you locked out of the target? Which line in `roles/hardening/tasks/ssh.yml`
saved you? Undo the change afterwards.

### 🔴 6. Your own role
Make a new role called `tools` that installs `htop`, `tree` and `curl` on the
target. Make it run from `site.yml` with the tag `tools`.
*Hint:* a role can be as small as one folder and one file:
`roles/tools/tasks/main.yml`.

### 🔴 7. A second page
Add an `about.html` page that shows the target's IP address and how much RAM it
has, using `ansible_facts`.
*Hint:* copy how `index.html.j2` is built and deployed. To see every fact
Ansible knows, run `ansible target -m setup | less`.

### 🏴 8. Blue team (stretch)
From the **control** VM, fail SSH logins on purpose until fail2ban bans you.
(Logging in as a user that doesn't exist counts as a failure.)
Then:
- prove you are banned
- find the ban rule in the firewall
- unban yourself

*Hint:* you'll need another way into the target while you're banned (its VM
console). Try `sudo fail2ban-client` and `sudo ufw status numbered`.
⚠️ While you're banned (1 hour by default), Ansible can't reach the target either.
