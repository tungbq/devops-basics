# Elasticsearch beyond the basics

Turn plain log lines into searchable fields and decide how long to keep them: an ingest pipeline, an index template, a data stream and a lifecycle policy (ILM).

You need about 2 GB of free memory.

## Start

```bash
cd topics/elk/advanced
docker compose up -d
curl -s 'http://localhost:9200/_cluster/health?wait_for_status=yellow&timeout=60s'
```

If the second command fails, Elasticsearch is still starting. Run it again.

## 1. Lifecycle policy: how long to keep data

[ilm-policy.json](./ilm-policy.json) starts a new index every day (or at 1 GB) and deletes an index 7 days after that.

```bash
curl -s -X PUT http://localhost:9200/_ilm/policy/logs-demo -H 'Content-Type: application/json' -d @ilm-policy.json
```

## 2. Ingest pipeline: parse on the way in

[ingest-pipeline.json](./ingest-pipeline.json) uses a `grok` pattern to split each line. Try it without storing anything:

```bash
curl -s -X PUT http://localhost:9200/_ingest/pipeline/logs-demo -H 'Content-Type: application/json' -d @ingest-pipeline.json

curl -s -X POST 'http://localhost:9200/_ingest/pipeline/logs-demo/_simulate?pretty' -H 'Content-Type: application/json' \
  -d '{"docs":[{"_source":{"message":"10.0.0.11 GET /api/users 200 12"}}]}'
```

## 3. Index template: field types and settings

[index-template.json](./index-template.json) applies the types, the pipeline and the policy to every data stream named `logs-demo-*`.

```bash
curl -s -X PUT http://localhost:9200/_index_template/logs-demo -H 'Content-Type: application/json' -d @index-template.json
```

## 4. Send logs

The first write creates the data stream `logs-demo-app`:

```bash
curl -s -X POST 'http://localhost:9200/logs-demo-app/_bulk?refresh=true' \
  -H 'Content-Type: application/x-ndjson' --data-binary @sample-logs.ndjson
```

## 5. Ask questions

Server errors, slowest first:

```bash
curl -s 'http://localhost:9200/logs-demo-app/_search?q=status:>=500&sort=duration_ms:desc&filter_path=hits.hits._source.message&pretty'
```

Requests and average duration per path:

```bash
curl -s 'http://localhost:9200/logs-demo-app/_search?size=0&filter_path=aggregations&pretty' -H 'Content-Type: application/json' \
  -d '{"aggs":{"paths":{"terms":{"field":"path"},"aggs":{"avg_ms":{"avg":{"field":"duration_ms"}}}}}}'
```

## 6. Watch the lifecycle

```bash
curl -s 'http://localhost:9200/logs-demo-app/_ilm/explain?pretty'
curl -s -X POST http://localhost:9200/logs-demo-app/_rollover
curl -s 'http://localhost:9200/_cat/indices/.ds-logs-demo-*?v'
```

`_rollover` starts a new backing index now instead of waiting a day. Reads still use the one name, `logs-demo-app`.

## Optional: Kibana

```bash
docker compose --profile ui up -d
```

Open http://localhost:5601, create a data view for `logs-demo-*` and explore the logs in Discover.

## Clean up

```bash
docker compose --profile ui down -v
```

## Reference

- [Data streams](https://www.elastic.co/guide/en/elasticsearch/reference/8.19/data-streams.html)
- [Ingest pipelines](https://www.elastic.co/guide/en/elasticsearch/reference/8.19/ingest.html)
- [Index lifecycle management](https://www.elastic.co/guide/en/elasticsearch/reference/8.19/index-lifecycle-management.html)
