# Groovy practice

The Groovy you need to read and write Jenkins pipelines.

**You need:** Docker. Groovy runs from its official image.

```bash
mkdir -p /tmp/groovy-practice && cd /tmp/groovy-practice
chmod 755 .
run() { docker run --rm -v "$PWD:/work:ro" -w /work groovy:4.0-jdk21 groovy "$1"; }
```

## Exercise 1: Strings and lists (beginner)

Print `deploy api` and `deploy web` from a list.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > one.groovy <<'GROOVY'
def services = ['api', 'web']
services.each { println "deploy ${it}" }
GROOVY
run one.groovy > one.txt
```

</details>

**Check:**

```bash
grep -x 'deploy api' one.txt && grep -x 'deploy web' one.txt
```

## Exercise 2: Maps and filtering (beginner)

From a map of service to replica count, print the names with fewer than two replicas.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > two.groovy <<'GROOVY'
def replicas = [api: 3, web: 1, worker: 0]
println replicas.findAll { name, count -> count < 2 }.keySet().join(',')
GROOVY
run two.groovy > two.txt
```

</details>

**Check:**

```bash
grep -x 'web,worker' two.txt
```

## Exercise 3: Closures (intermediate)

Write `retry(times) { ... }`, the pattern behind many pipeline steps.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > three.groovy <<'GROOVY'
def retry(int times, Closure action) {
    for (attempt in 1..times) {
        try {
            return action(attempt)
        } catch (Exception e) {
            println "attempt ${attempt} failed: ${e.message}"
        }
    }
    throw new IllegalStateException('gave up')
}

println retry(5) { n -> if (n < 3) throw new IOException('not ready'); "ok on ${n}" }
GROOVY
run three.groovy > three.txt
```

</details>

**Check:**

```bash
grep -x 'ok on 3' three.txt
```

## Exercise 4: Parse JSON (intermediate)

Read a JSON list of deployments and print the failed versions.

<details markdown="1">
<summary>Solution</summary>

```bash
echo '[{"version":"1.0","ok":true},{"version":"1.1","ok":false}]' > deploys.json
cat > four.groovy <<'GROOVY'
import groovy.json.JsonSlurper
def deploys = new JsonSlurper().parse(new File('deploys.json'))
deploys.findAll { !it.ok }.each { println it.version }
GROOVY
run four.groovy > four.txt
```

</details>

**Check:**

```bash
test "$(cat four.txt)" = 1.1
```

## Exercise 5: A tiny DSL (advanced)

Make `pipeline { stage('x') { ... } }` work, to see that Jenkins syntax is just Groovy.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > five.groovy <<'GROOVY'
def stage(String name, Closure body) {
    println "[${name}]"
    body()
}
def pipeline(Closure body) {
    println 'start'
    body()
    println 'end'
}

pipeline {
    stage('Compile') { println 'compiling' }
    stage('Test') { println 'testing' }
}
GROOVY
run five.groovy > five.txt
```

</details>

**Check:**

```bash
test "$(tr '\n' ' ' < five.txt)" = "start [Compile] compiling [Test] testing end "
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/groovy-practice
```

## Go further

- [Groovy language documentation](https://groovy-lang.org/documentation.html)
- [Jenkins pipeline syntax](https://www.jenkins.io/doc/book/pipeline/syntax/)
