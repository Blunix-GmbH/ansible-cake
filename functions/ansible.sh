## INVENTORY
inventory_pass_reencrypt() {
    if ! which pass >/dev/null 2>&1; then
        echo "$cake_prompt ERROR pass is not installed, aborting!"
        exit 1
    fi
    test -d .pass/password-store/.gpg-id && mv -v .pass/password-store/.gpg-id .pass/password-store/.gpg-id.bak
    # Import all employees keys
    for gpg_key in `ls pass/gpg-keys/`; do
        echo "$cake_prompt Importing gpg public key: $gpg_key"
        gpg2 --import pass/gpg-keys/$gpg_key
        gpg_key_name="$(echo $gpg_key | sed 's/.asc//g')"
        if ! gpg2 --list-keys $gpg_key_name | grep ultimate >/dev/null 2>&1; then
            echo "$cake_prompt You need to turst this key: $gpg_key"
            sleep 2
            gpg2 --edit-key $gpg_key_name trust
        fi
        grep $gpg_key_name .pass/password-store/.gpg-id >/dev/null 2>&1 || echo $gpg_key_name >> .pass/password-store/.gpg-id
        echo
    done
    # Reencrypt the passwords when required
    pass init --path=. $(cat .pass/password-store/.gpg-id)
}


## HELPERS
ssh() {
    echo $@
    exit 1
    host=$1
    con=$2
    user=$3
    # Check if host exists
    if ! grep $host inventory/hosts >/dev/null 2>&1; then
        echo "ERROR: host not defined in inventory/hosts"
    fi
    # Check connection option
    if [[ "$con" == "vpn" ]]; then
        word=nic_wg_mesh_ip
    elif [[ "$con" == "pub" ]]; then
        word=nic_pub_ip
    else
        echo "ERROR: unknown connection option. possible connection options: vpn, pub"
        exit 1
    fi
    # Check if user is defined
    if [ -z "$user" ]; then
        user=root
    fi
    # Find IP
    ip=$(grep $host inventory/hosts | grep $word | tr ' ' '\n' | grep $word | cut -d '=' -f 2)
    # Connect
    echo ssh ${user}@${ip}
}



## PROVISIONING
provisioning_accept_ssh() {             ansible-playbook plays/provisioning/accept-new-hosts.yml $CAKE_ARGS -e 'host_key_checking=False' -vv; }
provisioning_python() {                 ansible-playbook plays/provisioning/python.yml $CAKE_ARGS; }
provisioning_cloud_provider_hetzner() { ansible-playbook plays/provisioning/cloud-provider/hetzner.yml $CAKE_ARGS; }
provisioning_cloud_provider_ionos() {   ansible-playbook plays/provisioning/cloud-provider/ionos.yml $CAKE_ARGS; }
provisioning_cloud_provider_sys11() {   ansible-playbook plays/provisioning/cloud-provider/sys11.yml $CAKE_ARGS; }
provisioning_apt() {                    ansible-playbook plays/provisioning/apt.yml $CAKE_ARGS; }
provisioning_partition() {              ansible-playbook plays/provisioning/partition.yml $CAKE_ARGS; }
provisioning_hostname() {               ansible-playbook plays/provisioning/hostname.yml $CAKE_ARGS; }
provisioning_locales() {                ansible-playbook plays/provisioning/locales.yml $CAKE_ARGS; }
provisioning_gather_facts() {
    rm -rv ~/.ansible/tmp/${company_short}/fact-cache.json/*
    mkdir -p ~/.ansible/tmp/${company_short}
    ansible-playbook plays/provisioning/gather-facts.yml $INVENTORY $CHECK $VERBOSE
}
provisioning_overview() {      ansible-playbook plays/provisioning/overview.yml $CAKE_ARGS; }
provisioning_reboot() {        ansible all $CAKE_ARGS -m shell -a '/sbin/shutdown -r now'; }

# Run complete provisioning
provisioning() {
    run provisioning_accept_ssh
    run provisioning_python
    #run provisioning_cloud_provider_sys11
    #run provisioning_cloud_provider_profitbricks
    #run provisioning_cloud_provider_hetzner
    run provisioning_apt
    run provisioning_partition
    run provisioning_hostname
    run provisioning_locales
    run provisioning_gather_facts
    run provisioning_overview
}



## BASELINE
baseline_sudo() {           ansible-playbook plays/baseline/sudo.yml $CAKE_ARGS; }
baseline_ssh() {            ansible-playbook plays/baseline/ssh.yml $CAKE_ARGS; }
baseline_mailrelay() {      ansible-playbook plays/baseline/mailrelay.yml $CAKE_ARGS; }
baseline_ntp() {            ansible-playbook plays/baseline/ntp.yml $CAKE_ARGS; }
baseline_atop() {           ansible-playbook plays/baseline/atop.yml $CAKE_ARGS; }
baseline_tinc() {           ansible-playbook plays/baseline/tinc/main.yml $CAKE_ARGS; }
baseline_fail2ban() {       ansible-playbook plays/baseline/fail2ban.yml $CAKE_ARGS; }
baseline_shorewall() {      ansible-playbook plays/baseline/shorewall.yml $CAKE_ARGS; }
baseline_letsencrypt() {    ansible-playbook plays/baseline/letsencrypt.yml $CAKE_ARGS; }

# Run complete baseline
baseline() {
    run_tmux baseline_sudo
    run_tmux baseline_ssh
    run_tmux baseline_mailrelay
    run_tmux baseline_ntp
    run_tmux baseline_atop
    run_tmux baseline_letsencrypt
    wait_tmux
    run baseline_tinc
    wait_tmux
    run baseline_fail2ban
    run baseline_shorewall
}



## UTILITY STACK (UTILS)
utils_wireguard() {         ansible-playbook plays/utilities/wireguard-server.yml $CAKE_ARGS; }
utils_prometheus_server() { ansible-playbook plays/utilities/prometheus-server/main.yml $CAKE_ARGS; }
utils_backuppc_server() {   ansible-playbook plays/utilities/backuppc-server.yml $CAKE_ARGS; }
utils_graylog_server() {    ansible-playbook plays/utilities/graylog-server/main.yml $CAKE_ARGS; }
utils_gitlab() {            ansible-playbook plays/utilities/gitlab.yml $CAKE_ARGS; }
utils_gitlab_runner() {
                            ansible-playbook plays/utilities/gitlab-runner.yml $CAKE_ARGS
                            read -p "TODO To use the runner create a project in gitlab and set a runner token in its settings. Edit the gitlab_runner_registration_token password, then press ENTER" wait
}

utils() {
    run_tmux utils_letsencrypt
    run_tmux utils_wireguard
    wait_tmux
    run_tmux utils_backuppc_server
    run_tmux utils_graylog_server
    run_tmux utils_prometheus_server
    run_tmux utils_gitlab
    wait_tmux
    run_tmux baseline_backuppc_client
    run_tmux baseline_prometheus_exporters
    run_tmux baseline_graylog_client
    run_tmux utils_gitlab_runner
    wait_tmux
}



## DEBUG
debug_cake_echo() {
    echo CAKE ENV TEST
}
debug_cake_env() {
    echo FUNCTION_RAW $FUNCTION_RAW
    echo FUNCTION $FUNCTION

    echo INVENTORY $INVENTORY
    echo LIMIT $LIMIT
    echo TAGS $TAGS
    echo CHECK $CHECK
    echo VERBOSE $VERBOSE
    echo DEBUG $DEBUG

    echo SEARCH $SEARCH
    echo LIST $LIST
}

debug_cake_functions() {
    run debug_cake_echo
    run debug_cake_env
}

debug_cake_tmux() {
    run debug_cake_env
    run debug_cake_functions
    sleep 1
    run_tmux debug_cake_echo
    wait_tmux
}

debug_inventory_pass() {    inventory/dynamic/password-store/inventory.py --list; }

debug_groups() {            ansible localhost -m debug -a 'var=groups' $CAKE_ARGS; }
debug_ips() {               grep 'nic_' ~/.ansible/tmp/${company_short}/fact-cache.json/*; }
debug_test() {              ansible-playbook plays/debug/test.yml $CAKE_ARGS; }
debug_vars() {              ansible all -m debug -a "var=hostvars[inventory_hostname]" $CAKE_ARGS; }
debug_ping() {              ansible all -m ping $CAKE_ARGS; }
