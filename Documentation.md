This documentation file will specify the requirements and how they are being met by the scripts and configurations in this repository.

# Vagrant file

- Disables auto-updates for VirtualBox Guest Additions (So that vagrant up doesn't hang forever and we already have auto upgrades)
- Inserts new private SSH key into each VM (So that we can SSH into the VMs since password auth is disabled)
- Sets boot timeout to 600 seconds (In case setup goes south, it should time out instead of hanging for too long)
- Sets memory to 512MB and CPUs to 1 as the default (except for the load balancer which has 1024MB, since it has higher reported resource usage on netdata)
- Runs setup_devops_user.sh on all VMs
- Runs setup_lb.sh on the Load Balancer
- Runs setup_web.sh on the Web Servers
- Runs setup_app.sh on the App Server

# setup_devops_user.sh
- Installs essential system management and security tools (`ufw`, `unattended-upgrades`, `fail2ban`).
- Sets up local DNS resolution via `/etc/hosts`.
- Creates the `devops` user, assigns a default password, and adds it to the `sudo` group.
- Enforces a secure `sudoers` policy (requiring a password for `devops`).
- Hardens SSH access by deploying a custom `sshd_config` and redirecting `vagrant` logins to `devops`.
- Configures a baseline UFW firewall policy (deny all incoming except SSH).
- Enforces a strict UMASK (`027`) globally via `/etc/login.defs` and `/etc/profile`.
- Enables automatic daily security updates via `unattended-upgrades`.
- Disables unused IPv6 networking.
- Configures and starts Fail2Ban to protect against SSH brute-force attacks.

# setup_lb.sh
- Installs HAProxy, OpenVPN, Netdata, and Google Authenticator (`libpam-google-authenticator`).
- Configures HAProxy to load balance traffic to the web servers.
- Generates an SSH keypair for `lb01`'s `devops` user and shares the public key to the Vagrant directory (`lb_key.pub`).
- Configures Two-Factor Authentication (2FA) for the `devops` user using Google Authenticator.
- Sets up OpenVPN: generates PKI infrastructure, server/client certificates, and outputs the `client1.ovpn` profile.
- Configures IP forwarding and NAT rules in UFW to route VPN traffic.
- Opens specific UFW ports for external and VPN traffic (HTTP, HAProxy Stats, Netdata, OpenVPN).
- Configures Netdata to act as the Parent node, accepting metrics streams from the other VMs.

# setup_web.sh
- Installs Nginx and Netdata.
- Configures a basic Nginx site to serve a welcome page.
- Waits for and authorizes `lb01`'s SSH public key for passwordless jump-box access.
- Configures UFW to only allow HTTP traffic from the Load Balancer (`lb01`).
- Configures Netdata to run as a Child node, streaming metrics to `lb01`.

# setup_app.sh
- Installs Python3 and Netdata.
- Sets up a systemd service (`myapp.service`) running a Python HTTP server on port 5000.
- Waits for and authorizes `lb01`'s SSH public key.
- Configures UFW to only allow API traffic from the Web Servers (`web01`, `web02`).
- Configures Netdata to run as a Child node, streaming metrics to `lb01`.

# lockdown.sh
- Finalizes the UFW configuration across all VMs.
- Enforces the default deny incoming / allow outgoing policy.
- Allows internal Netdata streaming (port 19999) between the private IP range.
- Allows management access from the Vagrant NAT interface (`10.0.2.2`).
- Allows trusted traffic from the VPN subnet (`10.8.0.0/24`).
# Requirements & Implementation

* **Requirement:** Student has created 4 VMs with descriptive names.
    * **Implementation:** Provisioned 4 Ubuntu 24.04 nodes via Vagrant: `lb01`, `web01`, `web02`, and `app01`.
* **Requirement:** VMs have appropriate resources allocated.
    * **Implementation:** Resources allocated in the `Vagrantfile` (e.g., 1GB RAM for `lb01`, 512MB for others). CPU caps implemented to prevent host resource exhaustion.
* **Requirement:** Hostnames are correctly set and resolvable.
    * **Implementation:** Configured `/etc/hosts` across the cluster. Verified by pinging hostnames (e.g., `ping web01` from `lb01`).
* **Requirement:** Static IP addresses are assigned to each VM.
    * **Implementation:** Private network IPs (`192.168.56.10-13`) assigned in Vagrant. Persistence verified via `ip a` after reboots.
* **Requirement:** All VMs can communicate with each other.
    * **Implementation:** Full mesh connectivity verified via pinging with 0% packet loss.
* **Requirement:** Only Load Balancer VM is accessible via browser.
    * **Implementation:** Public port forwarding (80/443) only exists for `lb01`. Internal nodes are isolated on the private network.
* **Requirement:** A user named `devops` is created on each VM.
    * **Implementation:** Automated user creation in provisioning scripts. Verified with `grep devops /etc/passwd`.
* **Requirement:** Password login is disabled.
    * **Implementation:** Attempt to ssh into any VM without the private key fails.
* **Requirement:** The `devops` user is added to the sudo group.
    * **Implementation:** User added to the `sudo` secondary group. Verified with `groups devops`.
* **Requirement:** The `devops` sudo commands are password protected.
    * **Implementation:** Sudoers file configured to require the `devops` user password for privilege escalation. Verified with `sudo -v`.
* **Requirement:** Root login is disabled for added security.
    * **Implementation:** `PermitRootLogin no` set in SSH configuration. Verified by attempting `ssh root@<IP>`.
* **Requirement:** Only user `devops` can login into all VMs.
    * **Implementation:** Access restricted by only providing the `devops` user with `authorized_keys` and redirecting `vagrant` SSH access to `devops`.
* **Requirement:** VMs are up-to-date with latest security patches.
    * **Implementation:** Provisioning scripts include `apt update && apt upgrade -y`. Verified with `apt list --upgradable`.
* **Requirement:** Unused network interfaces are disabled.
    * **Implementation:** Verified using `ip link show`. Only loopback(lo), Vagrant NAT (eth0), Private Network for the other VMs (eth1), and OpenVPN Tunnel (tun0) interfaces are active.
* **Requirement:** UFW (Uncomplicated Firewall) is activated and configured.
    * **Implementation:** Global "deny" policy with specific "allow" rules for SSH (22), Netdata (19999), HTTP (80), OpenVPN (1194), HAProxy (8080). 
    * **Security Note:** Port 19999 (Netdata) is explicitly restricted to the internal cluster network and the VPN subnet (`10.8.0.0/24`), ensuring monitoring data is not exposed to the public internet. Verified via `sudo ufw status verbose`.
* **Requirement:** Secure umask (022/027/077) is set for all users.
    * **Implementation:** Umask configured in `/etc/login.defs` and `/etc/profile`. Verified by checking permissions on newly created files.
* **Requirement:** Automatic security updates are enabled and configured.
    * **Implementation:** `unattended-upgrades` installed and active.
    * **Verification:** `cat /etc/apt/apt.conf.d/20auto-upgrades` shows:
        ```text
        APT::Periodic::Update-Package-Lists "1";
        APT::Periodic::Unattended-Upgrade "1";
        ```
* **Requirement:** Student has implemented additional technologies/security enhancements.
    * **Implementation:** **Two-Factor Authentication (2FA) for SSH.**
    * **Details:** Integrated `google-authenticator` with the PAM stack. SSH now requires both a **private SSH key** and a **changing 6-digit code**.
    * **Configuration:** Modified `/etc/pam.d/sshd` with `auth [success=done default=ignore] pam_google_authenticator.so` to bypass password prompts once 2FA is satisfied.
* **Requirement:** Student has set up basic Monitoring.
    * **Implementation:** **Netdata Parent/Child Streaming.**
    * **Configuration:** 
        - `lb01` is configured as a **Parent** node (Stream Receiver).
        - `web01`, `web02`, and `app01` are **Child** nodes (Streamers).
        - Communication is secured via a unique **API Key** (`netdata_api_key.txt`) generated during provisioning.
    * **Access Policy:** The monitoring dashboard is **not** accessible via the public Load Balancer IP. Access is strictly limited to the VPN tunnel at `http://10.8.0.1:19999`.
* **Requirement:** Student has implemented IPS (Intrusion Prevention Software).
    * **Implementation:** **Fail2Ban.**
    * **Details:** Configured to monitor SSH auth logs. Automatically bans IPs in UFW after 3 failed attempts. Verified via `sudo fail2ban-client status sshd`.