# Vagrantfile — builds the two lab computers as code.
#
#   vagrant up              create + boot both VMs
#   vagrant ssh control     log into the control node (where you run Ansible)
#   vagrant destroy -f      throw them away and start fresh
#
# control (192.168.56.10)  has Ansible installed — the "chef"
# target  (192.168.56.11)  a plain Debian server — the "kitchen" Ansible sets up

Vagrant.configure("2") do |config|
  config.vm.box = "bento/debian-13"

  config.vm.provider "virtualbox" do |vb|
    vb.memory = 1024
    vb.cpus = 1
  end

  config.vm.define "target" do |target|
    target.vm.hostname = "target"
    target.vm.network "private_network", ip: "192.168.56.11"
  end

  config.vm.define "control" do |control|
    control.vm.hostname = "control"
    control.vm.network "private_network", ip: "192.168.56.10"
    # The repo folder on your laptop shows up inside the VM at /vagrant.
    control.vm.provision "shell", inline: "apt-get update -qq && apt-get install -y -qq ansible git sshpass nmap curl"
  end
end
