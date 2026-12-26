# ELK practice

Index logs, search them, clean them with a pipeline and ship a file automatically.

**You need:** Docker with at least 4 GB of memory, and `curl`. Port 19200 must be free. Security is off: practice only.

```bash
mkdir -p /tmp/elk-practice/logs && cd /tmp/elk-practice
chmod 755 . logs
docker network create elk-practice
docker run -d --name es --network elk-practice -p 127.0.0.1:19200:9200 \
  -e discovery.type=single-node -e xpack.security.enabled=false -e ES_JAVA_OPTS='-Xms1g -Xmx1g' \
  docker.elastic.co/elasticsearch/elasticsearch:8.19.0
es() { curl -fsS -H 'Content-Type: application/json' "http://localhost:19200/$1" "${@:2}"; }
until es _cluster/health >/dev/null 2>&1; do sleep 3; done
```

## Exercise 1: Index a document (beginner)

Store one log event in an index called `app-logs`.

<details markdown="1">
<summary>Solution</summary>

```bash
es 'app-logs/_doc?refresh=true' -d '{"level":"ERROR","service":"api","message":"database timeout","ms":5000}'
```

</details>

**Check:**

```bash
es app-logs/_count | grep '"count":1'
```

## Exercise 2: Bulk load and search (beginner)

Load several events and count the errors of the `api` service.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > bulk.ndjson <<'JSON'
{"index":{}}
{"level":"INFO","service":"api","message":"request ok","ms":20}
{"index":{}}
{"level":"ERROR","service":"api","message":"upstream refused","ms":30}
{"index":{}}
{"level":"ERROR","service":"web","message":"render failed","ms":80}
JSON
es 'app-logs/_bulk?refresh=true' --data-binary @bulk.ndjson >/dev/null
es app-logs/_count -d '{"query":{"bool":{"filter":[{"term":{"level.keyword":"ERROR"}},{"term":{"service.keyword":"api"}}]}}}' > errors.json
```

</details>

**Check:**

```bash
grep '"count":2' errors.json
```

## Exercise 3: Aggregate (intermediate)

Find the average response time per service.

<details markdown="1">
<summary>Solution</summary>

```bash
es app-logs/_search -d '{"size":0,"aggs":{"services":{"terms":{"field":"service.keyword"},"aggs":{"avg_ms":{"avg":{"field":"ms"}}}}}}' > avg.json
cat avg.json
```

</details>

**Check:** `web` has one request of 80 ms.

```bash
grep '"key":"web","doc_count":1,"avg_ms":{"value":80.0}' avg.json
```

## Exercise 4: Parse text with an ingest pipeline (intermediate)

Turn the line `GET /health 200 3` into the fields `method`, `path`, `status` and `ms`.

<details markdown="1">
<summary>Solution</summary>

```bash
es _ingest/pipeline/access -X PUT -d '{"processors":[{"dissect":{"field":"message","pattern":"%{method} %{path} %{status} %{ms}"}},{"convert":{"field":"status","type":"integer"}},{"convert":{"field":"ms","type":"integer"}}]}'
es 'access/_doc?pipeline=access&refresh=true' -d '{"message":"GET /health 200 3"}'
```

</details>

**Check:**

```bash
es access/_search | grep '"status":200'
```

## Exercise 5: Ship a log file with Filebeat (advanced)

Have Filebeat watch `logs/app.log` and send each line through your pipeline.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > filebeat.yml <<'YAML'
filebeat.inputs:
  - type: filestream
    id: app
    paths: [/logs/app.log]
    prospector.scanner.fingerprint.enabled: false
    file_identity.native: ~
output.elasticsearch:
  hosts: ["http://es:9200"]
  pipeline: access
setup.ilm.enabled: false
setup.template.enabled: false
YAML
chmod 644 filebeat.yml
printf 'GET /orders 500 120\nPOST /orders 201 45\n' > logs/app.log
docker run -d --name filebeat --network elk-practice -v "$PWD/filebeat.yml:/usr/share/filebeat/filebeat.yml:ro" \
  -v "$PWD/logs:/logs:ro" docker.elastic.co/beats/filebeat:8.19.0 --strict.perms=false
```

</details>

**Check:** both lines arrive, parsed.

```bash
until es 'filebeat-*/_count' 2>/dev/null | grep '"count":2'; do sleep 3; done
es 'filebeat-*/_search?q=status:500' | grep '"path":"/orders"'
```

To explore visually, run Kibana and open <http://localhost:15601>:

```bash
docker run -d --name kibana --network elk-practice -p 127.0.0.1:15601:5601 \
  -e ELASTICSEARCH_HOSTS=http://es:9200 docker.elastic.co/kibana/kibana:8.19.0
```

## Clean up

```bash
docker rm -f -v es filebeat kibana
docker network rm elk-practice
cd /tmp && rm -rf /tmp/elk-practice
```

## Go further

- Examples in this repo: [advanced/](https://github.com/tungbq/devops-basics/tree/main/topics/elk/advanced)
- [Elasticsearch documentation](https://www.elastic.co/docs)
