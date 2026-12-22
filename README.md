# Darkhunt Inspect

Lists what is on a Windows or Linux server: services, scheduled tasks, installed
programs, running programs, and the library versions in each application folder. On
Windows also the IIS sites. Run it before an upgrade, or when support asks which version
a server has.

It is one program file for each system. It writes an HTML page and a JSON file into a
folder you choose. Nothing is uploaded and nothing on the server is changed.

## Windows

In PowerShell, started as administrator:

```powershell
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
cd $env:LOCALAPPDATA\Programs\darkhunt-inspect
mkdir C:\Reports\app-1
.\darkhunt-inspect.exe -out C:\Reports\app-1
```

The `.exe` is not signed yet, so Windows may warn about an unknown publisher.

## Linux

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
mkdir -p ~/reports/app-1
sudo ~/.local/bin/darkhunt-inspect -out ~/reports/app-1
```

## The report

Open `inventory.html` in a browser. `inventory.cdx.json` has the same data in
[CycloneDX 1.7](https://cyclonedx.org) format for other tools. Anything that could not be
read is listed under "Not collected" with the reason.

Without administrator rights or `sudo` you still get a report, but the system hides some
of the details.

## Options

| | |
|---|---|
| no option | shows which application folders it finds, writes nothing |
| `-out <folder>` | writes the report there. It can't be inside an application folder |
| `-root cms=<folder>` | adds an application folder it missed, under the name `cms` |
| `-only` | inspects just the folders you name with `-root` |

## Before you share a report

Reports leave out file contents, configuration values, connection strings, passwords,
program arguments, computer and account names, web addresses and full folder paths. They
hold two codes that tell this server apart from others; the server's own IDs can't be read
from them. Read the page yourself before you send it to anyone.

## A server without internet

Download the program for your system and `SHA256SUMS` from
[Releases](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases) on
another computer and copy them over. The checksum must match the line in `SHA256SUMS`:

```powershell
(Get-FileHash .\darkhunt-inspect-windows-amd64.exe).Hash
```

```bash
sha256sum darkhunt-inspect-linux-amd64
```

## Update and uninstall

`darkhunt-inspect update` downloads the newest release from GitHub and replaces the
program. If something goes wrong, the old version stays. It is the only command that uses
the internet.

To uninstall, delete the program file. After an update there may also be a file ending in
`.old`.

Set `DARKHUNT_INSPECT_VERSION` before installing to get a certain release, or `INSTALL_DIR`
to use another folder.

## Requirements

- Windows Server 2016 or later, 64-bit
- Linux, 64-bit, x64 or ARM
- On a Mac it can only inspect one folder: `darkhunt-inspect snapshot -root <folder> -out <folder>`
