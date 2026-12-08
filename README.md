# Static Code Analysis Tool

Static Code Analysis Tool is a small Node.js and ESLint project that demonstrates automated JavaScript linting for pull requests. It uses an ESLint rule set to detect code-quality and formatting issues, generates an HTML report, and integrates with Jenkins to publish pass/fail status back to GitHub.

## Features

- Runs ESLint across JavaScript files in the repository
- Treats lint errors and warnings as CI inputs
- Generates an HTML ESLint report
- Supports local linting and automatic fixes
- Triggers Jenkins for GitHub pull request events
- Reports `PENDING`, `SUCCESS`, or `FAILURE` to the `ESLint-Check` GitHub status check
- Uses Node.js 18.17.1 in the Jenkins pipeline

## Repository Layout

| Path | Purpose |
| --- | --- |
| `index.js` | Example JavaScript file inspected by ESLint |
| `eslintrc.js` | ESLint configuration containing project rules |
| `package.json` | npm scripts and ESLint dependency |
| `MakeFile` | Make targets for installation, linting, reporting, and CI |
| `Jenkinsfile` | Declarative Jenkins pipeline and GitHub webhook integration |
| `Dockerfile` | Runs the ESLint check in a Node.js 18 Alpine container |

## Requirements

- Node.js 18 or later
- npm
- `make` for the Makefile workflow
- Jenkins with GitHub notification support for CI integration
- A Jenkins Generic Webhook Trigger plugin and GitHub credentials/configuration

## Local Setup

Install the project dependencies:

```bash
npm install
```

## Running ESLint

The package scripts are:

```bash
npm run lint       # Check JavaScript and fail on warnings
npm run lint:fix   # Apply automatic fixes where possible
npm run lint:report
```

The report script writes its output to `reports/eslint-report.html`.

Because the configuration file is named `eslintrc.js` rather than `.eslintrc.js`, pass it explicitly on the command line if ESLint does not discover it automatically:

```bash
npx eslint . --ext .js --config eslintrc.js --max-warnings=0
```

To preview all findings, including warnings:

```bash
npx eslint . --ext .js --config eslintrc.js
```

## Makefile Workflows

Install dependencies:

```bash
make -f MakeFile install
```

Run the lint check:

```bash
make -f MakeFile lint
```

Generate the HTML report:

```bash
make -f MakeFile report
```

Run the complete CI target:

```bash
make -f MakeFile ci
```

The `ci` target installs dependencies, runs ESLint, and then attempts to generate the HTML report.

## ESLint Rules

The recommended ESLint rules are enabled through `eslint:recommended`. Additional enforced rules include:

| Rule | Behavior |
| --- | --- |
| `no-console` | Errors on `console` usage |
| `no-debugger` | Errors on debugger statements |
| `no-unused-vars` | Errors on unused variables |
| `prefer-const` | Warns when `let` can be `const` |
| `no-var` | Warns when `var` can be avoided |
| `indent` | Requires 2-space indentation |
| `quotes` | Requires single quotes |
| `semi` | Requires semicolons |

Generated and third-party directories such as `node_modules`, `build`, `dist`, and `coverage`, as well as `*.min.js` files, are ignored.

## Jenkins CI

The Jenkins pipeline performs the following stages:

1. Checks out the pull request source code.
2. Marks the `ESLint-Check` GitHub status as `PENDING`.
3. Installs Node.js 18.17.1 and npm dependencies.
4. Runs `make ci`.
5. Marks the GitHub status as `SUCCESS` or `FAILURE`.

The pipeline is configured to react to GitHub pull request actions:

- `opened`
- `reopened`
- `synchronize`

The Jenkins webhook extracts the pull request number, action, Git head SHA, and Git ref from the GitHub JSON payload.

### Jenkins Configuration Notes

- Install the Jenkins Generic Webhook Trigger and GitHub notification integrations.
- Configure Jenkins credentials and GitHub repository access.
- Add the webhook URL and replace `a-very-secret-string` with a secure, configured webhook token.
- Ensure the Jenkins agent has network access to NodeSource and npm.
- The pipeline uses Unix commands such as `apt-get`, `curl`, and `make`, so the Jenkins agent is expected to run in a Linux environment.
- The Makefile is named `MakeFile` in this repository. On Linux, GNU Make does not find that filename by default, so invoke it explicitly with `make -f MakeFile` unless the file is renamed to `Makefile`.

## Current Repository Behavior

The ESLint configuration filename should be passed explicitly because it is named `eslintrc.js` rather than a standard `.eslintrc.js`. The `ci` target is designed to fail the build for ESLint errors, while the HTML report target still generates a report as a best-effort CI artifact.

There is no automated test suite yet; `npm test` is not configured for actual tests.
