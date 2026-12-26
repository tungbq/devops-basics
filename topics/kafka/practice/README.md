# Kafka practice

Create topics, send and read messages, and see how partitions and consumer groups behave.

**You need:** Docker. The broker runs in KRaft mode, without ZooKeeper.

```bash
docker run -d --name kafka apache/kafka:3.9.1
# run any Kafka command line tool inside the broker container
k() { local tool=$1; shift; docker exec -i kafka "/opt/kafka/bin/kafka-$tool.sh" --bootstrap-server localhost:9092 "$@"; }
until k topics --list >/dev/null 2>&1; do sleep 2; done
```

## Exercise 1: Create a topic (beginner)

Create a topic `orders` with three partitions.

<details markdown="1">
<summary>Solution</summary>

```bash
k topics --create --topic orders --partitions 3 --replication-factor 1
```

</details>

**Check:**

```bash
k topics --describe --topic orders | grep 'PartitionCount: 3'
```

## Exercise 2: Produce and consume (beginner)

Send three messages and read them all back.

<details markdown="1">
<summary>Solution</summary>

```bash
printf 'order-1\norder-2\norder-3\n' | k console-producer --topic orders
k console-consumer --topic orders --from-beginning --max-messages 3 --timeout-ms 20000 > received.txt
```

</details>

**Check:**

```bash
test "$(sort received.txt | tr '\n' ' ')" = "order-1 order-2 order-3 "
```

## Exercise 3: Keys keep order (intermediate)

Send several events for two customers. All events of one customer must land in the same partition.

<details markdown="1">
<summary>Solution</summary>

```bash
k topics --create --topic events --partitions 3 --replication-factor 1
printf 'alice:created\nbob:created\nalice:paid\nalice:shipped\nbob:paid\n' |
  k console-producer --topic events --property parse.key=true --property key.separator=:
k console-consumer --topic events --from-beginning --max-messages 5 --timeout-ms 20000 \
  --property print.key=true --property print.partition=true > keyed.txt
cat keyed.txt
```

</details>

**Check:** `alice` appears in one partition only, in the order sent.

```bash
test "$(grep alice keyed.txt | cut -f1 | sort -u | wc -l)" -eq 1
test "$(grep alice keyed.txt | cut -f3 | tr '\n' ' ')" = "created paid shipped "
```

## Exercise 4: Consumer groups remember their place (intermediate)

Read `orders` as group `billing`, then read again. The second read must get nothing old.

<details markdown="1">
<summary>Solution</summary>

```bash
k console-consumer --topic orders --group billing --from-beginning --max-messages 3 --timeout-ms 20000
k console-consumer --topic orders --group billing --timeout-ms 8000 > again.txt 2>/dev/null || true
```

</details>

**Check:** nothing new was read, and the lag is zero.

```bash
test ! -s again.txt
k consumer-groups --describe --group billing | awk '$2=="orders" {lag+=$6} END {exit !(NR>0 && lag==0)}'
```

## Exercise 5: Replay messages (advanced)

A bug means `billing` must process every order again. Rewind the group.

<details markdown="1">
<summary>Solution</summary>

The group must have no running consumers while you reset it.

```bash
k consumer-groups --group billing --topic orders --reset-offsets --to-earliest --execute
k console-consumer --topic orders --group billing --max-messages 3 --timeout-ms 20000 > replay.txt
```

</details>

**Check:**

```bash
test "$(wc -l < replay.txt)" -eq 3
```

## Clean up

```bash
docker rm -f -v kafka
rm -f received.txt keyed.txt again.txt replay.txt
```

## Go further

- [Kafka quickstart](https://kafka.apache.org/quickstart)
- A Compose setup in this repo: [basics/](../basics/)
