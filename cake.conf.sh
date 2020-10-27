## ansible-cake custom function file


utils_terraform() {
    tmux new-session -d -s terraform
    tmux send -t terraform.0 'cd terraform/utilities/prod/frankfurt && /usr/local/bin/terraform init && /usr/local/bin/terraform apply -auto-approve; read -p "Press ENTER to exit"; exit' ENTER
    tmux split-window -t terraform
    tmux send -t terraform.1 'cd terraform/utilities/prod/karlsruhe && /usr/local/bin/terraform init && /usr/local/bin/terraform apply -auto-approve; read -p "Press ENTER to exit"; exit' ENTER
    tmux attach -t terraform
}
utils_terraform_destroy() {
    tmux new-session -d -s utilities_terraform 'cd terraform/utilities/prod/frankfurt && /usr/local/bin/terraform init && /usr/local/bin/terraform destroy; read -p "Press ENTER to exit"'
    tmux split-window 'cd terraform/utilities/prod/karlsruhe && /usr/local/bin/terraform init && /usr/local/bin/terraform destroy; read -p "Press ENTER to exit"'
    tmux attach && rm -v /tmp/ansible-profitbricks.cache
}
