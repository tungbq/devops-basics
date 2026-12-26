# Dynatrace practice

Monitor a host, query its logs and alert on a problem.

> **Not verified:** these steps need a Dynatrace environment, so our tests have not run them. If something has changed, please open an issue.

**You need:** a [Dynatrace trial](https://www.dynatrace.com/trial/) and a Linux virtual machine you can delete afterwards.

## Exercise 1: Install OneAgent (beginner)

In your environment, follow the OneAgent deployment wizard and run the generated commands on the machine.

**Check:** the host appears with CPU and memory charts.

## Exercise 2: Observe a service (beginner)

Run a web server on the host and send it traffic.

```bash
sudo apt-get install -y nginx
for i in $(seq 1 200); do curl -s -o /dev/null http://localhost/; done
```

**Check:** the process appears under the host, with request metrics.

## Exercise 3: Query logs with DQL (intermediate)

Count the error logs of the last hour per host, in a notebook.

<details markdown="1">
<summary>Solution</summary>

```text
fetch logs, from: now() - 1h
| filter loglevel == "ERROR"
| summarize count(), by: {host.name}
```

</details>

**Check:** after `logger -p user.err "practice error"` on the host, the count goes up (log monitoring must be enabled).

## Exercise 4: Synthetic monitor (intermediate)

Create a single-URL browser monitor for a public page you own.

**Check:** it reports availability from at least one location.

## Exercise 5: Alert (advanced)

Raise an alert when the host's CPU stays high, then cause it.

```bash
timeout 600 sh -c 'while :; do :; done' &
```

**Check:** a problem opens and names the host.

## Clean up

Delete the virtual machine, the monitor and the alert.

## Go further

### Resources

- https://docs.dynatrace.com/docs

### Practice

- Deploy the OneAgent to monitor host: https://docs.dynatrace.com/docs/discover-dynatrace/platform/oneagent
- Create a single-URL browser monitor: https://docs.dynatrace.com/docs/observe/digital-experience/synthetic-monitoring/browser-monitors/create-a-single-url-browser-monitor
- Create Alerting profile: https://docs.dynatrace.com/docs/analyze-explore-automate/notifications-and-alerting/alerting-profiles
- Send Dynatrace notifications via email: https://docs.dynatrace.com/docs/analyze-explore-automate/notifications-and-alerting/problem-notifications/email-integration
