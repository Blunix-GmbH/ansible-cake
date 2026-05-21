#/usr/bin/env bash
#
# ansible-cake bash completion



# Variables
playbook_base_path="/home/ansible/playbook/"
cake_src_path="/usr/local/src/ansible-cake/"


# Possible arguments
CAKE_ARGUMENTS="
-d
--debug
-f
--function
-h
--help
-i
--inventory
-l
--limit
-lf
--list-functions
-nc
--no-check
-c
--changes
-s
--search
--tags
-t
--verbose
-v
-vv
--very-verbose
"


# Possible helpers
CAKE_HELPERS="
setup
ssh
shell
terraform
terraform-destroy
pwgen
log
roles
status
grep
"



# Define completion function
_cake_completions(){

    # Variables to hold the current word
    COMPREPLY=()
    local word=${COMP_WORDS[COMP_CWORD]}
    local prev=${COMP_WORDS[COMP_CWORD-1]}
    local prev2=${COMP_WORDS[COMP_CWORD-2]}
    local prev3=${COMP_WORDS[COMP_CWORD-3]}

    # Autocompletable cake information
    local cake_functions=$(cat $cake_src_path/functions/ansible.sh /home/ansible/playbook/cake.conf.sh | grep '() {' | sed 's/() {.*//g' | sort)
    local cake_hosts_and_groups=$(cat $playbook_base_path/inventory/hosts | egrep 'nic_wg_mesh_ip|^\[' | cut -d ' ' -f 1 | sed -e 's/\[//g' -e 's/:.*//g' -e 's/\]//g' | sort)
    local cake_hosts_and_groups_and_all=$(echo $cake_hosts_and_groups | sed '$aall')
    local cake_hosts=$(cat $playbook_base_path/inventory/hosts | egrep 'nic_wg_mesh_ip' | cut -d ' ' -f 1 | sort)
    local cake_passwords=$(ls -1 $playbook_base_path/.passage/store/ | sed 's/.age//g' | sort)
    local cake_changelogs=$(find $playbook_base_path/changelog | sed -e 's@changelog/@@g' -e 's@.age^@@g' | sort)


    # cake ssh has a second and third argument
    case "$prev3" in
        ssh)
            COMPREPLY=( $( compgen -W "vpn pub" -- $word ) )
            return 0
        ;;
        terraform)
            COMPREPLY=( $( compgen -W "-l --limit" -- $word ) )
            return 0
        ;;
        terraform-destroy)
            COMPREPLY=( $( compgen -W "-l --limit" -- $word ) )
            return 0
        ;;
    esac
    case "$prev2" in
        ssh)
            COMPREPLY=( $( compgen -W "$cake_ssh_username root" -- $word ) )
            return 0
            ;;
        terraform)
            COMPREPLY=( $( compgen -W "-g --ghost" -- $word ) )
            return 0
            ;;
        shell)
            COMPREPLY=( $( compgen -W "vpn pub" -- $word ) )
            return 0
            ;;
    esac

    # Process arguments
    case "$prev" in

        # No further argument options available or completable
        -d|--debug|-h|--help|-lf|--list-functions|-nc|--no-check|-c|--changes|-g|--ghost|-t|--tags|-v|--verbose|-vv|--very-verbose|grep|setup)
            COMPREPLY=()
            return 0
            ;;

        # Arguments with options

        -f|--function|-s|--search)
            COMPREPLY=( $( compgen -W "$cake_functions" -- $word ) )
            return 0
        ;;

        -i|--inventory)
            COMPREPLY=( $( compgen -W "vpn pub" -- $word ) )
            return 0
            ;;

        -l|--limit)
            COMPREPLY=( $( compgen -W "$cake_hosts_and_groups" -- $word ) )
            return 0
        ;;

        roles)
            COMPREPLY=( $( compgen -W "-u -update -r --remove" -- $word ) )
            return 0
        ;;

        ssh)
            COMPREPLY=( $( compgen -W "$cake_hosts" -- $word ) )
            return 0
        ;;

        shell)
            COMPREPLY=( $( compgen -W "$cake_hosts_and_groups_and_all" -- $word ) )
            return 0
        ;;

        status)
            COMPREPLY=( $( compgen -W "prom borg stat" -- $word ) )
            return 0
        ;;

        log)
            COMPREPLY=( $( compgen -W "$cake_changelogs" -- $word ) )
            return 0
        ;;

        pwgen)
            COMPREPLY=( $( compgen -W "$cake_passwords" -- $word ) )
            return 0
        ;;

    esac

    # Complete zero arguments
    if [[ ${word} == "" ]]; then
        COMPREPLY=($(compgen -W "$CAKE_ARGUMENTS $CAKE_HELPERS" -- $word ) )
        return 0
    # Complete argument starting with a-z
    elif [[ ${word} =~ ^[A-Za-z0-9] ]]; then
        COMPREPLY=($(compgen -W "$CAKE_HELPERS" -- $word ) )
        return 0
    # Complete argument starting with dash
    elif [[ ${word} == -* ]]; then
        COMPREPLY=($(compgen -W "$CAKE_ARGUMENTS" -- $word ) )
        return 0
    fi


}



# Activate completion function
complete -F _cake_completions cake
