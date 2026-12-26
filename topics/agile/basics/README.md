# Agile basics: run your first sprint

Templates you can copy, for a small team or a personal project.

## 1. Write a user story

```text
As a <type of user>
I want <something>
so that <benefit>.

Acceptance criteria
- Given <a starting situation>, when <an action>, then <a visible result>.
```

Example:

```text
As an on-call engineer
I want an alert when a service is down
so that I can act before users report it.

Acceptance criteria
- Given the service stops, when 1 minute passes, then the team channel gets an alert.
- Given the service is back, then the alert is marked resolved.
```

## 2. Agree when work may start and when it is done

| Ready to start | Done |
|---|---|
| The goal is clear | Acceptance criteria pass |
| Acceptance criteria are written | Reviewed and merged |
| Small enough for one sprint | Tests pass in CI |
| No unresolved dependency | Deployed, and documented if needed |

## 3. Set up a board

`Backlog` → `To do` → `In progress` → `Review` → `Done`

Limit work in progress, for example at most 2 items per person in `In progress` and `Review` together. Finish before starting something new.

## 4. Run a two-week sprint

| Event | When | Question it answers |
|---|---|---|
| Sprint planning | Day 1 | What is the goal, and which items serve it? |
| Daily Scrum (15 minutes) | Every day | Are we on track for the goal? What blocks us? |
| Sprint review | Last day | What did we finish, and what do users think? |
| Retrospective | Last day | What will we do differently next sprint? |

## 5. Retrospective in three questions

1. What went well?
2. What got in the way?
3. Which **one** improvement do we try next, and who owns it?

## Next

- Measure your sprints with the [practice page](../practice/): velocity, cycle time and forecasting.
- Read the [Scrum Guide](https://scrumguides.org/scrum-guide.html).
