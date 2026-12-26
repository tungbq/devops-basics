# MySQL practice

Build a tiny deployment-tracking database and query it the way you would during an incident.

**You need:** Docker. The first start takes about half a minute.

```bash
docker run -d --name practice-mysql -e MYSQL_ROOT_PASSWORD=practice-only -e MYSQL_DATABASE=ops mysql:8.4
sql() { docker exec -i practice-mysql mysql -uroot -ppractice-only -h127.0.0.1 -N -B ops "$@" 2>/dev/null; }
until sql -e 'select 1' >/dev/null; do sleep 2; done
```

`sql -e '...'` runs a query. Type it yourself before opening a solution.

## Exercise 1: Create tables with a relationship (beginner)

Create `services(id, name)` and `deploys(id, service_id, version, status, created_at)`. A deploy must belong to an existing service.

<details markdown="1">
<summary>Solution</summary>

```bash
sql <<'SQL'
CREATE TABLE services (
  id INT AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(50) NOT NULL UNIQUE
);
CREATE TABLE deploys (
  id INT AUTO_INCREMENT PRIMARY KEY,
  service_id INT NOT NULL,
  version VARCHAR(20) NOT NULL,
  status ENUM('ok','failed') NOT NULL,
  created_at DATETIME NOT NULL,
  FOREIGN KEY (service_id) REFERENCES services(id)
);
INSERT INTO services (name) VALUES ('api'), ('web'), ('worker');
INSERT INTO deploys (service_id, version, status, created_at) VALUES
  (1,'1.0','ok','2026-01-01'), (1,'1.1','failed','2026-01-02'), (1,'1.2','ok','2026-01-03'),
  (2,'2.0','ok','2026-01-01'), (2,'2.1','failed','2026-01-04');
SQL
```

</details>

**Check:** a deploy for a missing service is rejected.

```bash
! sql -e "INSERT INTO deploys (service_id,version,status,created_at) VALUES (99,'x','ok',NOW())"
```

## Exercise 2: Failure count per service (beginner)

List every service with its number of failed deploys, including services with none.

<details markdown="1">
<summary>Solution</summary>

```bash
sql -e "SELECT s.name, COALESCE(SUM(d.status = 'failed'), 0)
        FROM services s LEFT JOIN deploys d ON d.service_id = s.id
        GROUP BY s.id ORDER BY s.name" > failures.txt
```

</details>

**Check:**

```bash
test "$(tr '\t\n' ': ' < failures.txt)" = "api:1 web:1 worker:0 "
```

## Exercise 3: What is running now? (intermediate)

Show the latest successful version of each service.

<details markdown="1">
<summary>Solution</summary>

```bash
sql -e "SELECT name, version FROM (
          SELECT s.name, d.version,
                 ROW_NUMBER() OVER (PARTITION BY s.id ORDER BY d.created_at DESC) AS n
          FROM deploys d JOIN services s ON s.id = d.service_id
          WHERE d.status = 'ok') ranked
        WHERE n = 1 ORDER BY name" > current.txt
```

</details>

**Check:**

```bash
test "$(tr '\t\n' ': ' < current.txt)" = "api:1.2 web:2.0 "
```

## Exercise 4: Make a query use an index (intermediate)

`SELECT * FROM deploys WHERE version = '1.2'` scans the table. Fix that and prove it with `EXPLAIN`.

<details markdown="1">
<summary>Solution</summary>

```bash
sql -e "CREATE INDEX idx_deploys_version ON deploys (version)"
sql -e "EXPLAIN SELECT * FROM deploys WHERE version = '1.2'" > plan.txt
```

</details>

**Check:**

```bash
grep -q idx_deploys_version plan.txt
```

## Exercise 5: Back up and restore (advanced)

Dump the database, drop the `deploys` table by "accident", and bring it back.

<details markdown="1">
<summary>Solution</summary>

```bash
docker exec practice-mysql mysqldump -uroot -ppractice-only --single-transaction ops 2>/dev/null > ops.sql
sql -e "DROP TABLE deploys"
sql < ops.sql
```

</details>

**Check:**

```bash
test "$(sql -e 'SELECT COUNT(*) FROM deploys')" -eq 5
```

## Clean up

```bash
docker rm -f -v practice-mysql
rm -f failures.txt current.txt plan.txt ops.sql
```

## Go further

- [W3Schools MySQL exercises](https://www.w3schools.com/mysql/mysql_exercises.asp)
- [w3resource exercises with solutions](https://www.w3resource.com/mysql-exercises/)
- [sql-practice.com](https://www.sql-practice.com/)
