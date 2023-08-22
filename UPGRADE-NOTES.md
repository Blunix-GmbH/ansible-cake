# 11.0.0 -> 11.0.1

```
playbook/ansible.cfg:

[...]
ssh_args = -o ControlMaster=auto -o ControlPersist=1m -o ForwardAgent=yes -o ConnectTimeout=10 -i ~/.ssh/id_ed25519
[...]
```

