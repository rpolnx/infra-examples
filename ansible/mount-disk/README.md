# Mount disk

Partitions `/dev/sdb`, creates an ext4 filesystem, mounts it at `/data`, and writes the entry to `/etc/fstab`. Override `data_device`, `mount_path`, or `mount_owner` with `-e`.

Warning: destructive on an already-partitioned disk.

```sh
ansible-playbook -i inventories/example.ini -K mount-disk/playbook.yml
```
