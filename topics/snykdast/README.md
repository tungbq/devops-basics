## 1. What is Snyk DAST?

- [Snyk Web Application Scanning Documentation](https://help.probely.com/en/)
- [Snyk Overview](https://snyk.io/product/dast-api-web/)

### Overview

- Snyk DAST (Dynamic Application Security Testing) is a solution that enables developers and security teams to continuously scan, test, and monitor web applications and APIs for security vulnerabilities in running environments.
- The solution was previously known as **Probely** and is now integrated into the **Snyk platform**.

### Key Features

- Covers both **web applications** and **APIs**
- Supports **authenticated** and **unauthenticated** scans
- Easy integration with CI/CD tools
- Provides **actionable recommendations** for vulnerabilities
- Supports **OpenAPI and Swagger** definitions for API scanning

### Core Concepts Overview

- https://developers.probely.com/concepts/core-concepts-overview/

### Official documentation

- [https://help.probely.com/en/](https://help.probely.com/en/)
- [https://snyk.io/product/dast-api-web/](https://snyk.io/product/dast-api-web/)

### How it fits together

DAST tests the running application from the outside, like an attacker.

```mermaid
flowchart LR
  B[Build] --> D[Deploy to test environment] --> S[DAST scanner]
  S -- HTTP requests --> A[Running app]
  A -- responses --> S --> R[Report] --> G{Gate release}
```

## 2. Getting Started

- https://help.probely.com/en/articles/9385585-getting-started-with-snyk-api-web

## 3. How to configure and scan an API

- https://help.probely.com/en/articles/4647855-how-to-configure-and-scan-an-api
