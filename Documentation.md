# Thought process for this task


## Initial thoughts
First choices for managing the VMs is VirtualBox and Vagrant to automate the creation and management of the VMs.

Using Ubuntu Server 24.04 LTS as the base image for the VMs, as it seems to be more documented than pure Debian or Alpine Linux.

Since VirtualBox's default Host only adapter uses 192.168.56.x, I'll use that for the network range of the VMs.

For the load balancer I'll use 192.168.56.10,
Web servers get 192.168.56.11 and 192.168.56.12,
and the App server gets 192.168.56.13.

Given that I want to run these VMs on my 8GB RAM laptop as well, I'll let the VMs access a fairly small pool of RAM. The load balancer gets 512MB, the web servers get 512MB each, and the app server gets 1GB.

I'm assuming because the App is what is being accessed the most, it'll need the most RAM. And that the web servers are mostly for serving static content. Will adjust if I run into any problems.


## Setup attempts

Been trying to get vagrant to run the VMs, they're not responsive and might have something to do with the fact that I have a Ryzen CPU. Gonna try some tweaks that Gemini is recommending to the Vagrantfile.

Tweaks worked.

## User creation

Set up a VM provisioner that created the devops users on each vm that we create. Also creating a .ssh directory for SSH keys.

## Web server choices

For running the web server I'm going to use nginx, since I've used it before and it's basically the world wide standard for serving static content.
Since now I need to install nginx automatically with provisioning, I need to change the vagrantfile to separate VM specific provisioning from the global provisioning.

Running the VMs, curling the web servers from the load balancer works and returns the correct content.

## Load balancer choices

For the load balancer I'm going to use HAProxy, since it's a lightweight load balancer that's been around for a while and is well documented.
Since I most likely want to tweak the configurations of HAProxy, I'll make a .cfg file outside of the vagrantfile to keep it tidy.

After tweaking HAProxy for a bit, I now can access the web servers and the app server through the load balancer as well as the HAProxy stats page 
lb01 -> web01/web02 http://192.168.56.10
lb01 -> web01/web02 -> app01 http://192.168.56.10/api/app_data.txt
lb01 -> HAProxy health http://192.168.56.10:8080/stats