# Darkhunt Inspect

Lists what is on a Windows server: IIS sites, services, scheduled tasks, installed
programs, and the DLL versions in each application folder. Run it before an upgrade, or
when support asks which version a server has.

It is a single `.exe` that writes an HTML page and a JSON file into a folder you choose.
Nothing is uploaded and nothing on the server is changed.

The `.exe` is not signed yet, so Windows may warn about an unknown publisher.

## Install

In PowerShell:

```powershell
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
```

The script checks the download against `SHA256SUMS` and puts the program into
`%LOCALAPPDATA%\Programs\darkhunt-inspect`.

If the server has no internet, download `darkhunt-inspect-windows-amd64.exe` and
`SHA256SUMS` from [Releases](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases)
on another computer and copy them over. These two values must match:

```powershell
(Get-FileHash .\darkhunt-inspect-windows-amd64.exe).Hash
Get-Content .\SHA256SUMS
```

On Linux and macOS it can only inspect application folders:

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
```

Set `DARKHUNT_INSPECT_VERSION` to install a certain release, or `INSTALL_DIR` to use
another folder.

## Run

Start PowerShell as administrator. Without administrator rights you still get a report,
but Windows hides some of the details.

To see which application folders it finds, without writing a report:

```powershell
cd $env:LOCALAPPDATA\Programs\darkhunt-inspect
.\darkhunt-inspect.exe server
```

To write the report:

```powershell
mkdir C:\Reports\app-1
.\darkhunt-inspect.exe server -out C:\Reports\app-1
```

The report folder can't be inside one of the application folders.

If it misses an application, name the folder yourself: `-root cms=D:\Apps\CMS`. Add
`-only` to inspect just the folders you name.

Open `inventory.html` in a browser. `inventory.cdx.json` has the same data in
[CycloneDX 1.7](https://cyclonedx.org) format for other tools. Anything that could not be
read is listed under "Not collected" with the reason.

## Before you share a report

Reports leave out file contents, configuration values, connection strings, passwords,
program arguments, computer and account names, web addresses and full folder paths. Read
the page yourself before you send it to anyone.

## Update

```powershell
.\darkhunt-inspect.exe update
```

This downloads the newest release from GitHub and replaces the program. If something goes
wrong, the old version stays. `update -check` only tells you whether there is a newer one.

`update` is the only command that uses the internet.

## Uninstall

Delete `darkhunt-inspect.exe`. After an update there may also be a
`darkhunt-inspect.exe.old`.

## Requirements

Windows Server 2016 or later, 64-bit.
