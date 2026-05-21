# UPGRADE NOTES

Follow these steps to use later versions of ansible-cake.

To change the version of ansible-cake in your playbook, edit `playbook/start-cake.sh` line 8:

```
cake_container_image_tag="13.2.3"
```




## 13.0.1 -> 13.0.2

#### Update ansible.cfg

Make ansible use the SSH private key location by adding this to `playbook/ansible.cfg`:

```
[ssh_connection]
ssh_args = -o ControlMaster=auto -o ControlPersist=1m -o ForwardAgent=yes -o ConnectTimeout=10 -i $SSH_PRIVATE_KEY_PATH
```


#### Update .env

Update line 14 in the `playbook/.env` file:
```
export PASSAGE_IDENTITIES_FILE=${SSH_PRIVATE_KEY_PATH:-/home/ansible/.ssh/id_ed25519}
```




## 13.0.0 -> 13.0.1

#### Update .env.user

Define your personal private key location by adding the `SSH_PRIVATE_KEY_PATH` BASH variable to `playbook/.env.user`. This variable has to be defined in this file.

`/home/ansible/.ssh/` is mounted from your workstations `~/.ssh/` directory.

Default:
```
# SSH ed25519 private key path
export SSH_PRIVATE_KEY_PATH=/home/ansible/.ssh/id_ed25519
```

Custom:
```
# SSH ed25519 private key path
export SSH_PRIVATE_KEY_PATH=/home/ansible/.ssh/customer/id_ed25519
```
