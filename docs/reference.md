# Darkhunt Inspect: reference

All commands and options. Start with the [README](../README.md).

- [Options for a server](#options-for-a-server)
- [Options for one application folder](#options-for-one-application-folder)
- [Which servers belong together](#which-servers-belong-together)
- [Options for a cluster](#options-for-a-cluster)
- [Rights in a cluster](#rights-in-a-cluster)
- [Options for a container image](#options-for-a-container-image)
- [Exit codes](#exit-codes)
- [The JSON file](#the-json-file)
- [Install by hand](#install-by-hand)
- [A shorter command](#a-shorter-command)
- [Update](#update)
- [Uninstall](#uninstall)
- [Install a certain release, or into another folder](#install-a-certain-release-or-into-another-folder)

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
`.exe` from the quick start.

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
are all in this one file. The replaced file from the example in the README, shortened:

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

## Install by hand

For a server without internet, or if you don't want to run our script.

**With the script on another computer:** run the install script from the [quick start](../README.md#quick-start) on another
computer with the same system and processor. It checks the signature. Then copy the program to the server.

**Without the script**, on any computer with internet: download the program, `SHA256SUMS` and `SHA256SUMS.sig` from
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
