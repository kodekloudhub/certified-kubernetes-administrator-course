# Compute Resources

Because we cannot use VirtualBox and are instead using Multipass, [a script is provided](../deploy-virtual-machines.sh) to create the three VMs.

1. Run the VM deploy script from your Mac terminal application

    ```bash
    ./deploy-virtual-machines.sh
    ```

2. Verify you can connect to all three (two if your Mac only has 8GB RAM) VMs:

    ```bash
    multipass shell controlplane
    ```

    You should see a command prompt like `ubuntu@controlplane:~$`

    Type the following to return to the Mac terminal

    ```bash
    exit
    ```

    Do this for `node01` and `node02` as well

If you encountered issues starting the VMs, you can try NAT mode. Note that in NAT mode you can only connect to your NodePort services from the browser on your Mac, not from other devices on your network.

1. Run
    ```
    ./delete-virtual-machines.sh
    ```
1. Edit `deploy-virtual-machines.sh` and change `BUILD_MODE="BRIDGE"` to `BUILD_MODE="NAT"` at line 15.
1. Run
    ```
    ./deploy-virtual-machines.sh
    ```


# Deleting the Virtual Machines

When you have finished with your cluster and want to reclaim the resources, perform the following steps

1. Exit from all your VM sessions
1. Run the [delete script](../delete-virtual-machines.sh) from your Mac terminal application

    ```bash
    ./delete-virtual-machines.sh
    ````

1. Clean stale DHCP leases. Multipass does not do this automatically and if it is not done you will eventually run out of IP addresses on the multipass VM network.

    The delete script shows you the leases left by your VMs and offers to remove them. Answer `y`, and enter your Mac password if asked. The previous file is saved as `/var/db/dhcpd_leases.bak`.

    If you answered `n`, or the script could not remove them, do it by hand:

    1. Edit the following

        ```bash
        sudo vi /var/db/dhcpd_leases
        ```

    1. Remove all blocks that look like this, specifically those with `name` set to `controlplane`, `node01`or `node02`
        ```text
        {
            name=controlplane
            ip_address=192.168.64.4
            hw_address=1,52:54:0:78:4d:ff
            identifier=1,52:54:0:78:4d:ff
            lease=0x65dc3134
        }
        ```

    1. Save the file and exit

Next: [Connectivity](./03-connectivity.md)<br>
Prev: [Prerequisites](./01-prerequisites.md)
