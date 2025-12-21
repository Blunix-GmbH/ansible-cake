#!/bin/bash
#
# Setup ansible-roles inside ansible-cake docker container

set -e -x



github_organization=Blunix-GmbH
git_repo_prefix=ansible-role-
roles_dir=/usr/local/src/ansible-roles


role_repositories=$(curl -s "https://api.github.com/orgs/$github_organization/repos?per_page=100" | jq -r '.[] | select(.name | startswith("'$git_repo_prefix'")) | .name')

for role_repository in $role_repositories; do

    echo "PROCESS $role_repository"
    role_repository=$(echo $role_repository | sed 's/ansible-role-/role-/g')
    git_repo_tags=$(git ls-remote --tags --refs "https://github.com/$github_organization/$role_repository.git" \
                    | awk '{print $2}' | sed 's|refs/tags/||')

    for git_repo_tag in $git_repo_tags; do
        echo "PROCESSING $role_repository:$git_repo_tag"
        [[ $git_repo_tag == 11.* || $git_repo_tag == 1.* || $git_repo_tag == 0.* ]] && continue
        test -d "$roles_dir/blunix_${role_repository}_${git_repo_tag}" && continue
        git -c advice.detachedHead=false clone --quiet --branch "$git_repo_tag" \
            "https://github.com/$github_organization/$role_repository.git" \
            "$roles_dir/blunix_${role_repository}_${git_repo_tag}"
    done
    test -d "$roles_dir/blunix_${role_repository}_main" && continue
    main_branch=main
    git ls-remote --heads "https://github.com/$github_organization/$role_repository.git" main >/dev/null 2>&1 || main_branch=master
    echo "PROCESSING $role_repository:$main_branch"
    git -c advice.detachedHead=false clone --quiet --branch "$main_branch" \
        "https://github.com/$github_organization/$role_repository.git" \
        "$roles_dir/blunix_${role_repository}_main"

done
