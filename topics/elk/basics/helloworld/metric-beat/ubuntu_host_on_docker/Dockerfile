FROM ubuntu:22.04

RUN apt-get update && apt-get install -y ca-certificates curl gnupg \
    && curl -fsSL https://artifacts.elastic.co/GPG-KEY-elasticsearch | gpg --dearmor -o /usr/share/keyrings/elastic.gpg \
    && echo "deb [signed-by=/usr/share/keyrings/elastic.gpg] https://artifacts.elastic.co/packages/8.x/apt stable main" \
       > /etc/apt/sources.list.d/elastic-8.x.list \
    && apt-get update && apt-get install -y metricbeat \
    && rm -rf /var/lib/apt/lists/*

COPY metricbeat.yml /etc/metricbeat/metricbeat.yml
CMD ["metricbeat", "-e", "--strict.perms=false"]
