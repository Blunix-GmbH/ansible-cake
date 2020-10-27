# print use
usage() {
    echo "
$cake_prompt is a script for executing collections of BASH functions containing ansible-playbook commands

$0 [-h|--help]
$0 [-l|--list-functions]
$0 [-s|--search] 'function search keyword'
$0 [-i|--inventory inventory_filename] [-l|--limit group_or_hosts] [-t|--tags list_of_tags] [-nc|--no-check] -f|--function function_name [-v|--verbose]

Examples:

    List all available functions
    $ $0 -l

    Search for a specific function
    $ $0 -s 'utils'

    Run a function
    $ $0 -f 'debug ping'

    Run a function with the inventory \"inventory/public.yml\"
    $ $0 -i public -f 'provisioning accept ssh'

    Run a function and use limit, tags and verbose
    $ $0 --limit cus_www_prod_web --tags config -v -f www prod web apache

    Run a function with --check disabled, where the console output is tee'd to a changelog file
    $ $0 -f 'utils prod' -nc
"
}



# list available functions
list_functions() {
    echo "$cake_prompt Listing functions in \"$cake_script_path/functions/ansible.sh\":"
    cat $cake_script_path/functions/ansible.sh | grep '()' | grep -v cat | grep -v 'run()' | grep -v 'tmux()' | awk '{print $1}' | sed 's/()//g'
    echo -e "\n$cake_prompt Listing functions in \"$cake_script_path/cake.conf.sh\":"
    cat $cake_script_path/cake.conf.sh | grep '()' | grep -v cat | grep -v 'run()' | grep -v 'tmux()' | awk '{print $1}' | sed 's/()//g'
}

# keyword search for a function
search_function() {
    pattern=$1
    pattern="$(sed 's/[ -.]/_/g' <<< ${pattern})"
    list_functions | egrep "Searching for|$pattern"
}



# run a function
execute() {
    if [[ "$CHECK" == "" ]]; then
        mkdir -p $changelog_dir
        echo "$cake_prompt saving output to changelog file \"$changelog_file"\"r
        exec &> >(tee -a "$changelog_file")
    fi
    ask_run_function="False"
    repeat_function="False"
    # print function content to screen
    declare -fp $FUNCTION
    while true; do
        [[ "$repeat_function" != "r" ]] && read -n 1 -p "$cake_prompt EXEC $FUNCTION $CHECK $LIMIT $TAGS $VERBOSE | [ENTER]run [anykey]end: " ask_run_function; echo
        if [[ "$ask_run_function" != "" ]]; then
            break
        elif [[ "$ask_run_function" == "" ]]; then
            $FUNCTION $CHECK $LIMIT $TAGS $VERBOSE
            function_exit_code=$?
            if [[ "$function_exit_code" == "0" ]]; then
                result_color=$'\e[92m'
            else
                result_color=$'\e[91m'
            fi
            clear_color=$'\e[0m';
            echo; read -n 1 -p "$cake_prompt ${result_color}EXIT $function_exit_code${clear_color} | $FUNCTION $CHECK $LIMIT $TAGS $VERBOSE | [r]run again [anykey]proceed: " repeat_function; echo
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
    echo $0 $run_args
    /bin/bash -c "$0 $run_args"
}

# run a function defined in another function by spawning a new instance of cake in a new tmux winodw
run_tmux() {
    run_function=$1
    tmux_args=$(echo $original_args | sed "s/-f $FUNCTION_RAW/-f $run_function/g")
    echo $0 $tmux_args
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
