# Darkhunt Inspect

[![Latest release](https://img.shields.io/github/v/release/darkhunt-security/darkhunt-inspect-installer?label=latest%20release)](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest)

**See what is really installed and running on your servers and clusters:** programs and libraries
with their exact versions, services, certificates and open ports.

It is one program file. It only reads: nothing is changed, and nothing is uploaded. You get a
page to read and a file for other tools.

**[Quick start](#quick-start)** · [What it does on your server](#what-it-does-on-your-server) · [What is in a report](#what-is-in-a-report) · [All options](#reference)

| Works with | |
|---|---|
| **Systems** | [Windows Server, Linux, Kubernetes and container images](#supported-systems) |
| **Languages** | [.NET, Java, Node.js, Python, Go, PHP, Ruby and Rust](#supported-languages) |

| One report lists | |
|---|---|
| **SBOM** | the software: programs, packages and libraries with their versions |
| **OBOM** | what is set up and running: services, scheduled tasks, IIS sites, programs, open ports and the firewall |
| **CBOM** | the certificates that servers and programs use, and their TLS settings |
| **KBOM**, for a cluster | nodes, applications, pods and images |

> **About this repository:** Darkhunt Inspect is made by [Darkhunt](https://darkhunt.ai). This repository holds the ready program for Windows, Linux and Mac, and the
> scripts that install it. The source code is in a separate, private repository. Every
> [release](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases) here is
> built from it automatically.

An SBOM (software bill of materials) usually lists what an application was built from. On
the server it often looks different: somebody replaced a file, an old version is still
running, two applications use different versions of the same library. Darkhunt Inspect
looks at the server itself and writes down what is there.

**A Windows server**

![Report of a Windows Server 2025: how much could be read, version, memory and disks, a menu, and DLLs found in more than one version](docs/report.png)

**A Linux server**

![Report of an Ubuntu 24.04 server: how much could be read, version, memory and disk, a program that still runs with replaced files, a menu, and the applications](docs/report-linux.png)

## What it answers

| Question | In the report |
|---|---|
| Which version is installed on this server? | Applications, services, installed programs and scheduled tasks, on Windows also IIS sites |
| Which version of a library does each application use? | Every library file with its version and checksum, and the running program that has loaded it |
| Is an old version still running after an update? | The programs that still use a file that was replaced or deleted since they started, with its old version where that can be told |
| Did somebody replace a file by hand? | The version that is really there next to the one in the package list of the application |
| When do our certificates end? | The certificates of IIS, nginx, Apache and other programs that answer with TLS, in Kubernetes those of routes and cert-manager. The one that ends first is on top |
| Which ports can other computers reach? | Every open port with its program, and what the firewall of the server does with it. The rules that somebody added to the firewall |
| Which servers belong together? | With the option `-connections`: the name and addresses of the server, and [which other servers](#which-servers-belong-together) its applications use |
| What runs in our Kubernetes cluster? | The image of every pod, and what changed from one revision to the next |
| What is inside a container image? | Its system and all its packages, before it runs anywhere |
| What is inside the containers on this server? | On Linux: the system and the packages of every container that runs, without starting or entering it |

Use it before an upgrade, when support asks for versions, or to keep a record of a server.

## What you get

| File | For |
|---|---|
| `inventory.html` | reading. It works without internet and has a search |
| `inventory.cdx.json` | other tools, such as Dependency-Track. The same data in the open format [CycloneDX](https://cyclonedx.org) 1.7 |
| `inventory.spdx.json`, only with `-spdx` | tools that ask for SPDX 2.3. It has the software only |

Look at a sample first, with made-up names: [a Windows server](examples/server.html) (also as
[JSON](examples/server.cdx.json)), [a Linux server](examples/linux.html) and
[a cluster](examples/cluster.html). GitHub shows a page as code, so download it with the button at
the top right and open it in a browser.

## Supported systems

| | A whole server | One application folder | Kubernetes cluster | Container image |
|---|---|---|---|---|
| **Windows** Server 2016 or later, 64-bit | yes | yes | yes | yes |
| **Linux** 64-bit, Intel, AMD or ARM | yes | yes | yes | yes |
| **Mac** with Apple silicon, macOS 12 or later | no | yes | yes | yes |

Every change of the tool is tested on Windows Server 2022 and 2025 and on Ubuntu, and parts of it in
containers with Debian, Alpine and Rocky Linux.

## Supported languages

In every application folder, on Windows and Linux, it finds the packages of:

| Language | What is really there | What a package list asks for |
|---|---|---|
| .NET | `.deps.json`, also inside a single `.exe`; versions of the DLLs | `packages.lock.json`, `packages.config` |
| Node.js | `node_modules` | `package-lock.json`, `yarn.lock`, `pnpm-lock.yaml` |
| Python | `site-packages`, also in a virtual environment | `requirements.txt`, `poetry.lock`, `Pipfile.lock`, `uv.lock` |
| Java | JAR and WAR files, also one inside another | `pom.xml`, `gradle.lockfile` |
| Go | the compiled program | `go.mod` |
| PHP | `vendor` of Composer | `composer.lock` |
| Ruby | installed gems | `Gemfile.lock` |
| Rust | a program built with `cargo auditable` | `Cargo.lock` |

The two can differ: `package-lock.json` asks for lodash 4.17.21, and `node_modules` holds 4.17.20.
The report shows such packages first. In a container image it lists only what is really there.

These are the languages that we test. [Syft](https://github.com/anchore/syft), which reads the packages,
knows more, and what it finds is in the report too.

## Quick start

**Windows** (PowerShell, started as administrator)

```powershell
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
& "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe" -out C:\Reports\app-1
```

The `.exe` is not signed yet, so Windows may warn about an unknown publisher. The script checks the
signature of the release instead, and installs nothing if it is wrong.

**Linux**

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
sudo ~/.local/bin/darkhunt-inspect -out ~/reports/app-1
```

The script checks the signature of the release with `openssl`. Without `openssl` it installs nothing.

**Kubernetes**, from your own computer with the access file of the cluster (kubeconfig).
This is for a Mac or Linux; on Windows, use the path of the `.exe` from above.

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
~/.local/bin/darkhunt-inspect cluster -kubeconfig ~/access.yaml -out ~/reports/staging
```

**One container image**

```bash
~/.local/bin/darkhunt-inspect image nginx:1.27 -out ~/reports/nginx
```

**One application folder**

```bash
~/.local/bin/darkhunt-inspect snapshot -root ~/apps/shop -out ~/reports/shop
```

A report on a server took about two minutes on our Windows test servers, with IIS and more than
20 program folders, and half a minute on Ubuntu. The more files the application folders have, the
longer it takes.

Then open `inventory.html` in a browser. Its first line says how much could be read, and
“Collection gaps” says what is missing and why. Without administrator rights or `sudo` you
still get a report on a server, but the system hides some of the details.

No internet on the server? See [A server without internet](#a-server-without-internet).

## What it does on your server

| It does | It does not |
|---|---|
| Read which programs, services, tasks, IIS sites, certificates and firewall rules there are | Change, install or restart anything |
| Read the files in the application folders, for versions and checksums | Put what is written in them into the report |
| On Linux, read the files of the containers that run on the server, and a folder mounted into one if a program in it runs from there | Read secrets that are mounted into a container |
| Look into the settings files of applications for one question: is the database on this server or on another one | Keep anything else from them, such as passwords. Only with `-connections` it also keeps the name of the other server |
| Connect to the open ports of the server itself, to see their certificates | Connect to any other computer |
| Write the report into the folder that you name | Send it anywhere |

It starts only programs of the system that show something: `appcmd list` on Windows with IIS, and on
Linux `systemctl`, `rpm`, `nft` and `iptables-save`.

**Don't take our word for it.** You can check this yourself:

1. Try it on a test server first.
2. Block the network for the program, or the whole server. The report still works.
3. Add `-no-port-check`. Then it makes no connection at all, not even to the server itself.
4. Watch it with [Process Monitor](https://learn.microsoft.com/sysinternals/downloads/procmon) from
   Microsoft, or with `strace` on Linux. They show every file it opens and writes.
5. Read the report before you give it to somebody. It is a page and a text file, nothing is hidden in it.

We check the same for every change of the tool, on Windows Server 2022 and 2025 and on Ubuntu: the
application folders stay as they are, and a record of its connections shows none to another computer.

### What it connects to

| Command | Connects to |
|---|---|
| a report on a server | the open ports of the server itself. With `-no-port-check` to nothing |
| `snapshot`, one application folder | nothing |
| `cluster` | your cluster, and the host names of its routes to see their certificates (not with `-no-port-check`). With `-packages` also the registries of the images. It asks github.com for a newer version of the tool (not with `-no-update-check`) |
| `image` | the registry of the image. With a saved file to nothing |
| `update` | github.com |

Nothing about you, the server or the cluster is sent to github.com.

## Example: a replaced file

This is a test server with made-up applications. The package list of `gateway`
(`.deps.json`) says that `MadeUp.Shared.dll` is version 9.5.0. The file in the folder is
9.5.3: somebody replaced it.

![The gateway application: each DLL with its file version, the version in .deps.json, its signature and the program that uses it](docs/application.png)

## Example: open although the firewall is on

This is a test server with a made-up shop. Its firewall blocks every port without a rule, so
`shop-admin` on port 8090 can't be reached. Port 8080 has no rule either, but everybody can reach
it: it belongs to a container, and Docker lets connections to containers through by itself. And the
rule for port 9000 is still there, although no program uses that port any more.

![Open ports and firewall of the test server: three rules, one of them for a port without a program, and four open ports with what the firewall does with each](docs/firewall.png)

This works with the Windows Firewall, and on Linux with ufw, firewalld, nftables and iptables. It is
about the firewall of the server itself; one in front of it, for example in a cloud, is not seen.
Linux shows the rules only with `sudo`.

## Example: a Kubernetes application

This is a test cluster with a made-up shop. The report says what each revision changed:
first another image, then only a restart.

![The stock application: its image, its pod, and what changed in each revision that the cluster keeps](docs/cluster.png)

For every application the page also shows its Helm release, restarts, health checks, CPU and
memory settings, its storage, and the services and routes that lead to it. An account with
[these rights](#rights-in-a-cluster) is enough.

## In a pipeline

Run it as a step of your deployment, and every deployment leaves a record of what is really on the
server. This also shows when only some of the files were replaced.

| When | What you get |
|---|---|
| After a deployment, on the server | what is installed and running there now |
| In the build, on the finished application folder, with `snapshot` | what should be there |
| On a schedule, for example every week | what somebody changed by hand in between |

**Azure DevOps on Windows**, with an agent on the server and the program in `C:\Tools`:

```yaml
- powershell: |
    & C:\Tools\darkhunt-inspect.exe -out "$(Agent.TempDirectory)\inventory"
    if ($LASTEXITCODE -eq 3) { exit 0 }  # the report is written, some parts could not be read
    exit $LASTEXITCODE
  displayName: Inventory of the server
- publish: $(Agent.TempDirectory)\inventory
  artifact: inventory
```

**Azure DevOps on Linux**, with the program in `/opt/tools`:

```yaml
- bash: |
    sudo /opt/tools/darkhunt-inspect -out "$(Agent.TempDirectory)/inventory" || code=$?
    if [ "$code" = 3 ]; then exit 0; fi  # the report is written, some parts could not be read
    exit ${code:-0}
  displayName: Inventory of the server
- publish: $(Agent.TempDirectory)/inventory
  artifact: inventory
```

**GitHub Actions**, with a runner on the server:

```yaml
jobs:
  inventory:
    runs-on: self-hosted
    steps:
      - name: Inventory of the server
        shell: bash
        run: |
          sudo /opt/tools/darkhunt-inspect -out "$RUNNER_TEMP/inventory" || code=$?
          if [ "$code" = 3 ]; then exit 0; fi  # the report is written, some parts could not be read
          exit ${code:-0}
      - uses: actions/upload-artifact@v4
        with:
          name: inventory
          path: ${{ runner.temp }}/inventory
```

On Windows, use `shell: powershell` and the lines from the Windows step above, with
`"$env:RUNNER_TEMP\inventory"` as the folder.

In other systems it is the same: run the program, accept the [exit codes](#exit-codes) 0 and 3, and
keep the folder. For a complete report the agent or runner needs administrator rights, on Linux
`sudo` without a password. The report then leaves the
server and lies in your pipeline, so ask first if the server belongs to a customer. The tool makes the
reports; it doesn't compare two of them.

## What is in a report

**Of a server**

| In the report | Not in the report |
|---|---|
| Names and versions of programs, services, tasks and IIS sites | Passwords, keys, connection strings, web addresses and program arguments |
| On Linux: the system, packages and running programs of each container, as `container-1`, `container-2` | Name, ID and image of a container. The screen shows the start of the ID, so you can tell which is which |
| Names, sizes and checksums of application files | What is written in those files, and the full path of their folder |
| System version, processor, memory and disk space | Names of the users. Name and addresses of the server, unless you add `-connections` |
| Open ports, and the rules of the firewall | Addresses in these rules, unless you add `-firewall-addresses` |
| Last day and type of key of a certificate | Names in a certificate, its serial number and private key |
| Which products the applications use, such as SQL Server, and whether they are on this server or on another one | Which other server that is, unless you add `-connections` |

**Of a cluster**

| In the report | Not in the report |
|---|---|
| Names of applications, pods, images, variables, config maps and secrets | Values of variables, and what is in config maps and secrets. The tool does not ask the cluster for secrets |
| Number, version and state of the machines | Names and addresses of the machines |
| Routes and the last day of their certificates | Host names of the routes, unless you add `-host-names` |

**Of a container image**

| In the report | Not in the report |
|---|---|
| Name of the image, its system and packages, and where in the image they are | What is written in the files |

A report on a server or a cluster also has a code that stays the same every time, so that you
can tell them apart. It doesn't show the real ID.

Look through the page before you send it to somebody. If a name in it says too much, make the
report again with `-redact <word>`, and that word is removed.

## Compared with other tools

<table>
<tr><th align="left">&nbsp;</th><th>Darkhunt&nbsp;Inspect</th><th><a href="https://github.com/anchore/syft">Syft</a></th><th><a href="https://github.com/aquasecurity/trivy">Trivy</a></th></tr>
<tr><td><b>Made for</b></td><td align="center">what runs on a server or in a cluster</td><td align="center">SBOM of an image or a folder</td><td align="center">finding security problems</td></tr>
<tr><th align="left" colspan="4"><br>What you get</th></tr>
<tr><td>SBOM<br><sub>software: programs, packages, libraries</sub></td><td align="center">✅</td><td align="center">✅</td><td align="center">✅</td></tr>
<tr><td>OBOM<br><sub>operations: services, tasks, sites, ports</sub></td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><td>CBOM<br><sub>cryptography: certificates and TLS, not encryption inside program code</sub></td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><td>KBOM<br><sub>Kubernetes: nodes, applications, images</sub></td><td align="center">✅</td><td align="center">–</td><td align="center">✅</td></tr>
<tr><th align="left" colspan="4"><br>On a server</th></tr>
<tr><td>Linux packages</td><td align="center">✅</td><td align="center">✅</td><td align="center">✅</td></tr>
<tr><td>Services, scheduled tasks, installed Windows programs, IIS sites</td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><td>Libraries that a running program has loaded</td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><td>Real version of a DLL that somebody replaced<br><sub>the others show the old version</sub></td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><td>Certificates, which site uses them, and their last day</td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><td>Open ports, and what the firewall does with them</td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><th align="left" colspan="4"><br>In a Kubernetes cluster</th></tr>
<tr><td>Image of every pod</td><td align="center">✅</td><td align="center">–</td><td align="center">✅</td></tr>
<tr><td>What changed from one revision to the next</td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><td>Works without the right to read secrets<br><sub>the role in Trivy’s documentation includes it</sub></td><td align="center">✅</td><td align="center">–</td><td align="center">–</td></tr>
<tr><th align="left" colspan="4"><br>In your build</th></tr>
<tr><td>Source code</td><td align="center">✅</td><td align="center">✅</td><td align="center">✅</td></tr>
<tr><td>A container image</td><td align="center">✅</td><td align="center">✅</td><td align="center">✅</td></tr>
<tr><td>Known vulnerabilities</td><td align="center">with Grype</td><td align="center">with Grype</td><td align="center">✅</td></tr>
<tr><th align="left" colspan="4"><br>The result</th></tr>
<tr><td>A page to read (HTML)</td><td align="center">✅</td><td align="center">with a template</td><td align="center">with a template</td></tr>
<tr><td>CycloneDX and SPDX</td><td align="center">✅</td><td align="center">✅</td><td align="center">✅</td></tr>
</table>

✅ yes &nbsp; – no, or it doesn’t fit: Syft doesn’t connect to a cluster

**Which one to take:** for vulnerabilities take Trivy, and for an SBOM in your build Syft.
Take Darkhunt Inspect to see what one server or cluster really runs, and to hand that to
somebody else. It uses Syft to read packages. Grype and Dependency-Track can look
for vulnerabilities in its JSON file.

Compared on 23 December 2026 with Syft 1.58.0 and Trivy 0.77.0. We ran both on an application
with a replaced DLL, and on a folder with a certificate; the other rows come from the documentation and the source code.
Is something wrong or out of date? Open an issue.

## Help

`darkhunt-inspect help` shows all commands and options.

Something doesn't work? [Open an issue](https://github.com/darkhunt-security/darkhunt-inspect-installer/issues)
with the output of `darkhunt-inspect version` and the message on the screen. Issues are public,
so don't attach a report of your own server.

Found a security problem? Please [report it by email](SECURITY.md) and not in an issue.

Darkhunt Inspect is free to use, but it is not open source: see the [licence](LICENSE).
The licences of the libraries inside the program are in `THIRD-PARTY-LICENSES.txt` of each
[release](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest).

---

# Reference

## Options for a server

| Option | What it does |
|---|---|
| none | Shows which application folders it finds. Writes nothing. |
| `-out <folder>` | Writes the report there, outside the application folders. The tool creates the folder. If it already has a report, the new one goes into a folder beside it, with the time in its name. |
| `-root cms=<folder>` | Adds an application folder it missed, under the name `cms`. |
| `-only` | Inspects just the folders you name with `-root`. |
| `-spdx` | Also writes `inventory.spdx.json`: the software in the format SPDX 2.3. |
| `-no-containers` | Leaves out what is in the containers on a Linux server. |
| `-no-port-check` | Does not connect to the ports of this server. Without this option it starts TLS with them, as a browser does, to see the certificate and the encryption. It asks for no page and signs in nowhere. |
| `-firewall-addresses` | Puts the addresses in the rules of the firewall into the report. Without it the report only says “certain addresses”. Think of it before you send the report to somebody. |
| `-connections` | Puts the name and addresses of this server into the report, and the other servers that its applications use. With it you can see [which servers belong together](#which-servers-belong-together). It takes no value. Think of it before you send the report to somebody. |
| `-node <name>` | Your own name for this server, shown at the top of the page. The tool refuses the real name of the computer. |
| `-deployment <name>` | Your own name for the installation it belongs to, shown under the name of the server. |
| `-redact <word>` | Removes this word from the report. |

## Options for one application folder

Used after the word `snapshot`.

| Option | What it does |
|---|---|
| `-root <folder>` | The application folder. |
| `-out <folder>` | Writes the report there, outside the application folder. |
| `-component <name>` | Your own name for the application. |
| `-deployment <name>`, `-node <name>` | Your own names for the installation and the server. |
| `-redact <word>` | Removes this word from the report. |
| `-spdx` | Also writes `inventory.spdx.json`: the software in the format SPDX 2.3. |

## Which servers belong together

A report is about one server. If an application is spread over several, make a report on each of them with `-connections`:

```powershell
& "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe" -out C:\Reports\app-1 -connections
```

It takes no value, because the tool finds the names and addresses itself. This is new in the report of `app-1`, with made-up names:

| In the report | Example |
|---|---|
| the name of the server and the addresses of its network cards | `app-1.madeup.example`, `10.77.1.4` |
| what its programs are connected to at that moment | application `claims` to `10.77.1.5:1433` |
| the names of its databases and message brokers, from the settings of .NET applications | `db-1` for SQL Server |

If the report of another server says that it is `db-1` or `10.77.1.5`, the two belong together. The tool makes
the reports; it doesn't compare them, and it asks no other computer.

| What is in between | How you find the other server |
|---|---|
| nothing, or another network card of it | by its address |
| a router, or a public address of Azure or AWS | by its name in the settings. The server itself doesn't know that address |
| a load balancer on a server | in two steps: the report of that server says where it leads |
| a router or a load balancer of a cloud, and the settings have another name for the server | not at all: somebody who knows it must tell you |

- What a person does on the server is left out. Of a browser or a remote shell the report has only the name of the program.
- Who uses the server is left out too. Only connections that its own programs opened are listed.
- A connection that is open only for a moment can be missing: the tool looks at the start and at the end.
- Without administrator rights or `sudo` a part is missing, and the report says how much.

## Options for a cluster

Used after the word `cluster`. On Windows the command is the same, with the path of the
`.exe` from above.

| Option | What it does |
|---|---|
| `-out <folder>` | Writes the report there. Without it you see only a summary. |
| `-kubeconfig <file>` | The access file. Without it the tool uses the same one as `kubectl`. |
| `-trust-access-file` | Lets the access file start a program on your computer to sign in, or send another file, such as a client certificate. Amazon and Google clusters often need that. Without it the tool stops and shows what the file would start. Use it only if you know who made the file. |
| `-context <name>` | Which cluster, if the access file has more than one. |
| `-name <name>` | Your own name for the cluster, shown at the top of the page. |
| `-redact <word>` | Removes this word from the report. |
| `-anonymous` | Replaces the names in the report with aliases such as `workload-…`. The screen shows which alias is which application; keep that list. Names of official Docker images and of Kubernetes itself stay. |
| `-packages` | Also lists the packages inside the images. It downloads the images for that, so it takes minutes. Not together with `-anonymous`. |
| `-spdx` | Also writes `inventory.spdx.json`: the software in the format SPDX 2.3. |
| `-no-port-check` | Does not connect to the addresses of the applications to see their certificates. |
| `-host-names` | Puts the host names of the routes into the report, for example to match them with your DNS records. Without it the report only says how many there are. Think of it before you send the report to somebody. Not together with `-anonymous`. |
| `-config-codes` | Reads the config maps and gives each one a code, its version and the time of its last change. The same content has the same code, so you can compare two clusters. |
| `-no-update-check` | Does not ask github.com for a newer version of the tool. |

## Rights in a cluster

The access file of an administrator works. For an account of its own, this role is enough. The
tool only sends list requests. A part that the account may not read is named in the report. For
`-config-codes`, add `configmaps` to the first rule.

```yaml
apiVersion: rbac.authorization.k8s.io/v1
kind: ClusterRole
metadata:
  name: darkhunt-inspect
rules:
  - {apiGroups: [""], resources: [nodes, namespaces, pods, services, persistentvolumeclaims, events], verbs: [list]}
  - {apiGroups: [apps], resources: [deployments, statefulsets, daemonsets, replicasets, controllerrevisions], verbs: [list]}
  - {apiGroups: [batch], resources: [jobs, cronjobs], verbs: [list]}
  - {apiGroups: [discovery.k8s.io], resources: [endpointslices], verbs: [list]}
  - {apiGroups: [networking.k8s.io], resources: [ingresses, networkpolicies], verbs: [list]}
  - {apiGroups: [storage.k8s.io], resources: [storageclasses], verbs: [list]}
  - {apiGroups: [autoscaling], resources: [horizontalpodautoscalers], verbs: [list]}
  - {apiGroups: [policy], resources: [poddisruptionbudgets], verbs: [list]}
  - {apiGroups: [rbac.authorization.k8s.io], resources: [rolebindings, clusterrolebindings], verbs: [list]}
  - {apiGroups: [apiextensions.k8s.io], resources: [customresourcedefinitions], verbs: [list]}
  - {apiGroups: [gateway.networking.k8s.io], resources: [httproutes], verbs: [list]}
  - {apiGroups: [traefik.io], resources: [ingressroutes, ingressroutetcps, ingressrouteudps], verbs: [list]}
  - {apiGroups: [catalog.cattle.io], resources: [apps], verbs: [list]}
  - {apiGroups: [cert-manager.io], resources: [certificates], verbs: [list]}
```

## Options for a container image

Used after the word `image` and the name of the image. The tool downloads the image, reads it
and deletes it. It does not start it. For a private image sign in first, with `docker login`.

| Option | What it does |
|---|---|
| `-out <folder>` | Writes the report there. Without it you see only a summary. |
| `-platform <system>` | Which one, if the image exists for several: `linux/arm64`. |
| `-redact <word>` | Removes this word from the report. |
| `-spdx` | Also writes `inventory.spdx.json`: the software in the format SPDX 2.3. |

An image that is only on your computer must be saved to a file first. Then no connection is made:

```bash
docker save -o api.tar api:2.1
~/.local/bin/darkhunt-inspect image api.tar -out ~/reports/api
```

## Exit codes

For scripts that start the tool.

| Code | Means |
|---|---|
| 0 | the report is complete |
| 1 | it failed, there is no report |
| 2 | the command is wrong |
| 3 | the report is written, but something could not be read |

## The JSON file

`inventory.cdx.json` is in CycloneDX 1.7 format. The software, what runs and the certificates
are all in this one file. The replaced file from the example above, shortened:

```json
{
  "type": "file",
  "name": "gateway/MadeUp.Shared.dll",
  "version": "9.5.3.0",
  "hashes": [
    { "alg": "SHA-256", "content": "f25f8825b30f1ffe3702a8fe46d6215e3f2141d81427e2b41e462c6efe457994" }
  ],
  "properties": [
    { "name": "darkhunt:inspect:assembly:version", "value": "9.5.0.0" },
    { "name": "darkhunt:inspect:signature:state", "value": "not-signed" }
  ]
}
```

## A server without internet

**The easy way:** run the install script from the [quick start](../README.md#quick-start) on another
computer with the same system and processor. It checks the signature. Then copy the program to the server.

**By hand**, on any computer with internet: download the program, `SHA256SUMS` and `SHA256SUMS.sig` from
[Releases](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases), and our public key
[`release-key.pem`](release-key.pem), all into one folder.

| Server | Program |
|---|---|
| Windows | `darkhunt-inspect-windows-amd64.exe` |
| Linux, Intel or AMD | `darkhunt-inspect-linux-amd64` |
| Linux, ARM | `darkhunt-inspect-linux-arm64` |

First check that the list of checksums comes from us. On Windows, `openssl` is part of Git for Windows:

```bash
openssl dgst -sha256 -verify release-key.pem -signature SHA256SUMS.sig SHA256SUMS
```

It must say `Verified OK`, and the first line of `SHA256SUMS` must name the release that you chose.
Then copy the program and `SHA256SUMS` to the server, check the program there and run it.

**Windows**

```powershell
(Get-FileHash .\darkhunt-inspect-windows-amd64.exe).Hash
Select-String windows-amd64 .\SHA256SUMS
```

Both lines must show the same code. Capital letters make no difference.

```powershell
.\darkhunt-inspect-windows-amd64.exe -out C:\Reports\app-1
```

**Linux**

```bash
sha256sum --check --ignore-missing SHA256SUMS
```

It must say `OK`. On ARM, use the name ending in `arm64` below.

```bash
chmod +x darkhunt-inspect-linux-amd64
sudo ./darkhunt-inspect-linux-amd64 -out ~/reports/app-1
```

## A shorter command

To type `darkhunt-inspect` instead of the whole path, enter the line for your shell once.
Then open a new terminal.

| Shell | Line |
|---|---|
| zsh, the usual one on a Mac | `echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zshrc` |
| bash on Linux | `echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bashrc` |
| bash on a Mac | `echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.bash_profile` |
| sh | `echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.profile` |
| fish | `fish_add_path ~/.local/bin` |

To see which shell you have: `echo $SHELL`

**Windows** (PowerShell)

```powershell
[Environment]::SetEnvironmentVariable('Path', [Environment]::GetEnvironmentVariable('Path', 'User') + ";$env:LOCALAPPDATA\Programs\darkhunt-inspect", 'User')
```

Now this is enough:

```bash
darkhunt-inspect version
```

`sudo` often doesn't know the short command. On Linux, use this for a whole server:

```bash
sudo "$(command -v darkhunt-inspect)" -out ~/reports/app-1
```

## Update

Gets the newest release from GitHub and replaces the program. If something goes wrong, the old
version stays. `update -check` only looks for one. A report on a server doesn't tell you about a
newer release, because it doesn't use the internet.

Please update if your version is older than 0.19. Those versions could also start `go`, if it was on
the server, in a folder with a `go.mod`, and `go` could download packages.

**Windows**

```powershell
& "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe" update
```

**Linux and Mac**

```bash
~/.local/bin/darkhunt-inspect update
```

## Uninstall

This deletes the program. Your reports stay.

**Windows**

```powershell
Remove-Item "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe*"
```

**Linux and Mac**

```bash
rm ~/.local/bin/darkhunt-inspect*
```

## Install a certain release, or into another folder

**Windows**

```powershell
$env:DARKHUNT_INSPECT_VERSION = "<release>"
$env:INSTALL_DIR = "D:\Tools"
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
```

**Linux and Mac**

```bash
export DARKHUNT_INSPECT_VERSION="<release>"
export INSTALL_DIR="$HOME/tools"
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
```

You need only the line for what you want to change.
