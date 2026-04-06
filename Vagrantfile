Vagrant.configure("2") do |config|

    # Check if the machine has been provisioned yet
    if File.exist?(".vagrant/machines/lb01/virtualbox/action_provision")
        config.ssh.username = "devops"
    else
        config.ssh.username = "vagrant"
    end

  # Global provisions
  config.vm.provision "shell", path: "./setup_devops_user.sh"

  config.vm.provider "virtualbox" do |vb|
      vb.memory = 512
      vb.cpus = 1
      vb.customize ["modifyvm", :id, "--hwvirtex", "on"]
      vb.customize ["modifyvm", :id, "--nested-paging", "on"]
      vb.customize ["modifyvm", :id, "--paravirt-provider", "minimal"]
      vb.customize ["modifyvm", :id, "--graphicscontroller", "vmsvga"]
  end

    # Define the Load Balancer
    config.vm.define "lb01" do |lb|
        lb.vm.hostname = "lb01"
        lb.vm.box = "bento/ubuntu-24.04"
        lb.vm.network "private_network", ip: "192.168.56.10"

        # Copy HAProxy config to the VM
        lb.vm.provision "file", source: "./haproxy.cfg", destination: "/tmp/haproxy.cfg"

        # Install HAProxy and swap the file
        lb.vm.provision "shell", path: "./setup_lb.sh"
    end

    # Define the Web Servers
    config.vm.define "web01" do |web|
        web.vm.hostname = "web01"
        web.vm.box = "bento/ubuntu-24.04"
        web.vm.provision "shell", path: "./setup_web.sh"
        web.vm.network "private_network", ip: "192.168.56.11"
    end

    config.vm.define "web02" do |web|
        web.vm.hostname = "web02"
        web.vm.box = "bento/ubuntu-24.04"
        web.vm.provision "shell", path: "./setup_web.sh"
        web.vm.network "private_network", ip: "192.168.56.12"
    end

    config.vm.define "app01" do |app|
        app.vm.hostname = "app01"
        app.vm.box = "bento/ubuntu-24.04"
        app.vm.network "private_network", ip: "192.168.56.13"
        app.vm.provision "shell", path: "./setup_app.sh"
    end
end