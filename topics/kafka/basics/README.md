## Kafka Basics

Run a single Kafka broker with Docker Compose, send messages, read them back, then see how partitions and consumer groups share the work.

### 1. Start Kafka

[docker-compose.yml](./docker-compose.yml) runs the official `apache/kafka` image.

```bash
cd devops-basics/topics/kafka/basics
docker compose up -d
```

Kafka's command line tools are inside the container, in `/opt/kafka/bin`. Give the broker a few seconds to start.

### 2. Create a topic

```bash
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 \
  --create --topic helloworld --partitions 1 --replication-factor 1
```

### 3. Produce messages

```bash
docker exec -it kafka /opt/kafka/bin/kafka-console-producer.sh --bootstrap-server localhost:9092 --topic helloworld
```

Type a message, for example `Hello, Kafka!`, and press Enter. Leave with Ctrl+C.

### 4. Consume messages

```bash
docker exec -it kafka /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 \
  --topic helloworld --from-beginning
```

You see the message you sent. Leave with Ctrl+C.

### 5. Partitions and consumer groups

A topic with three partitions can be read by up to three consumers of one group at the same time.

```bash
docker exec kafka /opt/kafka/bin/kafka-topics.sh --bootstrap-server localhost:9092 \
  --create --topic orders --partitions 3 --replication-factor 1

# messages with the same key always go to the same partition
printf 'alice:order-1\nbob:order-2\nalice:order-3\ncarol:order-4\n' | docker exec -i kafka \
  /opt/kafka/bin/kafka-console-producer.sh --bootstrap-server localhost:9092 --topic orders \
  --property parse.key=true --property key.separator=:

docker exec kafka /opt/kafka/bin/kafka-console-consumer.sh --bootstrap-server localhost:9092 \
  --topic orders --group billing --from-beginning --timeout-ms 10000 \
  --property print.key=true --property print.partition=true
```

Both `alice` orders are in the same partition, in the order they were sent. The consumer stops by itself after 10 seconds without new messages.

### 6. Offsets and lag

Kafka remembers how far each group has read:

```bash
docker exec kafka /opt/kafka/bin/kafka-consumer-groups.sh --bootstrap-server localhost:9092 \
  --describe --group billing
```

`LAG` is 0 because the group read everything. Send more messages, describe the group again and the lag goes up. A second group, for example `--group shipping`, reads all messages again from its own offsets.

### 7. Clean up

```bash
docker compose down
```
