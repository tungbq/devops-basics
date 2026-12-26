# Metricbeat on an Ubuntu "host" in Docker

A plain Ubuntu container with Metricbeat installed from Elastic's package repository, the way you would install it on a server. It reports CPU, memory, network, disk and filesystem metrics.

Start Elasticsearch first, for example with the [docker-compose installation](https://github.com/tungbq/devops-basics/tree/main/topics/elk/basics/helloworld/installation/docker-compose).

```bash
docker build -t metricbeat-ubuntu .

docker run -d --name metricbeat-ubuntu --network host metricbeat-ubuntu \
  metricbeat -e --strict.perms=false \
  -E output.elasticsearch.username=elastic \
  -E output.elasticsearch.password=changeme
```

Use the password of your own installation. `--network host` lets the container reach Elasticsearch at `localhost:9200`, as set in [metricbeat.yml](./metricbeat.yml).

Check it:

```bash
docker exec metricbeat-ubuntu metricbeat test config
docker exec metricbeat-ubuntu metricbeat test output \
  -E output.elasticsearch.username=elastic -E output.elasticsearch.password=changeme
docker logs -f metricbeat-ubuntu
```

Then look for the `metricbeat-*` data in Kibana.

Clean up:

```bash
docker rm -f metricbeat-ubuntu
```
