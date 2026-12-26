## 1. What is Apache Kafka?

- [Introduction to Apache Kafka](https://kafka.apache.org/documentation/)
- [Youtube - What is Apache Kafka?](https://youtu.be/vHbvbwSEYGo?si=SbouSV-0NZzigsXV)

### Overview

- Apache Kafka is a distributed event streaming platform capable of handling trillions of events a day. It is used for building real-time data pipelines and streaming applications. Kafka is horizontally scalable, fault-tolerant, and fast.

- Kafka allows you to publish, subscribe to, store, and process streams of records in real-time. It is often used in scenarios where data needs to be processed or moved between systems efficiently, such as log aggregation, real-time analytics, or as a backbone for microservices.

### Kafka Architecture

- [Understanding Kafka Architecture](https://kafka.apache.org/10/documentation/streams/architecture)

### Official Website Documentation for Apache Kafka

- [Apache Kafka Documentation](https://kafka.apache.org/documentation/)

### How it fits together

Producers append to partitioned topics; consumer groups read at their own pace.

```mermaid
flowchart LR
  P[Producers] --> T
  subgraph Broker cluster
    T[Topic] --> P0[Partition 0]
    T --> P1[Partition 1]
  end
  P0 --> C1[Consumer 1]
  P1 --> C2[Consumer 2]
  C1 -.- G[Consumer group: offsets]
```

## 2. Prerequisites

- Basic Linux command line skills
- Understanding of distributed systems and event streaming concepts

## 3. Installation

### How to install Apache Kafka?

- [Kafka Quickstart Guide](https://kafka.apache.org/quickstart)

## 4. Basics of Apache Kafka

### Getting Started with Kafka

- [Kafka 101: Getting Started with Kafka](https://kafka.apache.org/quickstart)

### Kafka Basics 👋

- See: [**basic**](./basics/)

## 5. Beyond the Basics

- Partitions, consumer groups and lag: steps 5 and 6 of the [basics](./basics/)
- [Kafka Connect](https://kafka.apache.org/documentation/#connect): move data between Kafka and databases or storage without writing code
- [Kafka Streams](https://kafka.apache.org/documentation/streams/): process events as they arrive
- [Design notes](https://kafka.apache.org/documentation/#design): replication, delivery guarantees and log compaction

## 6. More...

### Kafka cheatsheet

- https://www.redpanda.com/guides/kafka-tutorial-kafka-cheat-sheet

### Recommended Books

- _Kafka: The Definitive Guide_ by Gwen Shapira, Todd Palino, Rajini Sivaram and Krit Petty (O'Reilly).
