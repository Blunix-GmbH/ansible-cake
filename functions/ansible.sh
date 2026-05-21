## PASSAGE
passage_import_public_keys() {
    if ! test -d $PASSAGE_SSH_PUB_DIR; then
        echo "Please create and populate $PASSAGE_SSH_PUB_DIR, aborting!"
    else
        # Generate list of recipients for ssh keys
        cat $PASSAGE_SSH_PUB_DIR/* > $PASSAGE_RECIPIENTS_FILE
        chown ansible:ansible $PASSAGE_RECIPIENTS_FILE
        chmod 600 $PASSAGE_RECIPIENTS_FILE
        # Generate age format public keys from ssh public keys
        ls $PASSAGE_SSH_PUB_DIR | grep '\.pub$' | while read passage_ssh_pub_key_file; do
            cat $PASSAGE_SSH_PUB_DIR/$passage_ssh_pub_key_file | /home/ansible/go/bin/ssh-to-age -o $PASSAGE_AGE_PUB_DIR/$passage_ssh_pub_key_file
        done
        cat $PASSAGE_AGE_PUB_DIR/* > $PASSAGE_AGE_RECIPIENTS_FILE
        chown ansible:ansible $PASSAGE_AGE_RECIPIENTS_FILE
        chmod 600 $PASSAGE_AGE_RECIPIENTS_FILE
    fi
}

passage_reencrypt_passwords() {
    for age_file in `ls $PASSAGE_DIR`; do
        passage mv $age_file ${age_file}_temp
        passage mv ${age_file}_temp ${age_file}
    done
}

passage_reencrypt_logfiles() {
    age_recipients_list_arg=$(cat $PASSAGE_AGE_RECIPIENTS_FILE | sed 's/^/--recipient /g' | tr '\n' ' ')
    while read logfile; do
        age --decrypt --identity $PASSAGE_IDENTITIES_FILE --output ${logfile}_temp $logfile
        age $age_recipients_list_arg --output ${logfile} $logfile_temp
        rm $logfile_temp
    done <<< $(find /home/ansible/playbook/changelog/ -type f | grep '\.age$')
}



## PROVISIONING
provisioning_accept_ssh() {             ansible-playbook plays/provisioning/accept-new-hosts.yml $CAKE_ARGS -e 'host_key_checking=False' -vv; }
provisioning_python() {                 ansible-playbook plays/provisioning/python.yml $CAKE_ARGS; }
provisioning_cloud_provider_hetzner() { ansible-playbook plays/provisioning/cloud-provider/hetzner.yml $CAKE_ARGS; }
provisioning_cloud_provider_ionos() {   ansible-playbook plays/provisioning/cloud-provider/ionos.yml $CAKE_ARGS; }
provisioning_cloud_provider_sys11() {   ansible-playbook plays/provisioning/cloud-provider/sys11.yml $CAKE_ARGS; }
provisioning_cloud_provider_aws() {     ansible-playbook plays/provisioning/cloud-provider/aws.yml $CAKE_ARGS; }
provisioning_cloud_provider_gcloud() {  ansible-playbook plays/provisioning/cloud-provider/gcloud/main.yml $CAKE_ARGS; }
provisioning_apt() {                    ansible-playbook plays/provisioning/apt.yml $CAKE_ARGS; }
provisioning_partition() {              ansible-playbook plays/provisioning/partition.yml $CAKE_ARGS; }
provisioning_hostname() {               ansible-playbook plays/provisioning/hostname.yml $CAKE_ARGS; }
provisioning_locales() {                ansible-playbook plays/provisioning/locales.yml $CAKE_ARGS; }
provisioning_gather_facts() {
    rm -rv ~/.ansible/tmp/fact-cache.json/*
    mkdir -p ~/.ansible/tmp
    ansible-playbook plays/provisioning/gather-facts.yml $INVENTORY $CHECK $VERBOSE
}
provisioning_overview() {      ansible-playbook plays/provisioning/overview.yml $INVENTORY $CHECK $VERBOSE; }
provisioning_reboot() {        ansible all $CAKE_ARGS -m shell -a '/sbin/shutdown -r now'; }

# Run complete provisioning
provisioning() {
    run provisioning_accept_ssh
    run provisioning_python
    run provisioning_cloud_provider_hetzner
    run provisioning_cloud_provider_profitbricks
    run provisioning_cloud_provider_aws
    run provisioning_cloud_provider_sys11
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
baseline_systemd_timesyncd() { ansible-playbook plays/baseline/systemd-timesyncd.yml $CAKE_ARGS; }
baseline_atop() {           ansible-playbook plays/baseline/atop.yml $CAKE_ARGS; }
baseline_letsencrypt() {    ANSIBLE_DISPLAY_OK_HOSTS=True ansible-playbook plays/baseline/letsencrypt.yml $CAKE_ARGS; }
baseline_wireguard_mesh() { ansible-playbook plays/baseline/wireguard-mesh.yml $INVENTORY $CHECK $VERBOSE; }
baseline_dnscrypt_proxy() { ansible-playbook plays/baseline/dnscrypt-proxy.yml $INVENTORY $CHECK $VERBOSE; }
baseline_fail2ban() {       ansible-playbook plays/baseline/fail2ban.yml $CAKE_ARGS; }
baseline_shorewall() {      ansible-playbook plays/baseline/shorewall.yml $CAKE_ARGS; }

# Run complete baseline
baseline() {
    run_tmux baseline_sudo
    run_tmux baseline_ssh
    run_tmux baseline_mailrelay
    run_tmux baseline_ntp
    run_tmux baseline_atop
    wait_tmux
    run baseline_letsencrypt
    run baseline_wireguard_mesh
    run baseline_dnscrypt_proxy
    run baseline_fail2ban
    run baseline_shorewall
}



## UTILITY STACK SERVER COMPONENTS
util_server_wireguard() {              ansible-playbook plays/util/server/wireguard.yml $CAKE_ARGS; }
util_server_gitlab() {                 ansible-playbook plays/util/server/gitlab.yml $CAKE_ARGS; }
util_server_borgbackup() {             ansible-playbook plays/util/server/borgbackup.yml $CAKE_ARGS; }
util_server_prometheus() {             ansible-playbook plays/util/server/prometheus/main.yml $CAKE_ARGS; }
util_server_systemd_journal_remote() { ansible-playbook plays/util/server/systemd-journal-remote.yml $CAKE_ARGS; }
util_server_deploy() {                 ansible-playbook plays/util/server/deploy.yml $CAKE_ARGS; }



## UTILITY STACK CLIENT COMPONENTS
util_client_prometheus() {    ansible-playbook plays/util/client/prometheus.yml $CAKE_ARGS; }
util_client_prometheus_print_priorities() {
    grep -r system_priority inventory/ | \
        sed -e 's@inventory/.*_vars/@@g' -e 's/:prometheus_exporter_node_textfile_system_priority: "/ /g' -e 's/"//g' -e 's/.yml//g' \
        | column -t \
        | tac
}
util_client_borgbackup() {             ansible-playbook plays/util/client/borgbackup.yml $CAKE_ARGS; }
util_client_systemd_journal_upload() { ansible-playbook plays/util/client/systemd-journal-upload.yml $CAKE_ARGS; }
util_client_gitlab_runner() {          ansible-playbook plays/util/client/gitlab-runner.yml $CAKE_ARGS; }



## UTILITY STACK CORRECT ORDER OF SETUP
util() {
    run util_server_wireguard

    run util_server_gitlab
    run util_client_gitlab_runner

    run util_server_systemd_journal_remote
    run util_client_systemd_journal_upload

    run util_server_prometheus
    run util_client_prometheus
    util_client_prometheus_print_priorities

    run util_server_borgbackup
    run util_client_borgbackup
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

debug_inventory_pass() {    inventory/dynamic/passage-store/inventory.py --list; }

debug_groups() {            ansible localhost -m debug -a 'var=groups' $CAKE_ARGS; }
debug_ips() {               grep 'nic_' ~/.ansible/tmp/fact-cache.json/*; }
debug_test() {              ansible-playbook plays/debug/test.yml $CAKE_ARGS; }
debug_vars() {              ansible all -m debug -a "var=hostvars[inventory_hostname]" $CAKE_ARGS; }
debug_ping() {              ansible all -m ping $CAKE_ARGS; }
debug_borg_backups() {      ANSIBLE_STDOUT_CALLBACK=True ANSIBLE_LOAD_CALLBACK_PLUGINS=json ansible all -m shell -a "source /root/.bashrc.d/borgbackup.sh && borg list executable=/bin/bash" $CAKE_ARGS; }
