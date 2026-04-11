Vagrant.configure("2") do |config|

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
        if File.exist?(".vagrant/machines/lb01/virtualbox/action_provision")
            lb.ssh.username = "devops"
            lb.ssh.password = "devops"
            lb.ssh.sudo_command = "echo 'devops' | sudo -S %c"
        else
            lb.ssh.username = "vagrant"
        end
        lb.vm.hostname = "lb01"
        lb.vm.box = "bento/ubuntu-24.04"
        lb.vm.network "private_network", ip: "192.168.56.10"
        lb.vm.network "forwarded_port", guest: 1194, host: 1194, protocol: "udp"

        # Copy HAProxy config to the VM
        lb.vm.provision "file", source: "./haproxy.cfg", destination: "/tmp/haproxy.cfg"

        # Install HAProxy and swap the file
        lb.vm.provision "shell", path: "./setup_lb.sh"
        lb.vm.provision "shell", path: "./lockdown.sh"
    end

    # Define the Web Servers
    config.vm.define "web01" do |web|
        if File.exist?(".vagrant/machines/web01/virtualbox/action_provision")
            web.ssh.username = "devops"
            web.ssh.password = "devops"
            web.ssh.sudo_command = "echo 'devops' | sudo -S %c"
        else
            web.ssh.username = "vagrant"
        end
        web.vm.hostname = "web01"
        web.vm.box = "bento/ubuntu-24.04"
        web.vm.provision "shell", path: "./setup_web.sh"
        web.vm.provision "shell", path: "./lockdown.sh"
        web.vm.network "private_network", ip: "192.168.56.11"
    end

    config.vm.define "web02" do |web|
        if File.exist?(".vagrant/machines/web02/virtualbox/action_provision")
            web.ssh.username = "devops"
            web.ssh.password = "devops"
            web.ssh.sudo_command = "echo 'devops' | sudo -S %c"
        else
            web.ssh.username = "vagrant"
        end
        web.vm.hostname = "web02"
        web.vm.box = "bento/ubuntu-24.04"
        web.vm.provision "shell", path: "./setup_web.sh"
        web.vm.provision "shell", path: "./lockdown.sh"
        web.vm.network "private_network", ip: "192.168.56.12"
    end

    config.vm.define "app01" do |app|
        if File.exist?(".vagrant/machines/app01/virtualbox/action_provision")
            app.ssh.username = "devops"
            app.ssh.password = "devops"
            app.ssh.sudo_command = "echo 'devops' | sudo -S %c"
        else
            app.ssh.username = "vagrant"
        end
        app.vm.hostname = "app01"
        app.vm.box = "bento/ubuntu-24.04"
        app.vm.network "private_network", ip: "192.168.56.13"
        app.vm.provision "shell", path: "./setup_app.sh"
        app.vm.provision "shell", path: "./lockdown.sh"
    end
end