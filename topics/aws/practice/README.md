# AWS practice

Learn the AWS CLI for S3, DynamoDB, SQS and IAM against [Moto](https://github.com/getmoto/moto), a local AWS mock. No account, no cost.

**You need:** Docker. A mock accepts some things real AWS would refuse, so confirm anything important on a real account.

```bash
mkdir -p /tmp/aws-practice && cd /tmp/aws-practice
chmod 755 .
docker network create aws-practice
docker run -d --name moto --network aws-practice motoserver/moto
aws() {
  docker run --rm -i --network aws-practice -v "$PWD:/aws" \
    -e AWS_ACCESS_KEY_ID=test -e AWS_SECRET_ACCESS_KEY=test -e AWS_DEFAULT_REGION=us-east-1 \
    amazon/aws-cli --endpoint-url http://moto:5000 "$@"
}
until aws s3 ls >/dev/null 2>&1; do sleep 2; done
```

## Exercise 1: Store a file in S3 (beginner)

Create the bucket `practice-reports` and upload a file.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'quarterly numbers' > report.txt
aws s3 mb s3://practice-reports
aws s3 cp report.txt s3://practice-reports/2026/report.txt
```

</details>

**Check:**

```bash
aws s3 ls s3://practice-reports/2026/ | grep report.txt
```

## Exercise 2: Recover an overwritten object (beginner)

Turn on versioning, overwrite the file, then get the first version back.

<details markdown="1">
<summary>Solution</summary>

```bash
aws s3api put-bucket-versioning --bucket practice-reports --versioning-configuration Status=Enabled
echo 'good' | aws s3 cp - s3://practice-reports/config.txt
echo 'broken' | aws s3 cp - s3://practice-reports/config.txt
old=$(aws s3api list-object-versions --bucket practice-reports --prefix config.txt \
  --query 'Versions[?IsLatest==`false`].VersionId | [0]' --output text)
aws s3api get-object --bucket practice-reports --key config.txt --version-id "$old" restored.txt >/dev/null
```

</details>

**Check:**

```bash
grep -x good restored.txt
```

## Exercise 3: A DynamoDB table (intermediate)

Create `deployments` keyed by service and time, add two rows, and fetch the latest one for `api`.

<details markdown="1">
<summary>Solution</summary>

```bash
aws dynamodb create-table --table-name deployments --billing-mode PAY_PER_REQUEST \
  --attribute-definitions AttributeName=service,AttributeType=S AttributeName=at,AttributeType=S \
  --key-schema AttributeName=service,KeyType=HASH AttributeName=at,KeyType=RANGE >/dev/null
for v in '2026-01-01 1.0' '2026-02-01 1.1'; do
  set -- $v
  aws dynamodb put-item --table-name deployments --item "{\"service\":{\"S\":\"api\"},\"at\":{\"S\":\"$1\"},\"version\":{\"S\":\"$2\"}}"
done
aws dynamodb query --table-name deployments --key-condition-expression 'service = :s' \
  --expression-attribute-values '{":s":{"S":"api"}}' --no-scan-index-forward --limit 1 \
  --query 'Items[0].version.S' --output text > latest.txt
```

</details>

**Check:**

```bash
grep -x 1.1 latest.txt
```

## Exercise 4: A queue with a dead-letter queue (intermediate)

Messages that fail twice must move to a second queue.

<details markdown="1">
<summary>Solution</summary>

```bash
dlq=$(aws sqs create-queue --queue-name jobs-failed --query QueueUrl --output text)
arn=$(aws sqs get-queue-attributes --queue-url "$dlq" --attribute-names QueueArn --query Attributes.QueueArn --output text)
jobs=$(aws sqs create-queue --queue-name jobs --query QueueUrl --output text \
  --attributes "{\"VisibilityTimeout\":\"1\",\"RedrivePolicy\":\"{\\\"deadLetterTargetArn\\\":\\\"$arn\\\",\\\"maxReceiveCount\\\":\\\"2\\\"}\"}")
aws sqs send-message --queue-url "$jobs" --message-body 'bad job' >/dev/null
# receive without deleting, as a crashing worker would
for i in 1 2 3; do aws sqs receive-message --queue-url "$jobs" >/dev/null; sleep 2; done
```

</details>

**Check:**

```bash
aws sqs receive-message --queue-url "$dlq" | grep 'bad job'
```

## Exercise 5: A least-privilege policy (advanced)

Create a policy that only allows reading objects under `2026/`.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > policy.json <<'JSON'
{
  "Version": "2012-10-17",
  "Statement": [
    { "Effect": "Allow", "Action": "s3:GetObject", "Resource": "arn:aws:s3:::practice-reports/2026/*" }
  ]
}
JSON
aws iam create-policy --policy-name read-2026-reports --policy-document file://policy.json >/dev/null
```

</details>

**Check:** no wildcard actions.

```bash
aws iam list-policies --scope Local | grep read-2026-reports
! grep -E '"(s3:)?\*"' policy.json
```

## Clean up

```bash
docker rm -f -v moto
docker network rm aws-practice
cd /tmp && rm -rf /tmp/aws-practice
```

## Go further

### Resources

- Official documenation: https://docs.aws.amazon.com/
- Get to know the AWS Cloud: https://aws.amazon.com/getting-started/?ref=docs_gateway

### By Services

#### EC2

- Get started with Amazon EC2: https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/EC2_GetStarted.

#### S3

- Getting started with Amazon S3: https://docs.aws.amazon.com/AmazonS3/latest/userguide/GetStartedWithS3.html

#### VPC

- Create a VPC: https://docs.aws.amazon.com/vpc/latest/userguide/create-vpc.html

#### CloudFront

- Use an Amazon CloudFront distribution to serve a static website: https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/getting-started-cloudfront-overview.html

#### RDS

- Getting started with Amazon Relational Database Service: https://docs.aws.amazon.com/AmazonRDS/latest/gettingstartedguide/what-is-rds.html

#### DB

- Creating and connecting to an Aurora MySQL DB cluster: https://docs.aws.amazon.com/AmazonRDS/latest/AuroraUserGuide/CHAP_GettingStartedAurora.CreatingConnecting.Aurora.html

### By design

- Host a Static Website: https://aws.amazon.com/getting-started/hands-on/host-static-website/?ref=gsrchandson
- Build a Basic Web Application: https://aws.amazon.com/getting-started/hands-on/host-static-website/?ref=gsrchandson
