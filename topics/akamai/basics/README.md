# Akamai basics: your first EdgeWorker

An [EdgeWorker](https://techdocs.akamai.com/edgeworkers/docs) is a small JavaScript program that runs on Akamai's edge servers.

| File | Role |
|---|---|
| [main.js](./edgeworker-helloworld/main.js) | The event handlers |
| [bundle.json](./edgeworker-helloworld/bundle.json) | Version and description of the code bundle |
| [test.mjs](./edgeworker-helloworld/test.mjs) | A local check of the handlers with stand-in objects |

## 1. Test locally (no account needed)

```bash
cd topics/akamai/basics/edgeworker-helloworld
node test.mjs
```

This checks your logic only. It does not emulate the Akamai runtime.

## 2. Deploy (needs an Akamai contract with EdgeWorkers)

Install the [Akamai CLI](https://github.com/akamai/cli) and its [EdgeWorkers package](https://github.com/akamai/cli-edgeworkers), and set up API credentials in `~/.edgerc`. Keep that file out of Git.

```bash
akamai install edgeworkers

# the bundle is a .tgz with main.js and bundle.json at its root
tar -czvf helloworld.tgz main.js bundle.json
akamai edgeworkers validate helloworld.tgz

akamai edgeworkers list-groups
akamai edgeworkers register <group-id> helloworld
akamai edgeworkers upload --bundle helloworld.tgz <edgeworker-id>
akamai edgeworkers activate <edgeworker-id> STAGING 0.1
```

The EdgeWorker runs for requests only after your property has the EdgeWorkers behavior that points to this ID. Test on staging before activating on `PRODUCTION`.

To change the code, raise `edgeworker-version` in `bundle.json` and upload again.

## No contract?

The [practice page](../practice/) teaches the same caching ideas locally with Nginx as the edge.
