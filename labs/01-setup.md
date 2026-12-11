# Lab 1 — Meet your two computers

You have two VMs:

| VM | Job | Restaurant version |
|---|---|---|
| **control** | You type commands here. Ansible is installed here. | The chef |
| **target** | The server Ansible sets up. You never log into it to configure it by hand. | The kitchen |

Everything below runs on the **control** VM. Did [Lab 0](00-install.md) first? Good.

## 1. Get the code

```bash
git clone https://github.com/Server2090/iac-template.git
cd iac-template
ls -R roles | head -40     # look around: every folder has a job
```

Tell Git who you are (it stamps this on every save point):

```bash
git config --global user.name "Your Name"
git config --global user.email "you@example.com"
```

## 2. Point Ansible at YOUR target

Open `inventory/hosts.yml` and set `ansible_host` (the target's IP) and
`ansible_user` (the username you log into the target with).

```bash
nano inventory/hosts.yml
```

## 3. Give Ansible a key instead of a password

Ansible logs in over SSH, the same SSH you use in CTFs. We use a **key**.
A password can be guessed. A key is like a 400-digit password that never leaves
your machine.

```bash
ssh-keygen -t ed25519            # press Enter for every question
ssh-copy-id USER@TARGET_IP       # answer "yes", then type the target's password ONE last time
ssh USER@TARGET_IP               # should log in with NO password. Then: exit
```

> **Warning:** do this step before Lab 2. The playbook turns password logins **off**.

## 4. Say hello

```bash
ansible all -m ping
```

`pong` means Ansible can reach the target and run Python on it.

> Every `ansible-playbook` run starts by asking `BECOME password:`. Type the
> target user's **sudo password**. Ansible needs root to change files in `/etc`.
