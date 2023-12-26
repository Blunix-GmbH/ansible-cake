# 11.0.1 -> 11.0.2

added BASH variable `SSH_PRIVATE_KEY_PATH variable` to `.env.user`, Example:

`.env.user`:
```
# SSH ed25519 private key path
export SSH_PRIVATE_KEY_PATH=~/.ssh/id_ed25519
```

If unset, the variable defaults to `~/.ssh/id_ed25519`.


# 11.0.0 -> 11.0.1

```
playbook/ansible.cfg:

[...]
ssh_args = -o ControlMaster=auto -o ControlPersist=1m -o ForwardAgent=yes -o ConnectTimeout=10 -i ~/.ssh/id_ed25519
[...]
```
