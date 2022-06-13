#!/usr/bin/env python3
#
# Call prometheus-alertmanager APIs for alerts


# Imports
import gnupg
import json
import requests
import re
import time
import sys
from operator import itemgetter
from os import environ
from sty import fg, bg, ef, rs



# Get arguments (if any)
limit = sys.argv[1:]

# Get users username
prometheus_server_user = environ['cake_ssh_username']

# Get users password from password store
gnupg_directory = "/home/ansible/.gnupg"
gpg = gnupg.GPG(gnupghome=gnupg_directory)
gpg_humans_pass_file_path = "/home/ansible/playbook/.pass/password-store/humans_" + prometheus_server_user.replace('.', '') + "_pass.gpg"
gpg_humans_pass_file = open(gpg_humans_pass_file_path, "rb")
prometheus_server_password = str(gpg.decrypt_file(gpg_humans_pass_file)).strip()
gpg_humans_pass_file.close()

# Get prometheus server URLs
prometheus_server_host = "monitoring." + environ['company_internal_domain']
prometheus_server_alerts_url = "https://" + prometheus_server_host + "/alertmanager/api/v2/alerts"
prometheus_server_system_priority_url = "https://" + prometheus_server_host + "/prometheus/api/v1/query?query=system_priority"



# start session
try:
    session = requests.Session()
except:
    print('ERROR unable to establish session')
    e = sys.exc_info()[0]
    write_to_page( "<p>Error: %s</p>" % e )
    sys.exit(1)
#session.config['keep_alive'] = False

# auth
try:
    session.auth = (prometheus_server_user, prometheus_server_password)
    auth = session.post(prometheus_server_alerts_url)
    response = session.get(prometheus_server_alerts_url).json()
    system_priority_response = session.get(prometheus_server_system_priority_url).json()
except:
    print('ERROR authentication failure')
    e = sys.exc_info()[0]
    write_to_page( "<p>Error: %s</p>" % e )
    sys.exit(1)

# Create dict with system priorities
# TODO can't prometheus send this metric with the check results somehow..
system_priorities = {}
for system_priority_result in system_priority_response['data']['result']:
    system_priorities[system_priority_result['metric']['instance'].replace(':10999', '')] = int(system_priority_result['value'][1])

# print response results
all_alerts = []
for i in response:

    # Skip alerts not assigned to instances, example: i = {'alertname': 'DeadMansSwitch', 'priority': 'P1'}
    if not i['labels'].get('instance', False):
        continue
    # Skip silenced
    elif i['status']['silencedBy'] != []:
        continue

    # Assign variables
    instance = i['labels']['instance'].replace(':10999', '')
    alertname = i['labels']['alertname']
    summary = i['annotations']['summary']
    alert_priority = i['labels']['priority'].replace('P', '')
    system_priority_instance = system_priorities.get(instance, 5)
    #msg = (alert_priority.replace('P', '') + "/" + str(system_priority_instance) + " " + instance + "\t" + alertname + ":\t" + summary)

    # Limit output to given instances
    if limit and not instance in limit:
        continue

    # Append to all alerts
    alert = []
    alert.append(str(system_priority_instance))
    alert.append(str(alert_priority))
    alert.append(alertname)
    alert.append(instance)
    alert.append(summary)
    all_alerts.append(alert)



# Print index
print ("HOST PRIO / ALERT PRIO   |   ALERT NAME   |   HOSTNAME   |   ALERT SUMMARY")

# Sort alerts
sorted_alerts = sorted(all_alerts, key=itemgetter(1, 0, 2, 3, 4))

# print alerts
for row in sorted_alerts:

    # host or alert prio is higher than 3
    if int(row[0]) > 3 or int(row[1]) > 3:
        continue
    # host and alert prio is 1
    elif row[0] == str(1) and row[1] == str(1):
        colors = ef.blink + bg.red
    # alert prio is 1 or 2
    elif row[1] in ['1', '2']:
        colors = fg.red
    else:
        colors = bg.rs + fg.rs + ef.rs

    print(colors + row[0] + "/", end='')
    print(''.join(row[1].ljust(3)), end='')
    print(''.join(row[2].ljust(30)), end='')
    print(''.join(row[3].ljust(40)), end='')
    print(''.join(row[4].ljust(30)), end='')
    print(''.join(" ".rjust(0)) + bg.rs + fg.rs + ef.rs)

