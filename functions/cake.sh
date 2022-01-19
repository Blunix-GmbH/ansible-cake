# print use
usage() {
    echo "
$cake_prompt is a script for executing collections of BASH functions containing ansible-playbook commands


## AVAILABLE ARGUMENTS ##

cake [-h|--help]                          Print this help page

cake [-lf|--list-functions]               List all cake functions
cake [-s|--search string]                 Search all cake functions names for the given string
cake [-f|--function function_name]        Execute a given cake function

cake [-i|--inventory inventory_name]      Use the specified inventory (normally pub or vpn, default: vpn)
cake [-l|--limit target,target]           Limit ansible commands to a specific host, group or list hosts and groups
cake [-t|--tags tag,tag]                  Limit ansible roles to only execute tasks matching the given tags

cake [-nc|--no-check]                     Disable ansible check mode (always on by default)

cake [-v|--verbose]                       Verbose output
cake [-vv|--very-verbose]                 Very verbose output
cake [-d|--debug]                         Debug output

cake setup                                Run initial setup steps when using cake the first time

cake ssh <host-string> [user] [vpn/pub]   SSH to a host matching <host-string> in inventory/hosts
                                          Default user: root, default connection: vpn
cake pwgen <name>                         Generate a random password and save it in pass as <name>
cake log [grep-string]                    Browse and view changelog files. Use [grep-string] to limit logfile names matching it


## ANSIBLE / TERRAFORM EXAMPLES ##

# List all available functions
cake -lf

# Search for a specific function
cake -s nginx

# Run the function \"debug_ping\"
cake -f debug_ping
cake -f 'debug ping'

# Run the function \"provisioning_accept_ssh\" with the inventory \"inventory/pub.yml\"
cake -f provisioning_accept_ssh -i pub

# Run a function and use --limit, --tags and --verbose
cake -l cus_www_prod_web --tags apt,config -v -f www_prod_web_apache2

# Run a function with WITHOUT --check, where the console output is tee'd to a changelog file
cake -f 'util prod' -nc


## CAKE TOOLS RELATED EXAMPLES ##

# Before using cake the first time
cake setup

# SSH to a specific host
cake ssh git-1 git pub

# Start a firefox browser with all of the utility stack WebUIs
browser

# Start a ncurses GnuPG management tool
gpg-tui

# Generate a secure password named www_prod_apache2_htpasswd
cake pwgen www_prod_apache2_htpasswd

# View changelog files
cake log

# Grep changelog files for a specific string
cake log letsencrypt
"
}



# First run check
cake_check_first_run() {
    if [[ "$git_username" == "EDITME" ]]; then
        echo "$cake_prompt This seems to be the first time you run cake. Please run \`cake setup\` first, aborting!"
        exit 1
    fi

}


# list available functions
list_functions() {
    echo "$cake_prompt Listing functions in \"$cake_script_path/functions/ansible.sh\":"
    cat $cake_script_path/functions/ansible.sh | grep '()' | grep -v cat | grep -v 'run()' | grep -v 'tmux()' | awk '{print $1}' | sed 's/()//g'
    echo -e "\n$cake_prompt Listing functions in \"$playbook_dir/cake.conf.sh\":"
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
            echo "$cake_prompt ${blue_color}FUNCTION${clear_color} $FUNCTION $INVENTORY $CHECK $LIMIT $TAGS $VERBOSE"
            # print function content to screen
            declare -fp $FUNCTION
            read -n 1 -p "$cake_prompt ${blue_color}EXEC${clear_color} $FUNCTION $INVENTORY $CHECK $LIMIT $TAGS $VERBOSE | [ENTER]run [anykey]end: " ask_run_function
        fi
        # evaluate user input
        if [[ "$ask_run_function" != "" ]]; then
            echo
            break
        elif [[ "$ask_run_function" == "" ]]; then
            # log output if check is disabled
            if [[ "$CHECK" == "" ]]; then
                changelog_file=${changelog_dir}/${current_time}_${cake_username}_${FUNCTION}.log
                echo "$cake_prompt ${green_color}INFO${clear_color} saving output to changelog file: $changelog_file"
                # Ensure git hooks are present
                cp -f /home/ansible/playbook/.githooks/{pre-commit,post-pull} /home/ansible/playbook/.git/hooks/
                mkdir -p $changelog_dir
                exec &> >(tee -a "$changelog_file")
            fi
            # run the function
            export ANSIBLE_FORCE_COLOR=1
            export PY_COLORS=1
            echo
            $FUNCTION # $INVENTORY $CHECK $LIMIT $TAGS $VERBOSE
            # evaluate function results
            function_exit_code=$?
            if [[ "$function_exit_code" == "0" ]]; then
                result_color=$green_color
            else
                result_color=$red_color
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
    echo "$cake_prompt Waiting for all other tmux panes to close"
    while [[ "$(tmux list-panes | wc -l)" -gt 1 ]]; do
        sleep 0.5
    done
    echo "$cake_prompt All other tmux panes have closed, proceeding"
}



# Helper functions
cake_ssh() {
    ssh_host=$2
    ssh_user=${3:-$cake_ssh_username}
    ssh_connection_keyword=${4:-vpn}
    # Check if no arguments
    if test -z $ssh_host; then
        echo "$cake_prompt: Usage: cake ssh <host> <connection_type> <user>"
        return 1
    fi
    # Check if host exists
    if ! grep $ssh_host inventory/hosts >/dev/null 2>&1; then
        echo "$cake_prompt ERROR: host \"$ssh_host\" is not defined in inventory/hosts, aborting!"
    fi
    # Check connection option
    if [[ "$ssh_connection_keyword" == "vpn" ]]; then
        ssh_connection_name=nic_wg_mesh_ip
    elif [[ "$ssh_connection_keyword" == "pub" ]]; then
        ssh_connection_name=nic_pub_ip
    else
        echo "$cake_prompt ERROR: unknown connection option: \"ssh_connection_keyword\". Possible connection options: vpn, pub"
        return 1
    fi
    # Check if user is defined
    if [ -z "$ssh_user" ]; then
        ssh_user=root
    fi
    # Find IP
    ssh_ip=$(grep $ssh_host inventory/hosts | grep $ssh_connection_name | tr ' ' '\n' | grep $ssh_connection_name | cut -d '=' -f 2)
    # Connect
    echo "$cake_prompt Executing: ssh ${ssh_user}@${ssh_ip}"
    ssh ${ssh_user}@${ssh_ip}
}

cake_pwgen() {
    if test -z $2; then
        echo "$cake_prompt ERROR: Please specify the pass password name, aborting!"
        exit 1
    elif test -f /home/ansible/playbook/.pass/password-store/$2.gpg; then
        echo "$cake_prompt ERROR: pass password file $2 already exists, aborting!"
        exit 1
    fi
    random_pw_length=$(( ( RANDOM % 32 ) + 32 ))
    pwgen -sy --remove-chars=\"\'\` $random_pw_length 1 | pass insert -e $2
    echo pass show $2
    pass show $2
}

cake_log() {
    log_grep_string=$2
    (cd /home/ansible/playbook/changelog/ && find * -type f | grep "$log_grep_string")
    echo
    changelog_file_to_view=
    until test -f "/home/ansible/playbook/changelog/$changelog_file_to_view"; do
        read -p "File to view: " changelog_file_to_view
        test -f "/home/ansible/playbook/changelog/$changelog_file_to_view" || echo "File not found, try again"
    done
    less --raw-control-chars /home/ansible/playbook/changelog/$changelog_file_to_view
}

cake_setup() {
    test -f /home/ansible/playbook/.env.user || cp -v /home/ansible/playbook/.env.user.example /home/ansible/playbook/.env.user
    nano /home/ansible/playbook/.env.user
    source /home/ansible/playbook/ansible-cake/functions/ansible.sh
    gpg_import_public_keys
    .git/hooks/post-pull
}
