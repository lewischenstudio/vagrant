Vagrant.configure("2") do |config|
    # The most common configuration options are documented and commented below.
    # For a complete reference, please see the online documentation at
    # https://docs.vagrantup.com.
  
    # Every Vagrant development environment requires a box. You can search for
    # boxes at https://vagrantcloud.com/search.
    config.vm.box = "bento/ubuntu-20.04"
    config.disksize.size = '64GB'
    
    config.vm.provider "virtualbox" do |vb|
      # Customize the amount of memory on the VM:
      vb.memory = "8192"
    end
  
    # Upgrade as root.
    config.vm.provision "shell", privileged: true, path: "provisioners/upgrade.sh"

    # Provision as root.
    config.vm.provision "shell", privileged: true, path: "provisioners/root.sh"

    # Provision more as user.
    config.vm.provision "shell", privileged: false, path: "provisioners/user.sh"

    # Cleanup and reboot.
    config.vm.provision "shell", privileged: true, path: "provisioners/cleanup.sh"
end
