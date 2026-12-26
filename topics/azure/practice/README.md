# Azure practice

Use the Azure CLI for Blob, Queue and access tokens against [Azurite](https://learn.microsoft.com/en-us/azure/storage/common/storage-use-azurite), the local Storage emulator. No account, no cost.

**You need:** Docker.

```bash
mkdir -p /tmp/azure-practice && cd /tmp/azure-practice
chmod 777 .
docker network create azure-practice
# a throwaway account and key that exist only in this emulator
KEY=$(printf 'local-practice-only' | base64)
docker run -d --name azurite --network azure-practice -e AZURITE_ACCOUNTS="practice:$KEY" \
  mcr.microsoft.com/azure-storage/azurite azurite --blobHost 0.0.0.0 --queueHost 0.0.0.0 --skipApiVersionCheck --disableProductStyleUrl
CONN="DefaultEndpointsProtocol=http;AccountName=practice;AccountKey=$KEY;BlobEndpoint=http://azurite:10000/practice;QueueEndpoint=http://azurite:10001/practice;"
az() {
  docker run --rm --network azure-practice -v "$PWD:/work" -w /work \
    -e AZURE_STORAGE_CONNECTION_STRING="$CONN" mcr.microsoft.com/azure-cli az "$@"
}
sleep 3
```

## Exercise 1: Upload a blob (beginner)

Create the container `reports` and upload a file.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'quarterly numbers' > report.txt
az storage container create --name reports -o none
az storage blob upload --container-name reports --file report.txt --name 2026/report.txt -o none
```

</details>

**Check:**

```bash
az storage blob list --container-name reports --query '[].name' -o tsv | grep -x '2026/report.txt'
```

## Exercise 2: Metadata (beginner)

Mark the blob as owned by the `finance` team.

<details markdown="1">
<summary>Solution</summary>

```bash
az storage blob metadata update --container-name reports --name 2026/report.txt --metadata owner=finance -o none
```

</details>

**Check:**

```bash
az storage blob metadata show --container-name reports --name 2026/report.txt --query owner -o tsv | grep -x finance
```

## Exercise 3: Share with a short-lived link (intermediate)

Create a read-only SAS URL that expires in one hour.

<details markdown="1">
<summary>Solution</summary>

```bash
expiry=$(date -u -d '+1 hour' +%Y-%m-%dT%H:%MZ)
url=$(az storage blob generate-sas --container-name reports --name 2026/report.txt \
  --permissions r --expiry "$expiry" --full-uri -o tsv)
docker run --rm --network azure-practice curlimages/curl -fsS "$url" > downloaded.txt
```

</details>

**Check:** the link works, and the same address without the token does not.

```bash
grep 'quarterly numbers' downloaded.txt
! docker run --rm --network azure-practice curlimages/curl -fsS "${url%%\?*}" 2>/dev/null
```

## Exercise 4: Queue a message (intermediate)

Send a job to a queue and take it off again.

<details markdown="1">
<summary>Solution</summary>

```bash
az storage queue create --name jobs -o none
az storage message put --queue-name jobs --content 'resize image 42' -o none
az storage message get --queue-name jobs --query '[0].content' -o tsv > job.txt
```

</details>

**Check:**

```bash
grep -x 'resize image 42' job.txt
```

## Exercise 5: Protect against concurrent writes (advanced)

Two processes update the same blob. Make the one holding stale data fail.

<details markdown="1">
<summary>Solution</summary>

Remember the ETag, and only write if it still matches.

```bash
etag=$(az storage blob show --container-name reports --name 2026/report.txt --query properties.etag -o tsv)
echo 'first writer' > a.txt
az storage blob upload --container-name reports --name 2026/report.txt --file a.txt --if-match "$etag" --overwrite -o none
echo 'second writer' > b.txt
az storage blob upload --container-name reports --name 2026/report.txt --file b.txt --if-match "$etag" --overwrite -o none 2>/dev/null \
  && echo 'unexpected' || echo 'stale write rejected'
```

</details>

**Check:**

```bash
az storage blob download --container-name reports --name 2026/report.txt --file final.txt -o none
grep -x 'first writer' final.txt
```

## Clean up

```bash
docker run --rm -v /tmp/azure-practice:/w alpine sh -c 'rm -rf /w/*'
docker rm -f -v azurite
docker network rm azure-practice
cd /tmp && rm -rf /tmp/azure-practice
```

## Go further

### Common resources

- Microsoft Learn AZ-104 Labs: https://microsoftlearning.github.io/AZ-104-MicrosoftAzureAdministrator/
- AzureHub: https://github.com/TheDevOpsHub/AzureHub
- Stand up an Azure sandbox environment for accelerating your projects in an hour: https://github.com/Azure-Samples/azuresandbox
### By Services

#### Azure Front Door

- Create FrontDoor: https://learn.microsoft.com/en-us/azure/frontdoor/create-front-door-portal?tabs=quick
- Add Custom Domain: https://learn.microsoft.com/en-us/azure/frontdoor/standard-premium/how-to-add-custom-domain
- Use Azure Front Door with Azure Storage Blobs: https://learn.microsoft.com/en-us/azure/frontdoor/scenario-storage-blobs

#### Azure Static Web Apps

- Build your first static site with Azure Static Web Apps: https://learn.microsoft.com/en-us/azure/static-web-apps/getting-started?tabs=react

#### Azure App Service

- Getting started with Azure App Service: https://learn.microsoft.com/en-us/azure/app-service/getting-started?pivots=stack-net
- Build a Tomcat web app with Azure App Service on Linux and MySQL: https://learn.microsoft.com/en-us/azure/app-service/tutorial-java-tomcat-mysql-app?tabs=copilot&pivots=azure-portal
- Java to Azure migration: https://learn.microsoft.com/en-us/azure/developer/java/migration/

#### Azure SQL Database

- Create a single database - Azure SQL Database: https://learn.microsoft.com/en-us/azure/azure-sql/database/single-database-create-quickstart?view=azuresql&tabs=azure-portal

#### Azure Kubernetes Service (AKS)

- Quickstart - Deploy an Azure Kubernetes Service (AKS) cluster using Azure portal: https://learn.microsoft.com/en-us/azure/aks/learn/quick-kubernetes-deploy-portal?tabs=azure-cli
