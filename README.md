# Darkhunt Inspect

[![Latest release](https://img.shields.io/github/v/release/darkhunt-security/darkhunt-inspect-installer?label=latest%20release)](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest)

Lists what is on a Windows or Linux server: services, scheduled tasks, installed
programs, running programs, and the library versions in each application folder. On
Windows also the IIS sites. Run it before an upgrade, or when support asks which version
a server has.

It can also list what runs in a [Kubernetes cluster](#kubernetes-and-rancher), with or
without Rancher.

It is one program file. It writes an HTML page and a JSON file into a folder you choose.
Nothing is uploaded, and nothing on the server or in the cluster is changed.

![The first page of a report: Windows version, memory, disks, and DLLs found in more than one version](docs/report.png)

## Windows, Linux and Mac

| | A whole server | One application folder | Kubernetes cluster |
|---|---|---|---|
| **Windows** Server 2016 or later, 64-bit | yes | yes | yes |
| **Linux** 64-bit, Intel, AMD or ARM | yes | yes | yes |
| **Mac** with Apple silicon, macOS 12 or later | no | yes | yes |

## Install and run

**Windows** (PowerShell, started as administrator)

```powershell
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
& "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe" -out C:\Reports\app-1
```

The `.exe` is not signed yet, so Windows may warn about an unknown publisher.

**Linux**

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
sudo ~/.local/bin/darkhunt-inspect -out ~/reports/app-1
```

**Mac**

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
~/.local/bin/darkhunt-inspect snapshot -root ~/my-app -out ~/reports/my-app
```

This reports on the folder `~/my-app`. For a cluster see [Kubernetes and Rancher](#kubernetes-and-rancher).

On a server without administrator rights or `sudo` you still get a report, but the system
hides some of the details.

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

## The report

| File | What it is for |
|---|---|
| `inventory.html` | Open it in a browser. It works without internet. |
| `inventory.cdx.json` | The same data for other tools, in [CycloneDX 1.7](https://cyclonedx.org) format. |

Anything that could not be read is listed under "Collection gaps" with the reason.

### Example

This is a test server with made-up applications. The package list of `gateway`
(`.deps.json`) says that `MadeUp.Shared.dll` is version 9.5.0. The file in the folder is
9.5.3: somebody replaced it.

![The gateway application: each DLL with its file version, the version in .deps.json, its signature and the program that uses it](docs/application.png)

The same file in `inventory.cdx.json`, shortened:

```json
{
  "type": "file",
  "name": "gateway/MadeUp.Shared.dll",
  "version": "9.5.3.0",
  "hashes": [
    { "alg": "SHA-256", "content": "f68dbf80230b18fe436a4e897f2295bb3fdac7ca86f02cbcc239696ee81a653d" }
  ],
  "properties": [
    { "name": "darkhunt:inspect:assembly:version", "value": "9.5.0.0" },
    { "name": "darkhunt:inspect:signature:state", "value": "not-signed" }
  ]
}
```

## What is in a report

| In the report | Not in the report |
|---|---|
| Names and versions of programs, services, tasks and IIS sites | Passwords, keys and connection strings |
| Names, sizes and checksums of application files | What is written in those files |
| System version, processor, memory and disk space | Names of the server and its users |
| Which products the applications use, such as SQL Server | Web addresses, full folder paths, program arguments |

There are also two codes that stay the same in every report of a server, so that you can
tell servers apart. They don't show the server's real ID.

Look through the page before you send it to somebody. If a service or folder name says
too much, make the report again with `-redact <word>`, and that word is removed.

## Options

| Option | What it does |
|---|---|
| none | Shows which application folders it finds. Writes nothing. |
| `-out <folder>` | Writes the report there, outside the application folders. The tool creates the folder. If it already has a report, the new one goes into a folder beside it, with the time in its name. |
| `-root cms=<folder>` | Adds an application folder it missed, under the name `cms`. |
| `-only` | Inspects just the folders you name with `-root`. |
| `-node <name>` | Your own name for this server, shown at the top of the page. |
| `-redact <word>` | Removes this word from the report. |

## Kubernetes and Rancher

Run this on your own computer, not in the cluster. You need the access file of the cluster
(kubeconfig). In Rancher you can download it on the page of the cluster.

**Windows**

```powershell
& "$env:LOCALAPPDATA\Programs\darkhunt-inspect\darkhunt-inspect.exe" cluster -kubeconfig C:\access.yaml -name staging -out C:\Reports\staging
```

**Linux and Mac**

```bash
~/.local/bin/darkhunt-inspect cluster -kubeconfig ~/access.yaml -name staging -out ~/reports/staging
```

You get the same two files. For every application in the cluster the page shows:

- the image it should run, and the one that each pod really runs
- its earlier revisions that the cluster still keeps, with their images and what changed
  from one to the next
- its Helm release, and when Helm last changed it
- restarts, health checks, and CPU and memory settings
- its storage, and the services and addresses that lead to it

This one is from a test cluster with a made-up shop. The image was changed once, from
3.7 to 3.6:

![The stock application: its image, its pod, and the two revisions that the cluster keeps](docs/cluster.png)

The report has the names of applications, pods, images, variables and secrets. It never
has the values of variables or secrets, and the tool does not ask the cluster for secrets.
Names and addresses of the cluster's machines are not in it either.

| Option | What it does |
|---|---|
| `-out <folder>` | Writes the report there. Without it you see only a summary. |
| `-kubeconfig <file>` | The access file. Without it the tool uses the same one as `kubectl`. |
| `-context <name>` | Which cluster, if the access file has more than one. |
| `-name <name>` | Your own name for the cluster, shown at the top of the page. |
| `-redact <word>` | Removes this word from the report. |
| `-anonymous` | Replaces the names in the report with aliases such as `workload-…`. The screen shows which alias is which application; keep that list. Names of official Docker images and of Kubernetes itself stay. |
| `-packages` | Also lists the packages inside the images. It downloads the images for that, so it takes minutes. Not together with `-anonymous`. |
| `-config-codes` | Gives each config map a code. The same content has the same code, so you can compare two clusters. |
| `-no-update-check` | Does not ask github.com for a newer version of the tool. |

## A server without internet

On another computer, download two files from
[Releases](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases) and
copy them to the server: `SHA256SUMS`, and the program.

| Server | Program |
|---|---|
| Windows | `darkhunt-inspect-windows-amd64.exe` |
| Linux, Intel or AMD | `darkhunt-inspect-linux-amd64` |
| Linux, ARM | `darkhunt-inspect-linux-arm64` |

Then open the folder with both files, check the download and run it.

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

## Update

Gets the newest release from GitHub and replaces the program. If something goes wrong,
the old version stays. A report on a server uses no network, so it can't tell you
about a newer release. `cluster` connects to your cluster, and with `-packages` also to the
registries of its images. It also asks github.com for the newest release and tells you if
there is one. Nothing about you or the cluster is sent there.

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
