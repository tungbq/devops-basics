# Snyk API & Web (DAST) practice

Scan a running web application for vulnerabilities.

> **Not verified:** these steps need a Snyk API & Web (formerly Probely) account, so our tests have not run them. If something has changed, please open an issue.

> **Only scan applications you own or have written permission to test.** A scanner sends attack traffic.

**You need:** an account, and a deliberately vulnerable app of your own that the scanner can reach, for example [OWASP Juice Shop](https://owasp.org/www-project-juice-shop/) on a server you control. Take it down when you finish.

## Exercise 1: Add and verify a target (beginner)

Register your application's URL and prove that you own it.

**Check:** the target shows as verified.

## Exercise 2: Run a first scan (beginner)

Start with the lightest scan profile.

**Check:** the scan finishes and lists findings by severity.

## Exercise 3: Triage (intermediate)

Pick the most severe finding. Reproduce it from the evidence given, then decide: fix, accept or false positive.

**Check:** you can explain the request that triggers it and its impact.

## Exercise 4: Scan behind a login (intermediate)

Configure authentication so the scanner reaches signed-in pages. Use a test account created for this.

**Check:** the crawled URLs include pages that need a login.

## Exercise 5: Automate (advanced)

Schedule a recurring scan, or start one from your pipeline with the [API](https://developers.probely.com/), keeping the API key in a secret store.

**Check:** a scan starts without anyone clicking, and the pipeline fails on a high severity finding.

## Clean up

Delete the target in the web app and shut down the vulnerable application.

## Go further

Explore the practice content from https://help.probely.com/en/, some highlight items:

- How to configure and scan an API: https://help.probely.com/en/articles/4647855-how-to-configure-and-scan-an-api
- How to integrate Snyk API & Web with Azure DevOps: https://help.probely.com/en/articles/8538544-how-to-integrate-snyk-api-web-with-azure-devops
- How to interpret target scan results: https://help.probely.com/en/articles/6843262-how-to-interpret-target-scan-results
