# Lab 3 — Change the server by changing code

Rule: **we never SSH into the target to change things by hand.** We change the
code, and Ansible makes the server match.

## 1. Change the page title

Open `roles/webserver/defaults/main.yml` and change `nginx_index_page_title`.

## 2. Preview the change

```bash
ansible-playbook site.yml --check --diff
```

`--check` means "don't touch anything". `--diff` means "show me the before and
after".

> A dry run only works on a server that has been built at least once. On a
> brand-new server it stops at the first service that isn't installed yet.

## 3. Apply only the part that matters

```bash
ansible-playbook site.yml --tags webserver_configure
```

Tags let you run one slice of the recipe. Find them in `roles/*/tasks/main.yml`.
Refresh the browser (or `curl -s http://TARGET_IP | grep title`).

## 4. Save your work in Git

```bash
git status
git diff
git add -A
git commit -m "Change the page title"
git log --oneline
```

Git is like save points in a game. Every change to the server is now written
down: who made it, when, and why. If something breaks, you can go back.

➡️ Now try [the challenges](challenges.md).
