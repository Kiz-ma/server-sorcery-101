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