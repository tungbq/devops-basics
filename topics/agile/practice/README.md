# Agile practice

Work with a team's sprint data: velocity, cycle time, work in progress and forecasting.

**You need:** Python 3.10 or newer.

```bash
mkdir -p /tmp/agile-practice && cd /tmp/agile-practice
cat > items.csv <<'CSV'
id,points,sprint,started,finished
A,3,1,1,3
B,5,1,1,8
C,2,1,4,5
D,8,2,11,20
E,3,2,11,13
F,5,2,12,19
G,2,3,21,22
H,5,3,21,27
I,3,3,23,26
J,8,4,31,
CSV
```

`started` and `finished` are day numbers. An empty `finished` means the item is still open.

## Exercise 1: Velocity (beginner)

What is the average number of points finished per sprint, over sprints 1 to 3?

<details markdown="1">
<summary>Solution</summary>

```bash
python3 -c '
import csv
done = [r for r in csv.DictReader(open("items.csv")) if r["finished"]]
print(round(sum(int(r["points"]) for r in done) / 3, 1))
' > velocity.txt
```

</details>

**Check:**

```bash
grep -x 12.0 velocity.txt
```

## Exercise 2: Cycle time (beginner)

Find the median number of days from start to finish.

<details markdown="1">
<summary>Solution</summary>

The median is less distorted by one stuck item than the average.

```bash
python3 -c '
import csv, statistics
print(statistics.median(int(r["finished"]) - int(r["started"]) for r in csv.DictReader(open("items.csv")) if r["finished"]))
' > cycle.txt
```

</details>

**Check:**

```bash
grep -x 3 cycle.txt
```

## Exercise 3: Work in progress (intermediate)

On which day were the most items open at the same time, and how many?

<details markdown="1">
<summary>Solution</summary>

```bash
python3 -c '
import csv
rows = list(csv.DictReader(open("items.csv")))
def open_on(day):
    return sum(int(r["started"]) <= day <= int(r["finished"] or 99) for r in rows)
day = max(range(1, 32), key=open_on)
print(day, open_on(day))
' > wip.txt
```

</details>

**Check:**

```bash
grep -x '12 3' wip.txt
```

## Exercise 4: Forecast (intermediate)

48 points remain. How many sprints will it take at best, typical and worst velocity?

<details markdown="1">
<summary>Solution</summary>

Give a range, not a single date.

```bash
python3 -c '
import csv, math, collections
per = collections.Counter()
for r in csv.DictReader(open("items.csv")):
    if r["finished"]: per[r["sprint"]] += int(r["points"])
v = sorted(per.values())
print(*(math.ceil(48 / x) for x in (v[-1], sum(v) / len(v), v[0])))
' > forecast.txt
```

</details>

**Check:**

```bash
grep -x '3 4 5' forecast.txt
```

## Exercise 5: Write a definition of done (advanced)

Write a checklist your team could apply to any item. It must cover review, tests, deployment and monitoring.

<details markdown="1">
<summary>Solution</summary>

```bash
cat > definition-of-done.md <<'MD'
- [ ] Code review approved by another person
- [ ] Automated tests pass, including a test for the change
- [ ] Deployed to production through the pipeline
- [ ] Monitoring shows the change working, and an alert exists for its failure
- [ ] Documentation and runbook updated
MD
```

</details>

**Check:**

```bash
for word in review test deploy monitor; do grep -qi "$word" definition-of-done.md; done
```

## Clean up

```bash
cd /tmp && rm -rf /tmp/agile-practice
```

## Go further

- [The Scrum Guide](https://scrumguides.org/)
- [The Kanban Guide](https://kanbanguides.org/)
