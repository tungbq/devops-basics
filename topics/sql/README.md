## 1. What is MySQL

### Overview

- MySQL is an open-source relational database. Data lives in tables with a fixed structure, and you read and change it with SQL.

### How it fits together

Clients send SQL; the server plans it and uses indexes to reach the data.

```mermaid
flowchart LR
  A[App or client] --> C[Connection] --> P[Parser and optimiser] --> E[Storage engine]
  E --> I[(Indexes)]
  E --> T[(Tables)]
  E --> B[Binary log] --> R[(Replica and backups)]
```

### Official website documentation of MySQL

- Visit https://dev.mysql.com/doc/

## 2. Installation

### How to install MySQL?

- https://dev.mysql.com/doc/mysql-installation-excerpt/5.7/en/

## 3. Basics of MySQL

### Getting started with MySQL

- https://dev.mysql.com/doc/mysql-getting-started/en/

### MySQL Helloword ⭐

- Visit [mysql-basics](./basics/README.md)

## 4. Beyond the Basics

### Exploring Advanced Examples

- Checkout [mysql-advanced](./mysql-advanced.md)

## 5. More

### CS50x SQL

- [CS50x 2023 - Lecture 7 - SQL](https://www.youtube.com/live/zrCLRC3Ci1c?si=yCsB6cSRY5FqyOXd)

### Recommended Books

- _Learning SQL_ by Alan Beaulieu (O'Reilly).
- _High Performance MySQL_ by Silvia Botros and Jeremy Tinley (O'Reilly).
