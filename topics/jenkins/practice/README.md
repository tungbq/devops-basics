# Jenkins practice

Write declarative pipelines: stages, parameters, parallel steps, failure handling and credentials.

**You need:** Docker and `curl`. Port 18086 must be free. The first start installs plugins and takes a few minutes.

```bash
mkdir -p /tmp/jenkins-practice && cd /tmp/jenkins-practice
# no login, reachable from this machine only: fine for practice, never for real use
docker run -d --name jenkins -p 127.0.0.1:18086:8080 -e JAVA_OPTS=-Djenkins.install.runSetupWizard=false jenkins/jenkins:lts-jdk21
docker exec jenkins jenkins-plugin-cli --plugins workflow-aggregator pipeline-model-definition credentials-binding plain-credentials >/dev/null
docker restart jenkins >/dev/null
until curl -fsS http://localhost:18086/api/json >/dev/null 2>&1; do sleep 3; done
docker exec jenkins curl -fsS -o /tmp/cli.jar http://localhost:8080/jnlpJars/jenkins-cli.jar
cli() { docker exec -i jenkins java -jar /tmp/cli.jar -s http://localhost:8080/ -http "$@"; }
# create or update a pipeline job from <name>.Jenkinsfile, run it and print the log
run() {
  local job=$1; shift
  { printf '<flow-definition><definition class="org.jenkinsci.plugins.workflow.cps.CpsFlowDefinition"><script>'
    sed 's/&/\&amp;/g; s/</\&lt;/g; s/>/\&gt;/g' "$job.Jenkinsfile"
    printf '</script><sandbox>true</sandbox></definition></flow-definition>'; } > job.xml
  if cli get-job "$job" >/dev/null 2>&1; then cli update-job "$job" < job.xml; else cli create-job "$job" < job.xml; fi
  cli build "$job" -s -v "$@"
}
```

The web UI is at <http://localhost:18086>.

## Exercise 1: Stages (beginner)

Write a pipeline with `Build` and `Test` stages.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > hello.Jenkinsfile <<'GROOVY'
pipeline {
  agent any
  stages {
    stage('Build') { steps { sh 'echo compiled > app.txt' } }
    stage('Test')  { steps { sh 'grep compiled app.txt' } }
  }
}
GROOVY
run hello | tee hello.log
```

</details>

**Check:**

```bash
grep 'Finished: SUCCESS' hello.log
```

## Exercise 2: Parameters (beginner)

Let the caller choose the environment, `dev` or `prod`.

<details markdown="1">
<summary>Solution</summary>

Jenkins learns the parameters from the first run, so run it once before passing `-p`.

```bash
cat > params.Jenkinsfile <<'GROOVY'
pipeline {
  agent any
  parameters { choice(name: 'ENVIRONMENT', choices: ['dev', 'prod'], description: 'Where to deploy') }
  stages {
    stage('Deploy') { steps { echo "deploying to ${params.ENVIRONMENT}" } }
  }
}
GROOVY
run params >/dev/null
cli build params -s -v -p ENVIRONMENT=prod | tee params.log   # trigger only: do not redefine the job
```

</details>

**Check:**

```bash
grep 'deploying to prod' params.log
```

## Exercise 3: Parallel tests (intermediate)

Run unit tests and lint at the same time.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > parallel.Jenkinsfile <<'GROOVY'
pipeline {
  agent any
  stages {
    stage('Checks') {
      parallel {
        stage('Unit') { steps { sh 'sleep 3; echo unit passed' } }
        stage('Lint') { steps { sh 'sleep 3; echo lint passed' } }
      }
    }
  }
}
GROOVY
run parallel | tee parallel.log
```

</details>

**Check:**

```bash
grep 'unit passed' parallel.log && grep 'lint passed' parallel.log
```

## Exercise 4: React to failure (intermediate)

When a stage fails, run a notification step, and always clean up.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > failing.Jenkinsfile <<'GROOVY'
pipeline {
  agent any
  stages {
    stage('Test') { steps { sh 'exit 1' } }
  }
  post {
    failure { echo 'notify: tests failed' }
    always  { echo 'cleanup done' }
  }
}
GROOVY
run failing > failing.log || true
```

</details>

**Check:**

```bash
grep 'notify: tests failed' failing.log && grep 'cleanup done' failing.log && grep 'Finished: FAILURE' failing.log
```

## Exercise 5: Use a credential safely (advanced)

Read a secret from the Jenkins credentials store and keep it out of the log.

<details markdown="1">
<summary>Solution</summary>

Create the credential, then bind it with `credentials()`. Jenkins masks the value in the log.

```bash
cli groovy = <<'GROOVY'
import com.cloudbees.plugins.credentials.CredentialsScope
import com.cloudbees.plugins.credentials.SystemCredentialsProvider
import com.cloudbees.plugins.credentials.domains.Domain
import org.jenkinsci.plugins.plaincredentials.impl.StringCredentialsImpl
import hudson.util.Secret
SystemCredentialsProvider.instance.store.addCredentials(Domain.global(),
  new StringCredentialsImpl(CredentialsScope.GLOBAL, 'api-token', 'practice', Secret.fromString('not-a-real-token')))
GROOVY
cat > secret.Jenkinsfile <<'GROOVY'
pipeline {
  agent any
  environment { TOKEN = credentials('api-token') }
  stages {
    stage('Use') { steps { sh 'echo token is $TOKEN; test -n "$TOKEN"' } }
  }
}
GROOVY
run secret | tee secret.log
```

</details>

**Check:**

```bash
grep 'token is \*\*\*\*' secret.log && ! grep 'not-a-real-token' secret.log
```

## Clean up

```bash
docker rm -f -v jenkins
cd /tmp && rm -rf /tmp/jenkins-practice
```

## Go further

- Pipelines in this repo: [basics/](../basics/)
- [Pipeline examples](https://www.jenkins.io/doc/pipeline/examples/) and [more on GitHub](https://github.com/jenkinsci/pipeline-examples)
- [Deploy to Azure App Service from Jenkins](https://learn.microsoft.com/en-us/azure/developer/jenkins/deploy-to-azure-app-service-using-azure-cli), with a [sample app](https://github.com/azure-devops/javawebappsample)

## Next: repair something broken

Try the break-and-fix labs: [a build that never starts](../../../labs/jenkins-build-stuck-in-queue/README.md).
