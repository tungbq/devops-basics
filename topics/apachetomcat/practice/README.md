# Apache Tomcat practice

Deploy a web application, run Java server pages, read logs and tune the server.

**You need:** Docker and `curl`. Port 18085 must be free.

```bash
mkdir -p /tmp/tomcat-practice/hello/WEB-INF && cd /tmp/tomcat-practice
docker run -d --name tomcat -p 18085:8080 tomcat:11.0-jdk21
until curl -s -o /dev/null http://localhost:18085/; do sleep 2; done
get() { curl -fsS "http://localhost:18085$1"; }
```

## Exercise 1: Deploy a WAR file (beginner)

Package a page as `hello.war` and deploy it.

<details markdown="1">
<summary>Solution</summary>

A WAR file is a zip archive with a fixed layout. Tomcat unpacks anything dropped into `webapps/`.

```bash
echo '<h1>hello from a war</h1>' > hello/index.html
docker cp hello tomcat:/tmp/hello
docker exec tomcat jar -cf /usr/local/tomcat/webapps/hello.war -C /tmp/hello .
sleep 12
```

</details>

**Check:**

```bash
get /hello/ | grep 'hello from a war'
```

## Exercise 2: Run a JSP (beginner)

Add a page that prints the result of `6 * 7`, computed on the server.

<details markdown="1">
<summary>Solution</summary>

```bash
echo 'answer=<%= 6 * 7 %>' > answer.jsp
docker cp answer.jsp tomcat:/usr/local/tomcat/webapps/hello/answer.jsp
```

</details>

**Check:**

```bash
get /hello/answer.jsp | grep 'answer=42'
```

## Exercise 3: Find requests in the access log (intermediate)

Call a page that does not exist and find the `404` in Tomcat's log.

<details markdown="1">
<summary>Solution</summary>

```bash
curl -s -o /dev/null http://localhost:18085/hello/missing
# Tomcat writes the access log a few seconds late
until docker exec tomcat sh -c 'grep "/hello/missing" logs/localhost_access_log.*.txt' > found.log; do sleep 2; done
```

</details>

**Check:**

```bash
grep ' 404 ' found.log
```

## Exercise 4: Pass settings to the JVM (intermediate)

Give Tomcat a 512 MB maximum heap using `CATALINA_OPTS`.

<details markdown="1">
<summary>Solution</summary>

```bash
docker rm -f tomcat
docker run -d --name tomcat -p 18085:8080 -e CATALINA_OPTS='-Xmx512m' tomcat:11.0-jdk21
until curl -s -o /dev/null http://localhost:18085/; do sleep 2; done
```

</details>

**Check:**

```bash
docker exec tomcat sh -c 'cat /proc/1/cmdline | tr "\0" "\n"' | grep -x -- '-Xmx512m'
```

## Exercise 5: Hide the server version (advanced)

Error pages reveal the Tomcat version by default. Turn that off.

<details markdown="1">
<summary>Solution</summary>

```bash
curl -s http://localhost:18085/nope | grep -o 'Apache Tomcat/[0-9.]*'
docker exec tomcat sed -i 's#</Host>#<Valve className="org.apache.catalina.valves.ErrorReportValve" showServerInfo="false" showReport="false"/>\n</Host>#' conf/server.xml
docker restart tomcat
until curl -s -o /dev/null http://localhost:18085/; do sleep 2; done
```

</details>

**Check:**

```bash
! curl -s http://localhost:18085/nope | grep 'Apache Tomcat/'
```

## Clean up

```bash
docker rm -f tomcat
cd /tmp && rm -rf /tmp/tomcat-practice
```

## Go further

- [Tomcat deployment guide](https://tomcat.apache.org/tomcat-11.0-doc/deployer-howto.html)
