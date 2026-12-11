# Lab 0 — Install your tools (on the control VM)

## 1. Ansible, Git and friends

```bash
sudo apt update
sudo apt install -y ansible git nmap curl wget gpg
ansible --version          # should print "ansible [core 2.xx]"
```

Ansible is only needed on the **control** VM. The target just needs SSH and
Python, and every Debian and Kali box already has both.

## 2. VSCodium — a code editor to explore the project

VSCodium is the free, open-source build of VS Code. Add its package repository,
then install it:

```bash
# 1. Trust VSCodium's signing key
wget -qO - https://gitlab.com/paulcarroty/vscodium-deb-rpm-repo/raw/master/pub.gpg \
  | gpg --dearmor | sudo dd of=/usr/share/keyrings/vscodium-archive-keyring.gpg

# 2. Tell apt where VSCodium lives
printf 'Types: deb\nURIs: https://download.vscodium.com/debs\nSuites: vscodium\nComponents: main\nArchitectures: amd64 arm64\nSigned-by: /usr/share/keyrings/vscodium-archive-keyring.gpg\n' \
  | sudo tee /etc/apt/sources.list.d/vscodium.sources

# 3. Install it
sudo apt update && sudo apt install -y codium
```

## 3. Add the Ansible extension

It colors the YAML, warns you about mistakes as you type, and shows the docs for
any module when you hover over it.

```bash
codium --install-extension redhat.ansible
```

## 4. Open the project

After you clone the repo in [Lab 1](01-setup.md):

```bash
cd ~/iac-template
codium .
```

Handy keys:

| Keys | Does |
|---|---|
| `Ctrl+P` | Jump to a file by name (try `site.yml`) |
| `Ctrl+Shift+F` | Search every file (try `nginx_port`) |
| `` Ctrl+` `` | Open a terminal inside the editor |
| Hover over a module name | Show its docs (needs the Ansible extension) |

> If VSCodium asks whether you trust the authors of this folder, say **Yes**.
> Otherwise the Ansible extension stays switched off.
