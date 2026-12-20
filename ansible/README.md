# Ansible examples

Each folder has one playbook and a short runbook. Inventories use documentation-only addresses (`192.0.2.0/24`). Replace with your own hosts; never commit real inventories or keys.

```sh
cd ansible
ansible-galaxy collection install -r requirements.yml
ansible-playbook --syntax-check basics/playbook.yml
ansible-playbook -i inventories/example.ini -K basics/playbook.yml
```

| Example | Purpose |
|---|---|
| `basics` | Connectivity smoke check, debug output, base group |
| `docker-install` | Install Docker Engine + Compose plugin from Docker's apt repository |
| `docker-deploy` | Validate and deploy the local Compose example |
| `mount-disk` | Partition, format ext4, and mount an attached data disk |
| `user-ssh` | Create an admin group, users, and install authorized SSH keys |
