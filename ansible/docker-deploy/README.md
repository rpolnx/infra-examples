# Docker deploy

Validates a Compose file and deploys it with `community.docker.docker_compose_v2` on the controller.

```sh
export MONGO_INITDB_ROOT_PASSWORD=change-me
ansible-playbook docker-deploy/playbook.yml
```
