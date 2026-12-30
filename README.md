# Darkhunt Inspect

[![Latest release](https://img.shields.io/github/v/release/darkhunt-security/darkhunt-inspect-installer?label=latest%20release)](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest)

**See what is really installed and running on your servers and clusters:** programs and libraries
with their exact versions, services, certificates and open ports.

**Systems:** Windows Server, Linux, Kubernetes and container images<br>
**Languages:** .NET, Java, Node.js, Python, Go, PHP, Ruby and Rust

It is one program file, free to use. It only reads: nothing is changed, and nothing is uploaded.

The full documentation, with examples and all options, is in the [**wiki**](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki).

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

![Report of a Windows Server 2025: how much could be read, version, memory and disks, a menu, and DLLs found in more than one version](docs/report.png)

**A Linux server**

![Report of an Ubuntu 24.04 server: version, memory and disk, two running programs with replaced files, a menu, and the shop application, where lodash 4.17.20 is installed and its package list asks for 4.17.21](docs/report-linux.png)

## What it answers

| Question | In the report |
|---|---|
| Which version is installed on this server? | Applications, services, installed programs and scheduled tasks, on Windows also IIS sites |
| Which version of a library does each application use? | Every library file with its version and checksum, and the running program that has loaded it |
| Is an old version still running after an update? | The programs that still use a file that was replaced or deleted since they started, with its old version where that can be told |
| Did somebody replace a file by hand? | The version that is really there next to the one in the package list of the application |
| When do our certificates end? | The certificates of IIS, nginx, Apache and other programs that answer with TLS, also inside containers, and those of a cluster. [Certificates and TLS](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Certificates-and-TLS) |
| Which encryption does each port accept? | Every TLS version, cipher suite and key exchange, also of SSH, databases, mail servers and message brokers such as RabbitMQ and Kafka. [What a port accepts](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-a-port-accepts) |
| Does anything still accept old TLS or weak ciphers? | The ports that accept SSL 3.0, TLS 1.0 or 1.1, or ciphers such as RC4 or 3DES. Whether the server runs in FIPS mode |
| Are we ready for post-quantum encryption? | For every port with TLS 1.3 and for SSH: whether it accepts a post-quantum key exchange |
| Which ports can other computers reach? | Every open port with its program, and what the firewall of the server does with it. The rules that somebody added to the firewall |
| Which servers belong together? | With the option `-connections`: the name and addresses of the server, and [which other servers](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Which-servers-belong-together) its applications use |
| What runs in our Kubernetes cluster? | The image of every pod, and what changed from one revision to the next |
| Which applications in the cluster have wide access? | Those that reach beyond their own pods: privileged containers, folders or the network of a node, and the role `cluster-admin` |
| What is inside a container image? | Its system and all its packages, before it runs anywhere |
| What is inside the containers on this server? | On Linux: the system and the packages of the containers that run, without starting anything in them. On a Kubernetes node also the pod and the image of each |

Use it before an upgrade, when support asks for versions, or to keep a record of a server.

## What you get

| File | For |
|---|---|
| `inventory.html` | reading. It works without internet and has a search |
| `inventory.cdx.json` | other tools, such as Dependency-Track. The same data in the open format [CycloneDX](https://cyclonedx.org) 1.7 |
| `inventory.spdx.json`, only with `-spdx` | tools that ask for SPDX 2.3. It has the software only |

**Only one part.** `-cbom` writes only the certificates, algorithms and TLS, of a server or a cluster. `-kbom` writes only what runs in a
cluster. Before you share a report, `-anonymous` puts other names in place of yours: in a report on a cluster, and on a server together
with `-cbom`.

Look at a sample from one of our test servers first, with made-up applications: [a Linux server](https://darkhunt-security.github.io/darkhunt-inspect-installer/examples/linux.html)
(also as [JSON](examples/linux.cdx.json)), [a Windows server](https://darkhunt-security.github.io/darkhunt-inspect-installer/examples/server.html) or
[a cluster](https://darkhunt-security.github.io/darkhunt-inspect-installer/examples/cluster.html). They open in the browser.

## Quick start

**Windows** (PowerShell, started as administrator)

```powershell
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
& "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe" -out C:\Reports\app-1
```

The `.exe` is not signed yet, so Windows may warn about an unknown publisher. The script checks the
signature of the release instead, and installs nothing if it is wrong.

**Ubuntu and Debian**

```bash
sudo mkdir -p /etc/apt/keyrings
curl -fsSL https://packages.darkhunt.ai/key.asc | sudo tee /etc/apt/keyrings/darkhunt.asc > /dev/null
echo "deb [signed-by=/etc/apt/keyrings/darkhunt.asc] https://packages.darkhunt.ai/apt stable main" | sudo tee /etc/apt/sources.list.d/darkhunt.list
sudo apt-get update
sudo apt-get install darkhunt-inspect
```

**SUSE and openSUSE**

```bash
sudo rpm --import https://packages.darkhunt.ai/key.asc
sudo zypper addrepo https://packages.darkhunt.ai/rpm/darkhunt.repo
sudo zypper install darkhunt-inspect
```

**Red Hat, Rocky Linux, AlmaLinux and Fedora**

```bash
sudo curl -fsSL -o /etc/yum.repos.d/darkhunt.repo https://packages.darkhunt.ai/rpm/darkhunt.repo
sudo dnf install darkhunt-inspect
```

Then, on any Linux server:

```bash
sudo darkhunt-inspect -out ~/reports/app-1
```

The packages are signed, and new versions come with the updates of your system. `dnf` asks once whether it may trust our key. Its
fingerprint is `2F8C 8D3A 239F C0CC AEDA 1F5A 4AF8 43ED 37B3 BC2D`.

**Mac** with Apple silicon, with [Homebrew](https://brew.sh). A Mac reports on a cluster, a container image or an application
folder, not on itself.

```bash
brew install darkhunt-security/tap/darkhunt-inspect
```

**Linux or Mac without a package manager.** The script puts the program into `~/.local/bin`, so write `~/.local/bin/darkhunt-inspect`
in the commands here. It checks the signature of the release with `openssl`, and installs nothing if it is wrong or `openssl` is missing.

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
```

### Other reports

On Windows, use the path of the `.exe` from above.

**Kubernetes**, from your own computer with the access file of the cluster (kubeconfig)

```bash
darkhunt-inspect cluster -kubeconfig ~/access.yaml -out ~/reports/staging
```

**One container image**

```bash
darkhunt-inspect image nginx:1.27 -out ~/reports/nginx
```

**One application folder**

```bash
darkhunt-inspect snapshot -root ~/apps/shop -out ~/reports/shop
```

A report on a server took about two minutes on our Windows test servers, with IIS and more than
20 program folders, and half a minute on Ubuntu. The more files the application folders have, the
longer it takes.

Then open `inventory.html` in a browser. Its first line says how much could be read, and
“Collection gaps” says what is missing and why. Without administrator rights or `sudo` you
still get a report on a server, but the system hides some of the details.

No internet on the server, or you don't want to run a script from the web? You can
[download and check the program by hand](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Install-and-update#install-by-hand).

Already installed? `darkhunt-inspect update` gets the newest version, or names the command of your package manager, such as
`brew upgrade darkhunt-inspect`. [More about updating](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Install-and-update#update).

**A Kubernetes node.** Some certificates of a cluster are only on its nodes. [Run it on a node](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Report-on-a-cluster#run-it-on-a-node) to see them.

## Documentation

It is in the [wiki](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki):

| Page | What it is about |
|---|---|
| [Install and update](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Install-and-update) | also by hand, without internet, and how to remove it |
| [Report on a server](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Report-on-a-server) | how to read it, with examples: an old version still in use, a replaced file; supported languages |
| [Report on a cluster](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Report-on-a-cluster) | with the access file and on a node, and the rights it needs |
| [Images and application folders](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Images-and-application-folders) | before anything runs |
| [Certificates and TLS](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Certificates-and-TLS) | where it looks, and why one can be missing |
| [What a port accepts](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-a-port-accepts) | every cipher, SSH, databases and mail, and what your server notices |
| [Ports and firewall](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Ports-and-firewall) | with an example: open although the firewall is on |
| [In a pipeline](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/In-a-pipeline) | ready steps for Azure DevOps and GitHub Actions |
| [What is in a report](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-is-in-a-report) | and what is not, before you share one |
| [All options](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/All-options) | with the exit codes for scripts |
| [Compared with Syft and Trivy](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Compared-with-other-tools) | which one to take for what |

## Supported systems

| | A whole server | One application folder | Kubernetes cluster | Container image |
|---|---|---|---|---|
| **Windows** Server 2016 or later, 64-bit | yes | yes | yes | yes |
| **Linux** 64-bit, Intel, AMD or ARM | yes | yes | yes | yes |
| **Mac** with Apple silicon, macOS 12 or later | no | yes | yes | yes |

Our automatic tests run on Windows Server 2022 and 2025 and on Ubuntu, and partly in containers with
Debian, Alpine and Rocky Linux.

## What it does on your server

| It does | It does not |
|---|---|
| Read which programs, services, tasks, IIS sites, certificates and firewall rules there are | Change, install or restart anything |
| Read the files in the application folders, for versions and checksums | Put what is written in them into the report |
| On Linux, read the files of the containers that run on the server, and a folder mounted into one if a program in it runs from there | Read secrets that are mounted into a container |
| Look into the settings files of .NET applications for one question: is the database on this server or on another one | Keep anything else from them, such as passwords. Only with `-connections` it also keeps the name of the other server |
| Connect to the open ports of the server itself and of the containers on it, to see their certificates and which encryption they accept: usually 10 to 50 short connections to each port that speaks TLS, and more if it accepts very much. Their logs may show them. `-no-all-ciphers` asks less | Sign in anywhere, or connect to any other computer |
| Write the report into the folder that you name | Send it anywhere |

It starts only programs of the system that show something: `appcmd list` on Windows with IIS, and on
Linux `systemctl`, `rpm`, `nft` and `iptables-save`, also in its older variants. On a Kubernetes node it also starts `crictl`, to list the containers and
the images, and only if nobody but root can change that program. This is about a report on a server;
the [other commands](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-it-does-on-your-server) can start a sign-in program.

**Don't take our word for it.** You can check this yourself:

1. Try it on a test server first.
2. Block the network for the program, or the whole server. The report still works.
3. Add `-no-port-check`. Then it makes no connection at all, not even to the server itself.
   The report then has no list of open ports.
4. Watch it with [Process Monitor](https://learn.microsoft.com/sysinternals/downloads/procmon) from
   Microsoft, or with `strace` on Linux. They show every file it opens and writes.
5. Read the report before you give it to somebody. It is a page and a text file, nothing is hidden in it.

Our automatic tests check the same on Windows Server 2022 and 2025 and on Ubuntu: the application
folders stay as they are, and a record of its connections shows none to another computer.

All about this: [what it connects to](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-it-does-on-your-server#what-it-connects-to), and [what is in a report and what is not](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-is-in-a-report).

## Why the source code is not here

Darkhunt Inspect is made by [Darkhunt](https://darkhunt.ai). It is free to use, but it is not open source.

With AI, published code can be copied and rewritten in minutes, and it is not clear yet what an open
source licence still protects. Until that is clearer, we publish only the ready program. The source code
is in a private repository, and every [release](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases)
here is built from it automatically.

We know that this asks for more trust. So you can check what the program does without its source code:

- [what it reads, and what it never does](#what-it-does-on-your-server), and how to watch it yourself
- [what it connects to](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-it-does-on-your-server#what-it-connects-to)
- [what is in a report, and what is not](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/What-is-in-a-report)
- every release since 0.16.0 is signed, and the install script checks the signature

## Help

`darkhunt-inspect help` shows all commands and options. The [documentation](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Home) explains them, and answers [usual questions](https://github.com/darkhunt-security/darkhunt-inspect-installer/wiki/Questions-and-problems).

Something doesn't work? [Open an issue](https://github.com/darkhunt-security/darkhunt-inspect-installer/issues)
with the output of `darkhunt-inspect version` and the message on the screen. Issues are public,
so don't attach a report of your own server.

Do you have a question that is not for everybody? [Write to us](https://darkhunt.ai/contact).

Found a security problem? Please [report it by email](SECURITY.md) and not in an issue.

What you may do with the program is in the [licence](LICENSE).
The licences of the libraries inside the program are in `THIRD-PARTY-LICENSES.txt` of each
[release](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest).
