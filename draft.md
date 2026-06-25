### Install dependencies

```bash
sudo apt install samba samba-common-bin smbclient cifs-utils
```

### Set up credentials

```bash
sudo nano /etc/samba/creds
# type your credentials
username=username
password=password
```

### Create mount point

```bash
sudo mkdir /media/Engineering
```

### Automount share

```bash
sudo nano /etc/fstab
# add the line at the end
//10.1.10.201/Engineering /media/Engineering cifs credentials=/etc/samba/creds,uid=1000,gid=1000,_netdev,x-systemd.automount,x-systemd.requires=network-online.target 0 0
```

### Test configuration

```bash
sudo mount -a
```

NOTE: If the configuration doesn't work, make sure to revert the `/etc/fstab` file to its original state, otherwise the computer may not be able to boot.
