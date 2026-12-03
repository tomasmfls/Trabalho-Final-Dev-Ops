# -*- mode: ruby -*-
# Vagrantfile do Trabalho Final de DevOps - Tomas Madruga Flores
# Sobe 4 maquinas Rocky Linux 9 no VirtualBox, todas na rede privada 192.168.56.0/24

MAQUINAS = [
  # nome       ip                memoria  cpus  portas [convidado, hospedeiro]
  { nome: "control", ip: "192.168.56.110", memoria: 1024, cpus: 1, portas: [] },
  { nome: "app01",   ip: "192.168.56.111", memoria: 1024, cpus: 1, portas: [[80, 8081]] },
  { nome: "db01",    ip: "192.168.56.112", memoria: 1024, cpus: 1, portas: [] },
  { nome: "ci01",    ip: "192.168.56.113", memoria: 6144, cpus: 4, portas: [[9000, 9000], [8080, 8090]] }
]

# linhas do /etc/hosts para as maquinas se acharem pelo nome
HOSTS = MAQUINAS.map { |m| "#{m[:ip]} #{m[:nome]}" }.join("\n")

Vagrant.configure("2") do |config|
  config.vm.box = "generic/rocky9"
  config.vm.box_check_update = false
  config.vm.synced_folder ".", "/vagrant", disabled: true

  MAQUINAS.each do |vm|
    config.vm.define vm[:nome] do |m|
      m.vm.hostname = vm[:nome]
      m.vm.network "private_network", ip: vm[:ip]

      vm[:portas].each do |convidado, hospedeiro|
        m.vm.network "forwarded_port", guest: convidado, host: hospedeiro
      end

      m.vm.provider "virtualbox" do |vb|
        vb.name   = "tomas-#{vm[:nome]}"
        vb.memory = vm[:memoria]
        vb.cpus   = vm[:cpus]
      end

      # provisionamento comum: /etc/hosts e login por senha liberado (para o ssh-copy-id)
      m.vm.provision "shell", inline: <<-SHELL
        sed -i '/192.168.56.11/d' /etc/hosts
        echo "#{HOSTS}" >> /etc/hosts
        sed -i 's/^#\\?PasswordAuthentication.*/PasswordAuthentication yes/' /etc/ssh/sshd_config
        rm -f /etc/ssh/sshd_config.d/*-cloud*.conf
        systemctl restart sshd
      SHELL

      # so o control recebe o Ansible e o Git
      if vm[:nome] == "control"
        m.vm.provision "shell", inline: <<-SHELL
          dnf install -y epel-release
          dnf install -y ansible-core git sshpass
        SHELL
      end
    end
  end
end
