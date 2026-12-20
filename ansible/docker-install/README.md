# Docker install

Installs Docker Engine and the Compose plugin from Docker's official Ubuntu apt repository. Pass `-e '{"docker_users":["ubuntu"]}'` to add users to the `docker` group.

```sh
ansible-playbook -i inventories/example.ini -K docker-install/playbook.yml
```
