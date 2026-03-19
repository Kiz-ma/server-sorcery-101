Vagrant.configure("2") do |config|
    #Define the Load Balancer
    config.vm.define "lb01" do |lb|
        lb.vm.box = "bento/ubuntu-24.04"
        lb.vm.network "private_network", ip: "192.168.56.10"
        lb.vm.provider "virtualbox" do |vb|
            vb.memory = 512
            vb.cpus = 1
            vb.gui = false
            vb.customize ["modifyvm", :id, "--hwvirtex", "on"]
            vb.customize ["modifyvm", :id, "--nested-paging", "on"]
            vb.customize ["modifyvm", :id, "--paravirt-provider", "minimal"]
            vb.customize ["modifyvm", :id, "--graphicscontroller", "vmsvga"]
        end
    end

    #Define the Web Servers
    config.vm.define "web01" do |web|
        web.vm.box = "bento/ubuntu-24.04"
        web.vm.network "private_network", ip: "192.168.56.11"
        web.vm.provider "virtualbox" do |vb|
            vb.memory = 512
            vb.gui = false
            vb.cpus = 1
            vb.customize ["modifyvm", :id, "--hwvirtex", "on"]
            vb.customize ["modifyvm", :id, "--nested-paging", "on"]
            vb.customize ["modifyvm", :id, "--paravirt-provider", "minimal"]
            vb.customize ["modifyvm", :id, "--graphicscontroller", "vmsvga"]
        end
    end

    config.vm.define "web02" do |web|
        web.vm.box = "bento/ubuntu-24.04"
        web.vm.network "private_network", ip: "192.168.56.12"
        web.vm.provider "virtualbox" do |vb|
            vb.memory = 512
            vb.gui = false
            vb.cpus = 1
            vb.customize ["modifyvm", :id, "--hwvirtex", "on"]
            vb.customize ["modifyvm", :id, "--nested-paging", "on"]
            vb.customize ["modifyvm", :id, "--paravirt-provider", "minimal"]
            vb.customize ["modifyvm", :id, "--graphicscontroller", "vmsvga"]
        end
    end
end

    #TODO: Define the App Server
    
        