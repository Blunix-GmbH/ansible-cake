# print usage / link to documentation
usage() {
    echo -e "$cake_prompt $(tput setaf 2)Documentation: https://www.blunix.com/manual/13/getting-started/ansible-cake/$(tput sgr0)"
}


# First run check
cake_check_first_run() {
    if [[ "$git_username" == "EDITME" ]]; then
        cake_log_message error "This seems to be the first time you run cake (your git_username is EDITME in .env.user). Please run \`cake setup\` first, aborting!"
        exit 1
    fi

}


# list available functions
list_functions() {
    cake_log_message info "Listing functions in \"$cake_script_path/functions/ansible.sh\":"
    cat $cake_script_path/functions/ansible.sh | grep '()' | grep -v cat | grep -v 'run()' | grep -v 'tmux()' | awk '{print $1}' | sed 's/()//g'
    cake_log_message info "Listing functions in \"$playbook_dir/cake.conf.sh\":"
    cat $playbook_dir/cake.conf.sh | grep '()' | grep -v cat | grep -v 'run()' | grep -v 'tmux()' | awk '{print $1}' | sed 's/()//g'
}

# keyword search for a function
search_function() {
    pattern=$1
    pattern="$(sed 's/[ -.]/_/g' <<< ${pattern})"
    list_functions | egrep "Searching for|$pattern"
}



# run a function
clear_color=$'\e[0m';
green_color=$'\e[92m'
red_color=$'\e[91m'
blue_color=$'\e[94m'
execute() {
    ask_run_function="False"
    repeat_function="False"
    while true; do
        # check how to run
        if [[ "$repeat_function" != "r" ]]; then
            cake_log_message clear "${blue_color}FUNCTION${clear_color} $FUNCTION $INVENTORY $CHECK $LIMIT $TAGS $VERBOSE"
            # print function content to screen
            declare -fp $FUNCTION
            read -n 1 -p "$cake_prompt ${blue_color}EXEC${clear_color} $FUNCTION $INVENTORY $CHECK $LIMIT $TAGS $VERBOSE | [ENTER]run [anykey]end: " ask_run_function
        fi
        # evaluate user input
        if [[ "$ask_run_function" != "" ]]; then
            echo
            break
        elif [[ "$ask_run_function" == "" ]] || [[ "$ask_run_fucntion" == "y" ]]; then
            # create changelog file if --check is disabled
            if [[ "$CHECK" == "" ]]; then
                changelog_log_name=${current_time}_${cake_username}_${FUNCTION}
                changelog_file=${changelog_dir}/${changelog_log_name}.log
                cake_log_message info "Saving changelog to: ${changelog_dirtime}/${changelog_log_name}"
                mkdir -p $changelog_dir
                exec &> >(tee -a "$changelog_file")
            fi
            # run the function
            export ANSIBLE_FORCE_COLOR=1
            export PY_COLORS=1
            [[ "$UNCHANGED" == "True" ]] && export ANSIBLE_DISPLAY_OK_HOSTS=True || export ANSIBLE_DISPLAY_OK_HOSTS=False
            echo
            $FUNCTION # $INVENTORY $CHECK $LIMIT $TAGS $VERBOSE
            # evaluate function results
            function_exit_code=$?
            if [[ "$function_exit_code" == "0" ]]; then
                result_color=$green_color
            else
                result_color=$red_color
            fi

            # Encrypt the changelog file
            if [[ "$CHECK" == "" ]]; then
                cake_log_message info "Encrypting changelog ${changelog_dirtime}/${changelog_log_name}"
                age -o $changelog_file.age $changelog_file
                rm $changelog_file
            fi
            # ask how to proceed
            echo; read -n 1 -p "$cake_prompt ${result_color}EXIT $function_exit_code${clear_color} $FUNCTION $INVENTORY $CHECK $LIMIT $TAGS $VERBOSE | [r]run again [anykey]proceed: " repeat_function; echo
            [[ "$repeat_function" != "r" ]] && break
        fi
    done
    # TODO howto reset this?
    [[ "$CHECK" == "" ]] && exec &> >(tee)
}



# run a function defined in another function by spawning a new instance of cake in the current tmux window
run() {
    run_function=$1
    run_args=$(echo $original_args | sed "s/-f $FUNCTION_RAW/-f $run_function/g")
    #echo $0 $run_args
    /bin/bash -c "$0 $run_args"
}

# run a function defined in another function by spawning a new instance of cake in a new tmux winodw
run_tmux() {
    run_function=$1
    tmux_args=$(echo $original_args | sed "s/-f $FUNCTION_RAW/-f $run_function/g")
    #echo $0 $tmux_args
    tmux select-layout -t ansible-cake.0 even-vertical
    tmux split-window "$0 $tmux_args"
}

# wait for other tmux panes to close
wait_tmux() {
    tmux select-pane -t ansible-cake.0
    cake_log_message info "Waiting for all other tmux panes to close"
    while [[ "$(tmux list-panes | wc -l)" -gt 1 ]]; do
        sleep 0.5
    done
    cake_log_message info "All other tmux panes have closed, proceeding"
}



# Helper functions
cake_setup() {
    test -f /home/ansible/playbook/.env.user || cp -v /home/ansible/playbook/.env.user.example /home/ansible/playbook/.env.user
    nano /home/ansible/playbook/.env.user
    source /usr/local/src/ansible-cake/functions/ansible.sh
    passage_import_public_keys
    .git/hooks/post-pull
}

cake_ssh() {
    ssh_host=$2
    ssh_user=${3:-$cake_ssh_username}
    ssh_connection_keyword=${4:-vpn}
    # Check if no arguments
    if test -z $ssh_host; then
        echo "$cake_prompt: Usage:   cake ssh <host> <user> <connection_type>"
        echo "$cake_prompt: Example: cake ssh backup root pub"
        return 1
    fi
    # Check if host exists
    if ! grep $ssh_host /home/ansible/playbook/inventory/hosts >/dev/null 2>&1; then
        cake_log_message error "Host \"$ssh_host\" is not defined in /home/ansible/playbook/inventory/hosts, aborting!"
        exit 1
    # Check if grep returns multiple lines
    elif ! [[ "$(grep $ssh_host /home/ansible/playbook/inventory/hosts | grep nic_pub_ip | wc -l)" == "1" ]]; then
        cake_log_message error "String \"$ssh_host\" matches multiple hosts defined in /home/ansible/playbook/inventory/hosts, aborting!"
        exit 1
    fi
    # Check connection option
    if [[ "$ssh_connection_keyword" == "vpn" ]]; then
        ssh_connection_name=nic_wg_mesh_ip
    elif [[ "$ssh_connection_keyword" == "pub" ]]; then
        ssh_connection_name=nic_pub_ip
    else
        cake_log_message error "Unknown connection option: \"ssh_connection_keyword\". Possible connection options: vpn, pub"
        return 1
    fi
    # Check if user is defined
    if [ -z "$ssh_user" ]; then
        ssh_user=root
    fi
    # Find IP
    ssh_ip=$(grep $ssh_host /home/ansible/playbook/inventory/hosts | grep $ssh_connection_name | tr ' ' '\n' | grep $ssh_connection_name | cut -d '=' -f 2 | head -n 1)
    # Connect
    cake_log_message info "Executing: ssh ${ssh_user}@${ssh_ip}"
    SSH_AUTH_SOCK=/ssh-agent ssh ${ssh_user}@${ssh_ip}
}

cake_shell() {
    cake_shell_target=$2
    cake_shell_connection_keyword=$3
    cake_shell_command=$4
    # Check if no arguments
    if test -z "$cake_shell_target"; then
        echo "$cake_prompt: Usage:   cake shell <host_or_group> <connection_type> \"<command\">"
        echo "$cake_prompt: Example: cake shell cus_www_prod vpn \"shorewall restart\""
        return 1
    fi
    # Check connection option
    if [[ "$cake_shell_connection_keyword" != "vpn" ]] && [[ "$cake_shell_connection_keyword" != "pub" ]]; then
        cake_log_message error "Unknown connection option: \"$cake_shell_connection_keyword\". Possible connection options: vpn, pub"
        exit 1
    fi
    # Check if cake_shell_command is defined
    if test -z "$cake_shell_command"; then
        cake_log_message error "Missing command as final argument, aborting!"
        exit 1
    fi
    # Run ansible command
    cake_log_message info "Executing: ansible -i inventory/$cake_shell_connection_keyword -m shell -a \"$cake_shell_command \""
    ansible \
        $cake_shell_target \
        --verbose \
        -i inventory/ \
        -i inventory/$cake_shell_connection_keyword \
        -m shell \
        -a "$cake_shell_command"
}

cake_pwgen() {
    if test -z $2; then
        cake_log_message error "Please specify the passage password name, aborting!"
        exit 1
    elif test -f /home/ansible/playbook/.passage/store/$2.age; then
        cake_log_message error "passage password file $2 already exists, aborting!"
        exit 1
    fi
    random_pw_length=$(( ( RANDOM % 32 ) + 32 ))
    pwgen -sy --remove-chars=\"\'\` $random_pw_length 1 | passage insert -e $2
    echo passage show $2
    passage show $2
}

cake_log() {
    log_grep_string=$2
    (cd /home/ansible/playbook/changelog/ && find */*.log.age -type f | grep "$log_grep_string" | sed 's/.log.age$//g' | sort)
    echo
    changelog_file_to_view=
    until test -f "/home/ansible/playbook/changelog/${changelog_file_to_view}.log.age"; do
        read -p "File to view: " changelog_file_to_view
        test -f "/home/ansible/playbook/changelog/${changelog_file_to_view}.log.age" || echo "File not found, try again"
    done
    touch /dev/shm/.age.key
    chmod 600 /dev/shm/.age.key
    /home/ansible/go/bin/ssh-to-age -private-key -i $PASSAGE_IDENTITIES_FILE -o /dev/shm/.age.key
    age --decrypt --identity /dev/shm/.age.key /home/ansible/playbook/changelog/${changelog_file_to_view}.log.age | less --raw-control-chars
    rm -f /dev/shm/.age.key
}

cake_roles() {
    ! test -f /home/ansible/playbook/requirements.yml && cake_log_message error "No /home/ansible/playbook/requirements.yml found"
    ansible-galaxy install --ignore-errors -r /home/ansible/playbook/requirements.yml
}

cake_status() {
    show_only=$2
    target_hosts=$3
    test -z "$show_only" && show_only="prom borg stat"
    if [[ "$show_only" == *"prom"* ]]; then
        echo -e "\n"
        cake_log_message info "PROMETHEUS ALERTS"
        /usr/local/src/ansible-cake/scripts/prometheus-status.py $target_hosts
    fi
    if [[ "$show_only" == *"borg"* ]]; then
        echo -e "\n"
        cake_log_message info "BORG BACKUPS"
        ANSIBLE_STDOUT_CALLBACK=True ANSIBLE_LOAD_CALLBACK_PLUGINS=json ansible all --limit "$target_hosts" -m shell -a "source /root/.bashrc.d/borgbackup.sh && borg list executable=/bin/bash"
    fi
    if [[ "$show_only" == *"stat"* ]]; then
        echo -e "\n"
        cake_log_message info "RESOURCE USAGE"
        echo "TODO WIP"
    fi
}

cake_grep() {
    grep_string=$2
    grep -ri --color "$grep_string" /home/ansible/playbook/inventory /home/ansible/playbook/plays /home/ansible/playbook/terraform /home/ansible/playbook/cake.conf.sh
}


# Run terraform like this:
# cake terraform --limit "util,cus-www-prod-web-1,cus_dev_prod"
# Currently the -l|--limit only supports inventory_hostnames, NOT groups!! TODO
cake_terraform() {

    # Process ghost mode
    # arg_ghost="$2"
    # tf_ghost=
    # [[ "$arg_ghost" == "ghost" ]] && tf_ghost="ghost"

    # Iterate terraform configs
    tf_root=/home/ansible/playbook/terraform

    # Define main.tf path file
    tf_main="$tf_root/main.tf"

    # process --limit arguments
    # Works only with --limit 'cus-www-prod-web-1,cus-www-prod-web-2', not with groups!
    enabled_hosts=()
    targets=()
    arg_enabled_servers=()
    if [[ -n "$LIMIT" ]]; then
        while IFS= read -r host_dashed <&3; do
            host_underscored=${host_dashed//-/_}
            enabled_hosts+=("\"$host_dashed\"")
            # ionos cube server
            if grep "$host_underscored" "$tf_main" | grep -q ionoscloud_cube_server; then
                targets+=("-target=ionoscloud_cube_server.${host_underscored}")
                # ionos cube servers can not have volumes
            # ionos cloud server
            elif grep "$host_underscored" "$tf_main" | grep -q ionoscloud_server; then
                targets+=("-target=ionoscloud_server.${host_underscored}")
                # ionos volumes
                volume_name=$(awk -v pat="$host_underscored" '$0 ~ "ionoscloud_volume.*" pat {gsub(/"/,"",$3); print $3; exit}' "$tf_root/volumes.tf")
                [ -n "$volume_name" ] && targets+=("-target=ionoscloud_volume.${volume_name}")
            # hcloud server
            elif grep "$host_underscored" "$tf_main" | grep -q hcloud_server; then
                targets+=("-target=hcloud_server.${host_underscored}")
                # hcloud volumes
                volume_name=$(awk -v pat="$host_underscored" '$0 ~ "hcloud_volume.*" pat {gsub(/"/,"",$3); print $3; exit}' "$tf_root/volumes.tf")
                [ -n "$volume_name" ] && targets+=("-target=hcloud_volume.${volume_name}")
            # proxmox server
            elif grep "$host_underscored" "$tf_main" | grep -q proxmox_server; then
                targets+=("-target=proxmox_server.${host_underscored}")
                # proxmox volumes
                volume_name=$(awk -v pat="$host_underscored" '$0 ~ "proxmox_volume.*" pat {gsub(/"/,"",$3); print $3; exit}' "$tf_root/volumes.tf")
                [ -n "$volume_name" ] && targets+=("-target=proxmox_volume.${volume_name}")
            # no such hosting provider
            else
                cake_log_message error "grep $host_underscored $tf_main did not show any results"
            fi
        done 3< <(echo $LIMIT | sed 's/--limit //g' | tr ',' '\n')
        # parse terraform enabled_servers variable argument
        arg_enabled_servers=(-var=enabled_servers=[$(IFS=,; echo "${enabled_hosts[*]}")])
    fi

    # Run terraform init
    cake_log_message info "terraform init $tf_ghost"
    /usr/local/bin/terraform \
        -chdir="$tf_root" \
        init

    # Run terraform destroy
    if [[ "$TERRAFORM_DESTROY" == "true" ]]; then
        set -x
        /usr/local/bin/terraform  \
            -chdir="$tf_root" \
            destroy \
                -state="$tf_root/terraform.tfstate" \
                "${arg_enabled_servers[@]}" \
                "${targets[@]}"
        set +x 2>&1 >/dev/null
        exit $?
    fi

    # Run terraform apply
    cake_log_message info "terraform apply $tf_ghost"
    set -x
    /usr/local/bin/terraform  \
        -chdir="$tf_root" \
        apply \
            -state="$tf_root/terraform.tfstate" \
            "${arg_enabled_servers[@]}" \
            "${targets[@]}"
    set +x 2>&1 >/dev/null

    # Run terraform apply -refresh-only so we don't get empty {} terraform outout - output
    cake_log_message info "terraform apply -refresh-only $tf_ghost"
    /usr/local/bin/terraform \
        -chdir="$tf_root" \
        apply \
            -refresh-only \
            -input=false \
            -auto-approve \
            -state="$tf_state" \
            "${arg_enabled_servers[@]}"

    # terraform output
    cake_log_message info "terraform output $tf_ghost"
    /usr/local/bin/terraform \
        -chdir="$tf_root" \
        output \
            -state="$tf_state" \
            -json \
    > "$tf_root/output.json"
    [[ "$(cat $tf_root/output.json)" == "{}" ]] && cake_log_message error "TERRAFORM OUTPUT RETURNED EMPTY JSON ({})"

    # Remove old inventory/hosts and parse terraform output json into new inventory/hosts
    cake_log_message info "parse terraform output into inventory/hosts $tf_ghost"
    inventory_path=/home/ansible/playbook/inventory/hosts
    rm -f $inventory_path
    cat $tf_root/output.json | /usr/local/src/parse-terraform-output-to-inventory-hosts.py > $inventory_path
    # Make sure inventory/hosts exists and is non-empty
    if [[ ! -f "$inventory_path" || ! -s "$inventory_path" ]]; then
        cake_log_message error "INVENTORY/HOSTS WAS NOT GENERATED AT $inventory_path"
    fi

}
