# Vagrantfile — builds the two lab computers as code.
#
#   vagrant up              create + boot both VMs
#   vagrant destroy -f      throw them away and start fresh
#
# debian (192.168.56.10)  the instructor/student laptop: a desktop to run
#                         Ansible and VSCodium from (opens in a window)
# target (192.168.56.11)  a brand-new Debian server for Ansible to set up
#
# Both log in as  debian / debian  (sudo asks for that password too).

# Runs once on each VM: make the "debian" user, like a fresh Debian install.
ADD_USER = <<~SHELL
  useradd -m -s /bin/bash -G sudo debian
  echo "debian:debian" | chpasswd
  sed -i "s/^127.0.1.1.*/127.0.1.1\t$(hostname)/" /etc/hosts   # so sudo can find its own name
SHELL

Vagrant.configure("2") do |config|
  config.vm.box = "bento/debian-13"
  config.vm.synced_folder ".", "/vagrant", disabled: true

  config.vm.define "target" do |target|
    target.vm.hostname = "target"
    target.vm.network "private_network", ip: "192.168.56.11"
    target.vm.provider("virtualbox") { |vb| vb.memory = 1024 }
    target.vm.provision "shell", inline: ADD_USER
  end

  config.vm.define "debian" do |debian|
    debian.vm.hostname = "debian"
    debian.vm.network "private_network", ip: "192.168.56.10"
    debian.vm.provider "virtualbox" do |vb|
      vb.gui = true            # show the desktop in a window
      vb.memory = 2560
      vb.cpus = 2
      vb.customize ["modifyvm", :id, "--vram", "64", "--graphicscontroller", "vmsvga"]
    end
    debian.vm.provision "shell", inline: ADD_USER
    # A small desktop + browser. Ansible is NOT preinstalled: Lab 0 does that.
    debian.vm.provision "shell", inline: <<~SHELL
      apt-get update -qq
      DEBIAN_FRONTEND=noninteractive apt-get install -y -qq xfce4 lightdm firefox-esr xfce4-terminal >/dev/null
      systemctl set-default graphical.target
      systemctl start lightdm
    SHELL
  end
end
