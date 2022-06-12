cake_status_ressources() {
    grep nic_pub_ip inventory/hosts | tr ' ' '\n' | grep nic_pub_ip | cut -d '=' -f 2 | while read cake_status_ressource_host; do
        
    done
}



cake_status_monitoring() {
    
}
