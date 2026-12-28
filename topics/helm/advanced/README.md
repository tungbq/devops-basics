# Helm beyond the basics

Install Jenkins from a public chart with your own values, and look inside a chart of your own.

| Example | What it shows |
|---|---|
| [hands-on/deploy-jenkins](./hands-on/deploy-jenkins/) | Deploying Jenkins from a public chart with your own values |
| [tungleo-chart](https://github.com/tungbq/devops-basics/tree/main/topics/helm/advanced/tungleo-chart) | A chart of your own, as created by `helm create` |

```bash
# See what a chart would create, without a cluster
helm template demo topics/helm/advanced/tungleo-chart
```

New to Helm? Start with the [basics](../basics/).
