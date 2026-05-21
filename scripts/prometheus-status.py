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
import subprocess
from operator import itemgetter
from os import environ
from sty import fg, bg, ef, rs



# ENV Variables
prometheus_server_user = environ['cake_ssh_username']
ssh_secret_key_path = environ['PASSAGE_IDENTITIES_FILE']
passage_store_path = environ['PASSAGE_STORE_DIR']

# Get users password from passage store
prometheus_server_password_path = passage_store_path + '/humans_' + prometheus_server_user.replace('.', '') + "_pass.age"
prometheus_server_password = subprocess.run(['/usr/bin/age', '--decrypt', '--identity', ssh_secret_key_path, prometheus_server_password_path], check=True, text=True, capture_output=True).stdout.strip()

# Get prometheus server URLs
prometheus_server_host = "monitoring." + environ['company_internal_domain']
prometheus_server_alerts_url = "https://" + prometheus_server_host + "/alertmanager/api/v2/alerts"
prometheus_server_system_priority_url = "https://" + prometheus_server_host + "/prometheus/api/v1/query?query=system_priority"

# Script / print alerts related variables
print_red_priorities = ['1', '2']
print_max_priority = 5



# Get arguments (if any)
limit = None
if sys.argv[1:]:
    limit = sys.argv[1]
else:
    limit = None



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
    system_priorities[system_priority_result['metric']['instance'].split('.')[0]] = int(system_priority_result['value'][1])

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
    instance = i['labels']['instance'].split('.')[0]
    alertname = i['labels']['alertname']
    summary = i['annotations']['summary']
    alert_priority = i['labels']['priority'].replace('P', '')
    system_priority_instance = system_priorities.get(instance, 5)

    # Limit output to given instances
    if limit is not None and not instance in limit:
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

    host_prio = row[0]
    alert_prio = row[1]

    # host or alert prio is higher than specified
    if int(host_prio) > print_max_priority or int(alert_prio) > print_max_priority:
        continue
    # host and alert prio is 1
    elif host_prio == str(1) and alert_prio == str(1):
        colors = ef.blink + bg.red
    # alert prio is as specified
    elif alert_prio in print_red_priorities:
        colors = fg.red
    else:
        colors = bg.rs + fg.rs + ef.rs

    print(colors + host_prio + "/", end='')
    print(''.join(alert_prio.ljust(3)), end='')
    print(''.join(row[2].ljust(30)), end='')
    print(''.join(row[3].ljust(40)), end='')
    print(''.join(row[4].ljust(30)), end='')
    print(''.join(" ".rjust(0)) + bg.rs + fg.rs + ef.rs)
