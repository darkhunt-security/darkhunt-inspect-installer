# Darkhunt Inspect

[![Latest release](https://img.shields.io/github/v/release/darkhunt-security/darkhunt-inspect-installer?label=latest%20release)](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest)

**A free software inventory tool. See what is really installed and running on your servers and
clusters:** programs and libraries with their exact versions, services, certificates and open ports.

**Systems:** Windows Server, Linux, Kubernetes and container images<br>
**Languages:** .NET, Java, Node.js, Python, Go, PHP, Ruby and Rust

It is one program file, free to use. It only reads: nothing is changed, and nothing is uploaded.

**[Read the documentation](https://docs.darkhunt.ai/inspect/)**: guides, examples and all options.

[Quick start](#quick-start) · [Sample report](https://darkhunt-security.github.io/darkhunt-inspect-installer/examples/linux.html) · [What it does on your server](#what-it-does-on-your-server) · [Why not open source?](#why-the-source-code-is-not-here)

## Why

An SBOM (software bill of materials) usually lists what an application was built from. On
the server it often looks different: somebody replaced a file, an old version is still
running, two applications use different versions of the same library. Darkhunt Inspect
looks at the server itself and writes down what is there:

| Part | What it lists |
|---|---|
| **SBOM** | software: programs, packages and libraries with their versions |
| **OBOM** | operations: services, scheduled tasks, IIS sites, open ports and the firewall |
| **CBOM** | cryptography: certificates, algorithms, and the TLS versions and ciphers that ports accept |
| **KBOM** | Kubernetes, in a report on a cluster: nodes, applications, pods and images |

**A Windows server**. The first line of a report says how much could be read. Some files are closed even
to an administrator, and the report names every gap.

![Report of a Windows Server 2025: how much could be read, version, memory and disks, a menu, the observed conditions with two expired certificates, and DLLs found in more than one version](docs/report.png)

**A Linux server**

![Report of an Ubuntu 24.04 server: version, memory and disk, two running programs with replaced files, a menu, the observed conditions, and the shop application, where lodash 4.17.20 is installed and its package list asks for 4.17.21](docs/report-linux.png)

## What it answers

- Which version of a program or library is installed, and which one is running?
- Is an old version still running after an update, or did somebody replace a file by hand?
- When do our certificates end, and [which encryption does each port accept](https://docs.darkhunt.ai/inspect/what-a-port-accepts/)?
- Which ports can other computers reach?
- What runs in our Kubernetes cluster, and what is inside a container image?

Use it before an upgrade, when support asks for versions, or to keep a record of a server.

## What you get

| File | For |
|---|---|
| `inventory.html` | reading. It works without internet and has a search |
| `inventory.cdx.json` | other tools, such as Dependency-Track. The same data in the open format [CycloneDX](https://cyclonedx.org) 1.7 |
| `inventory.spdx.json`, only with `-spdx` | tools that ask for SPDX 2.3. It has the software only |

**Sample reports**, from our test servers with made-up applications: [a Linux server](https://darkhunt-security.github.io/darkhunt-inspect-installer/examples/linux.html)
(also as [JSON](examples/linux.cdx.json)), [a Windows server](https://darkhunt-security.github.io/darkhunt-inspect-installer/examples/server.html) or
[a cluster](https://darkhunt-security.github.io/darkhunt-inspect-installer/examples/cluster.html). They open in the browser.

Before you share a report of your own, read [what is in it](https://docs.darkhunt.ai/inspect/what-is-in-a-report/).

## Quick start

What do you have? **[Get started](https://docs.darkhunt.ai/inspect/get-started/)** goes through each way step by step.

| You have | You run it on | You get |
|---|---|---|
| [**A managed cluster**](https://docs.darkhunt.ai/inspect/get-started/#a-managed-cluster): EKS, AKS, GKE or similar | your computer | one report on the cluster. All applications are in it |
| [**Your own Kubernetes on your own servers**](https://docs.darkhunt.ai/inspect/get-started/#your-own-kubernetes-on-your-own-servers) | your computer, and the nodes | one report on the cluster for the applications, and one on each node for its ports, firewall and system |
| [**Servers without Kubernetes**](https://docs.darkhunt.ai/inspect/get-started/#servers-without-kubernetes), Windows or Linux | each server | one report on each server, with everything that runs there |

### 1. Install it

**Linux** (Ubuntu, Debian, SUSE, Red Hat and similar systems). It adds our signed packages to `apt-get`, `zypper` or `dnf`,
so new versions come with the updates of your system.

```bash
curl -fsSL https://packages.darkhunt.ai/install.sh | sudo sh
```

**Mac** with Apple silicon, with [Homebrew](https://brew.sh). A Mac reports on a cluster, a container image or an application
folder, not on itself.

```bash
brew install darkhunt-security/tap/darkhunt-inspect
```

**Windows** (PowerShell, started as administrator)

```powershell
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
```

The `.exe` is not signed yet, so Windows may warn about an unknown publisher. The script checks the
signature of the release instead, and installs nothing if it is wrong.

No package manager, no internet on the server, or no script from the web?
[Other ways to install, update and remove it](https://docs.darkhunt.ai/inspect/install-and-update/).

### 2. Make a report

**A cluster**, from your computer. It reads the cluster that `kubectl` uses at the moment.

```bash
darkhunt-inspect cluster -out ~/reports/my-cluster
```

**A Linux server, or a node of your own Kubernetes**

```bash
sudo darkhunt-inspect -out ~/reports/app-1
```

**A Windows server.** On Windows, use this path in the other commands too.

```powershell
& "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe" -out C:\Reports\app-1
```

**One container image, or one application folder**

```bash
darkhunt-inspect image nginx:1.27 -out ~/reports/nginx
darkhunt-inspect snapshot -root ~/apps/shop -out ~/reports/shop
```

**More than one report for one installation?** Add the same name to each command, for example `-deployment shop-prod`: for a
cluster and its nodes, or for several servers. That name joins them. With `-packages` the report on the cluster has the packages
of all applications, so the nodes can leave them out with `-no-packages`.
[Reports that belong together](https://docs.darkhunt.ai/inspect/get-started/#reports-that-belong-together)

### 3. Open it

Open `inventory.html` in a browser. Its first line says how much could be read, and
“Collection gaps” says what is missing and why.

## Documentation

It is on [docs.darkhunt.ai/inspect](https://docs.darkhunt.ai/inspect/):

| Page | What it is about |
|---|---|
| [Get started](https://docs.darkhunt.ai/inspect/get-started/) | your first report, step by step: managed cluster, own Kubernetes, or servers |
| [Install and update](https://docs.darkhunt.ai/inspect/install-and-update/) | also by hand, without internet, and how to remove it |
| [Report on a server](https://docs.darkhunt.ai/inspect/report-on-a-server/) | how to read it, with examples |
| [Report on a cluster](https://docs.darkhunt.ai/inspect/report-on-a-cluster/) | with the access file or on a node, and the rights it needs |
| [Images and application folders](https://docs.darkhunt.ai/inspect/images-and-application-folders/) | before anything runs |
| [In a pipeline](https://docs.darkhunt.ai/inspect/in-a-pipeline/) | ready steps for Azure DevOps and GitHub Actions |
| [Certificates and TLS](https://docs.darkhunt.ai/inspect/certificates-and-tls/) | where it looks, and why one can be missing |
| [Ports and firewall](https://docs.darkhunt.ai/inspect/ports-and-firewall/) | what other computers can reach |
| [What it does on your server](https://docs.darkhunt.ai/inspect/what-it-does-on-your-server/) | what it reads, starts and connects to |
| [What is in a report](https://docs.darkhunt.ai/inspect/what-is-in-a-report/) | and what is not, before you share one |
| [All options](https://docs.darkhunt.ai/inspect/all-options/) | with the exit codes for scripts |
| [Questions and problems](https://docs.darkhunt.ai/inspect/questions-and-problems/) | usual questions and their answers |

## Supported systems

| | A whole server | One application folder | Kubernetes cluster | Container image |
|---|---|---|---|---|
| **Windows** Server 2016 or later, 64-bit | yes | yes | yes | yes |
| **Linux** 64-bit, Intel, AMD or ARM | yes | yes | yes | yes |
| **Mac** with Apple silicon, macOS 12 or later | no | yes | yes | yes |

Our automatic tests run on Windows Server 2022 and 2025 and on Ubuntu, and partly in containers with
Debian, Alpine and Rocky Linux.

## What it does on your server

- **It only reads.** It changes, installs and restarts nothing, and it writes the report into the folder that you name.
- **It uploads nothing.** A report on a server connects only to the open ports of that server and of the
  containers on it, to see their certificates and encryption. Their logs may show these connections. `-no-port-check` turns them off.
- **A report on a server signs in nowhere,** and passwords from settings files are not in the report.

[Everything it reads, starts and connects to, and how to check that yourself](https://docs.darkhunt.ai/inspect/what-it-does-on-your-server/).

## Why the source code is not here

Darkhunt Inspect is made by [Darkhunt](https://darkhunt.ai). It is free to use, but it is not open source.
[Why, and how you can check it without the source code](https://docs.darkhunt.ai/inspect/what-it-does-on-your-server/#why-it-is-not-open-source).
Every [release](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases) since 0.16.0 is signed, and the
install script checks the signature.

## Help

`darkhunt-inspect help` shows all commands and options. The [documentation](https://docs.darkhunt.ai/inspect/all-options/) explains them, and answers [usual questions](https://docs.darkhunt.ai/inspect/questions-and-problems/).

Something doesn't work? [Open an issue](https://github.com/darkhunt-security/darkhunt-inspect-installer/issues)
with the output of `darkhunt-inspect version` and the message on the screen. Issues are public,
so don't attach a report of your own server.

Do you have a question that is not for everybody? [Write to us](https://darkhunt.ai/contact).

Found a security problem? Please [report it by email](SECURITY.md) and not in an issue.

What you may do with the program is in the [licence](LICENSE).
The licences of the libraries inside the program are in `THIRD-PARTY-LICENSES.txt` of each
[release](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest).
