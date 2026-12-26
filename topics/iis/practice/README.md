# IIS practice

Host sites with Internet Information Services using PowerShell.

> **Not verified:** IIS runs only on Windows, and our tests run on Linux, so these steps have not been run. If something has changed, please open an issue.

**You need:** a Windows Server or Windows 10/11 machine you can experiment on, and PowerShell **run as administrator** (Windows PowerShell 5.1).

On Windows Server:

```powershell
Install-WindowsFeature -Name Web-Server -IncludeManagementTools
Import-Module WebAdministration
```

On Windows 10/11, use `Enable-WindowsOptionalFeature -Online -FeatureName IIS-WebServerRole, IIS-ManagementScriptingTools -All` instead of the first line.

## Exercise 1: Create a site (beginner)

Serve a page on port 8081.

<details markdown="1">
<summary>Solution</summary>

```powershell
New-Item -ItemType Directory C:\practice\site -Force
Set-Content C:\practice\site\index.html 'hello from IIS'
New-Website -Name practice -Port 8081 -PhysicalPath C:\practice\site
```

</details>

**Check:** `(Invoke-WebRequest -UseBasicParsing http://localhost:8081).Content` shows the text.

## Exercise 2: Dedicated application pool (beginner)

Isolate the site in its own pool.

<details markdown="1">
<summary>Solution</summary>

```powershell
New-WebAppPool -Name practice-pool
Set-ItemProperty IIS:\Sites\practice -Name applicationPool -Value practice-pool
```

</details>

**Check:** `(Get-Item IIS:\Sites\practice).applicationPool` is `practice-pool`.

## Exercise 3: Response header (intermediate)

Add `X-Content-Type-Options: nosniff`.

<details markdown="1">
<summary>Solution</summary>

```powershell
Add-WebConfigurationProperty -PSPath 'IIS:\Sites\practice' -Filter system.webServer/httpProtocol/customHeaders -Name . -Value @{name='X-Content-Type-Options'; value='nosniff'}
```

</details>

**Check:** `(Invoke-WebRequest -UseBasicParsing http://localhost:8081).Headers['X-Content-Type-Options']` is `nosniff`.

## Exercise 4: Read the logs (intermediate)

Find the requests that returned 404.

<details markdown="1">
<summary>Solution</summary>

IIS writes logs with a delay; flush them first.

```powershell
try { Invoke-WebRequest -UseBasicParsing http://localhost:8081/missing } catch {}
netsh http flush logbuffer
Select-String -Path C:\inetpub\logs\LogFiles\*\*.log -Pattern '/missing.* 404 '
```

</details>

**Check:** your request is listed.

## Exercise 5: Stop, start and recycle (advanced)

Recycle the pool without stopping the site.

<details markdown="1">
<summary>Solution</summary>

```powershell
Restart-WebAppPool -Name practice-pool
```

</details>

**Check:** the site still answers.

## Clean up

```powershell
Remove-Website -Name practice
Remove-WebAppPool -Name practice-pool
Remove-Item -Recurse C:\practice
```
