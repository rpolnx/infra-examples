# User + SSH

Creates an `admin` group with passwordless sudo, creates users, generates local ed25519 key pairs under `keys/` (gitignored), and installs each public key.

```sh
ansible-playbook -i inventories/example.ini -K user-ssh/playbook.yml \
  -e '{"admin_users":["deploy"],"ssh_key_dir":"./keys"}'
```

`keys/` is ignored by git. Never commit generated private keys.
