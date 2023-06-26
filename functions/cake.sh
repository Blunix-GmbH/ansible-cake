# print usage
usage() {
    echo -e "
$cake_prompt is a script for executing collections of BASH functions containing ansible-playbook or related commands.


$(tput setaf 2)## AVAILABLE ARGUMENTS ##$(tput sgr0)

cake [-h|--help]                          $(tput setaf 7)Print this help page$(tput sgr0)

cake [-lf|--list-functions]               $(tput setaf 7)List all cake functions$(tput sgr0)
cake [-s|--search string]                 $(tput setaf 7)Search all cake functions names for the given string$(tput sgr0)
cake [-f|--function function_name]        $(tput setaf 7)Execute a given cake function$(tput sgr0)

cake [-i|--inventory inventory_name]      $(tput setaf 7)Use the specified inventory (normally pub or vpn, default: vpn)$(tput sgr0)
cake [-l|--limit target,target]           $(tput setaf 7)Limit ansible commands to a specific host, group or list hosts and groups$(tput sgr0)
cake [-t|--tags tag,tag]                  $(tput setaf 7)Limit ansible roles to only execute tasks matching the given tags$(tput sgr0)

cake [-nc|--no-check]                     $(tput setaf 7)Disable ansible check mode (always on by default)$(tput sgr0)
cake [-c|--changes]                       $(tput setaf 7)Display only changed tasks / hosts$(tput sgr0)

cake [-v|--verbose]                       $(tput setaf 7)Verbose output$(tput sgr0)
cake [-vv|--very-verbose]                 $(tput setaf 7)Very verbose output$(tput sgr0)
cake [-d|--debug]                         $(tput setaf 7)Debug output$(tput sgr0)

cake setup                                $(tput setaf 7)Run initial setup steps when using cake the first time$(tput sgr0)

cake ssh <host-string> [user] [vpn/pub]   $(tput setaf 7)SSH to a host matching <host-string> in inventory/hosts$(tput sgr0)
                                          $(tput setaf 7)Default user: root, default connection: vpn$(tput sgr0)
cake shell <host-or-group-string> [vpn/pub] \"[command]\" $(tput setaf 7)Run a command on a single or group of hosts matching <host-or-group-string> in inventory/hosts$(tput sgr0)
cake pwgen <name>                         $(tput setaf 7)Generate a random password and save it in pass as <name>$(tput sgr0)
cake log [grep-string]                    $(tput setaf 7)Browse and view changelog files. Use [grep-string] to limit logfile names matching it$(tput sgr0)
cake roles [-u|-r]                        $(tput setaf 7)ansible-galaxy update roles (-u to update /usr/local/src/requirements.yml, -r to remove .imported_roles)$(tput sgr0)
cake status [prom,borg,stat] [hosts]      $(tput setaf 7)Shows prometheus alerts, borg backups and ressource usage of all or, if specified, only given hosts (only complete inventory_hostname works)$(tput sgr0)
cake grep [grep-string]                   $(tput setaf 7)recursively greps a string below inventory/, plays/, terraform/ and cake.conf.sh$(tput sgr0)



$(tput setaf 2)## ANSIBLE / TERRAFORM EXAMPLES ##$(tput sgr0)

$(tput setaf 7)# List all available functions$(tput sgr0)
cake -lf

$(tput setaf 7)# Search for a specific function$(tput sgr0)
cake -s nginx

$(tput setaf 7)# Run the function \"debug_ping\"$(tput sgr0)
cake -f debug_ping

$(tput setaf 7)# Run the function \"provisioning_accept_ssh\" with the inventory \"inventory/pub.yml\"$(tput sgr0)
cake -f provisioning_accept_ssh -i pub

$(tput setaf 7)# Run a function and use --limit, --tags and --verbose$(tput sgr0)
cake -f cus_www_prod_web -l cus_www_prod_web --tags apt,config -v

$(tput setaf 7)# Run the function \"baseline_shorewall\" using --limit and only show changes$(tput sgr0)
cake -f www_prod_web_apache2 -l cus_www_prod_web -c

$(tput setaf 7)# Run a function with WITHOUT --check, where the console output is tee'd to a changelog file$(tput sgr0)
cake -f 'util prod' -nc


$(tput setaf 2)## CAKE TOOLS RELATED EXAMPLES ##$(tput sgr0)

$(tput setaf 7)# Before using cake the first time$(tput sgr0)
cake setup

$(tput setaf 7)# SSH to a specific host$(tput sgr0)
cake ssh git-1 git pub

$(tput setaf 7)# Restart shorewall on a group of hosts$(tput sgr0)
cake shell cus_www_prod vpn \"shorewall restart\"

$(tput setaf 7)# Generate a secure password named www_prod_apache2_htpasswd$(tput sgr0)
cake pwgen www_prod_apache2_htpasswd

$(tput setaf 7)# View changelog files$(tput sgr0)
cake log

$(tput setaf 7)# Grep changelog files for a specific string$(tput sgr0)
cake log letsencrypt

$(tput setaf 7)# ansible-galaxy update roles$(tput sgr0)
cake roles

$(tput setaf 7)# Show monitoring alerts and backups but not ressource usage of only selected instances$(tput sgr0)
cake status \"back prom\" \"cus-util-prod-backup-1,cus-tool-prod-sentry-1\"

$(tput setaf 7)# grep -r a string in the playbook files$(tput sgr0)
cake grep \"some string\"


$(tput setaf 2)## ADDITIONAL TOOLS ##$(tput sgr0)

$(tput setaf 7)# Start a firefox browser with all of the utility stack WebUIs$(tput sgr0)
browser

$(tput setaf 7)# Start a ncurses GnuPG management tool$(tput sgr0)
gpg-tui


$(tput setaf 2)## TMUX TIPPS ##$(tput sgr0)

CRTL b + c      $(tput setaf 7)Create a new window (workspace)$(tput sgr0)
CRTL b + ,      $(tput setaf 7)Rename current window$(tput sgr0)
CRTL b + 0..9   $(tput setaf 7)Switch to window 0 (default) up to 9$(tput sgr0)
CRTL b + w      $(tput setaf 7)Choose window from list$(tput sgr0)

CRTL b + %      $(tput setaf 7)Split screen vertically$(tput sgr0)
CRTL b + \"      $(tput setaf 7)Split screen horizontally$(tput sgr0)
Resize split    $(tput setaf 7)Drag split screen borders with mouse to resize$(tput sgr0)

Copy Paste      $(tput setaf 7)Keep SHIFT pressed while selecting text or left / right clicking$(tput sgr0)
"
}


# First run check
cake_check_first_run() {
    if [[ "$git_username" == "EDITME" ]]; then
        cake_log_message error "This seems to be the first time you run cake. Please run \`cake setup\` first, aborting!"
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
            [[ "$CHANGES" == "True" ]] && export ANSIBLE_DISPLAY_OK_HOSTS=False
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
                # Generate a list of gpg2 public keys to encrypt the logfiles for
                recipients=$(cat /home/ansible/playbook/.pass/password-store/.gpg-id | tr '\n' ' ')
                gpg_argument_recipients=$(cat /home/ansible/playbook/.pass/password-store/.gpg-id | sed 's/^/--recipient /g' | tr '\n' ' ')
                cake_log_message info "Encrypting changelog ${changelog_dirtime}/${changelog_log_name}"
                gpg2 $gpg_argument_recipients --encrypt --armor $changelog_file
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
    gpg_import_public_keys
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
    ssh_ip=$(grep $ssh_host /home/ansible/playbook/inventory/hosts | grep $ssh_connection_name | tr ' ' '\n' | grep $ssh_connection_name | cut -d '=' -f 2)
    # Connect
    cake_log_message info "Executing: ssh ${ssh_user}@${ssh_ip}"
    ssh ${ssh_user}@${ssh_ip}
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
        cake_log_message error "Please specify the pass password name, aborting!"
        exit 1
    elif test -f /home/ansible/playbook/.pass/password-store/$2.gpg; then
        cake_log_message error "pass password file $2 already exists, aborting!"
        exit 1
    fi
    random_pw_length=$(( ( RANDOM % 32 ) + 32 ))
    pwgen -sy --remove-chars=\"\'\` $random_pw_length 1 | pass insert -e $2
    echo pass show $2
    pass show $2
}

cake_log() {
    log_grep_string=$2
    (cd /home/ansible/playbook/changelog/ && find * -type f | grep -v "\.asc$" | grep "$log_grep_string" | sed 's/.log$//g' | sort)
    echo
    changelog_file_to_view=
    until test -f "/home/ansible/playbook/changelog/${changelog_file_to_view}.log"; do
        read -p "File to view: " changelog_file_to_view
        test -f "/home/ansible/playbook/changelog/${changelog_file_to_view}.log" || echo "File not found, try again"
    done
    less --raw-control-chars /home/ansible/playbook/changelog/${changelog_file_to_view}.log
}

cake_roles() {
    roles_arguments=$@
    if [[ "$roles_arguments" =~ "-r" ]]; then
        cake_log_message info "Removing /usr/local/src/ansible-roles/*"
        rm -rf /usr/local/src/ansible-roles/*
    fi
    if [[ "$roles_arguments" =~ "-u" ]]; then
        cake_log_message info "Downloading /usr/local/src/ansible-requirements.yml"
        sudo wget -O /usr/local/src/ansible-requirements.yml https://git.blunix.com/ansible-playbooks/requirements.yml/-/raw/master/requirements.yml
    fi
    cake_log_message info "Running ansible-galaxy install"
    ansible-galaxy install --ignore-errors -r /usr/local/src/ansible-requirements.yml
    test -f /home/ansible/playbook/requirements.yml && ansible-galaxy install --ignore-errors -r /home/ansible/playbook/requirements.yml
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
