## INVENTORY
inventory_pass_reencrypt() {
    which pass || apt-get install pass # for linux
    mv -v inventory/dynamic/password-store/passwords/.gpg-id inventory/dynamic/password-store/passwords/.gpg-id.bak
    # Import all employees keys
    for gpg_key in `ls inventory/dynamic/password-store/gpg-keys/`; do
        echo "$cake_prompt Importing: $gpg_key"
        gpg2 --import inventory/dynamic/password-store/gpg-keys/$gpg_key
        gpg_key_name="$(echo $gpg_key | sed 's/.asc//g')"
        if ! gpg2 --list-keys $gpg_key_name | grep ultimate >/dev/null 2>&1; then
            echo "$cake_prompt You need to turst: $gpg_key"
            gpg2 --edit-key $gpg_key_name trust
        fi
        echo $gpg_key_name >> inventory/dynamic/password-store/passwords/.gpg-id
        echo
    done
    # Reencrypt the passwords when required
    pass init $(cat inventory/dynamic/password-store/passwords/.gpg-id)
}



## PROVISIONING
provisioning_hetzner() {       ansible-playbook plays/provisioning/hetzner.yml $CAKE_ARGS; }
provisioning_ionos() {         echo TODO implement me; }
provisioning_sys11() {         echo TODO implement me; }
provisioning_accept_ssh() {    ansible-playbook plays/provisioning/accept-new-hosts.yml $CAKE_ARGS -e 'host_key_checking=False' -vv; }
provisioning_basics() {        ansible-playbook plays/provisioning/basics.yml $CAKE_ARGS; }
provisioning_gather_facts() {
    [[ "$infrastructure_providers" =~ "ionos" ]] && rm -v /tmp/ansible-${company_short}-profitbricks.cache
    [[ "$infrastructure_providers" =~ "hetzner" ]] && echo TODO implement me
    [[ "$infrastructure_providers" =~ "sys11" ]] && echo TODO implement me
    rm -rv ~/.ansible/tmp/${company_short}/fact-cache.json/*
    mkdir -p ~/.ansible/tmp/${company_short}
    ansible-playbook plays/provisioning/gather-facts/main.yml $CAKE_ARGS
}
provisioning_overview() {      ansible-playbook plays/provisioning/overview/main.yml $CAKE_ARGS; }
provisioning_reboot() {        ansible all $CAKE_ARGS -m shell -a '/sbin/shutdown -r now'; }

# Run complete provisioning
provisioning() {
    run provisioning_accept_ssh
    run provisioning_sys11
    run provisioning_profitbricks
    run provisioning_hetzner
    run provisioning_basics
    run provisioning_gather_facts
    run provisioning_overviev
}



## BASELINE
baseline_apt() {            ansible-playbook plays/baseline/apt/main.yml $CAKE_ARGS; }
baseline_sudo() {           ansible-playbook plays/baseline/sudo.yml $CAKE_ARGS; }
baseline_ssh() {            ansible-playbook plays/baseline/ssh.yml $CAKE_ARGS; }
baseline_mailrelay() {      ansible-playbook plays/baseline/mailrelay-opensmtpd.yml $CAKE_ARGS; }
baseline_ntp() {            ansible-playbook plays/baseline/ntp.yml $CAKE_ARGS; }
baseline_atop() {           ansible-playbook plays/baseline/atop.yml $CAKE_ARGS; }
baseline_tinc() {           ansible-playbook plays/baseline/tinc/main.yml $CAKE_ARGS; }
baseline_tinc_ping_ip() {   ansible-playbook plays/baseline/tinc/ping.yml --tags tinc --skip-tags dns,local $CAKE_ARGS; }
baseline_dnsmasq() {
                            ansible-playbook plays/utilities/dnsmasq/main.yml --limit utils_gateway $CAKE_ARGS && \
                            ansible-playbook plays/utilities/dnsmasq/main.yml $CAKE_ARGS
}
baseline_dhclient() {
                            ansible-playbook plays/baseline/dhclient/main.yml $CAKE_ARGS
                            ansible all -m shell -a 'find /etc/ -type f -name resolv.conf.dhclient-new.* -exec rm -v {} \;'
}
baseline_tinc_ping_dns() {  ansible-playbook plays/baseline/tinc/ping.yml --tags tinc --skip-tags ip,local $CAKE_ARGS; }
baseline_tinc_ping_dns_local() { ansible-playbook plays/baseline/tinc/ping.yml --tags local $CAKE_ARGS; }
baseline_fail2ban() {       ansible-playbook plays/baseline/fail2ban.yml $CAKE_ARGS; }
baseline_shorewall() {      ansible-playbook plays/baseline/shorewall/main.yml $CAKE_ARGS; }
baseline_letsencrypt() {
                            ansible-playbook plays/baseline/letsencrypt.yml $CAKE_ARGS
}
baseline_prometheus_exporters() {
                            ansible-playbook plays/baseline/prometheus-exporters/main.yml $CAKE_ARGS
}

baseline_graylog_client() { ansible-playbook plays/baseline/graylog-client.yml $CAKE_ARGS; }
baseline_backuppc_client() { ansible-playbook plays/baseline/backuppc-client.yml $CAKE_ARGS; }

# Run complete baseline
baseline() {
    run baseline_apt
    run_tmux baseline_sudo
    run_tmux baseline_ssh
    run_tmux baseline_mailrelay
    run_tmux baseline_ntp
    run_tmux baseline_atop
    wait_tmux
    run baseline_tinc
    run baseline_tinc_ping_ip
    run_tmux baseline_dnsmasq
    run_tmux baseline_dhclient
    run_tmux baseline_letsencrypt
    wait_tmux
    run_tmux baseline_tinc_ping_dns
    run_tmux baseline_tinc_ping_dns_local
    wait_tmux
    run baseline_fail2ban
    run baseline_shorewall
}

# Attach baseline service to utility stack
baseline_utils() {
    utils_backuppc_server
    run_tmux baseline_graylog_client
    run_tmux baseline_backuppc_client
    run_tmux baseline_prometheus_exporters
    wait_tmux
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
    utils_tinc_ping_dns_local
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

debug_inventory() {
    set -x 2> /dev/null
    inventory/dynamic/password-store/inventory.py --list
    test -f inventory/dynamic/aws/ec2.py && inventory/dynamic/aws/ec2.py --list
    test -f inventory/dynamic/profitbricks/inventory.py && inventory/dynamic/profitbricks/inventory.py --list
    test -f inventory/dynamic/hetzner.py && inventory/dynamic/hetzner.py --list
    test -f inventory/dynamic/syseleven.py && inventory/dynamic/syseleven.py --list
    set +x 2> /dev/null
}

debug_groups() {            ansible localhost -m debug -a 'var=groups' $CAKE_ARGS; }
debug_ips() {               grep 'nic_' ~/.ansible/tmp/${company_short}/fact-cache.json/*; }
debug_test() {              ansible-playbook plays/debug/test.yml $CAKE_ARGS; }
debug_vars() {              ansible all -m debug -a "var=hostvars[inventory_hostname]" $CAKE_ARGS; }
debug_ping() {              ansible all -m ping $CAKE_ARGS; }
