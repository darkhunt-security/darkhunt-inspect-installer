# Darkhunt Inspect

Shows which applications, components and versions are installed and running on a
Windows server.

- One program file. No service, no runtime and no settings are installed.
- It only reads. It sends nothing: the reports stay on your server until you share them.
- It never asks for administrator rights. Without them, it lists what Windows did not let it see.

> **Early version.** The `.exe` is not signed yet, so Windows may warn about an
> unknown publisher. Check it against `SHA256SUMS`, as shown below.

## Get it

In PowerShell:

```powershell
irm https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.ps1 | iex
```

This downloads the program, checks its checksum and puts it into
`%LOCALAPPDATA%\Programs\darkhunt-inspect`.

**The server has no internet?** On another computer, download
`darkhunt-inspect-windows-amd64.exe` and `SHA256SUMS` from
[Releases](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases),
copy both to the server and compare the two values:

```powershell
(Get-FileHash .\darkhunt-inspect-windows-amd64.exe).Hash
Get-Content .\SHA256SUMS
```

Linux and macOS (application folders only):

```bash
curl -fsSL https://raw.githubusercontent.com/darkhunt-security/darkhunt-inspect-installer/main/install.sh | bash
```

Options, as environment variables: `DARKHUNT_INSPECT_VERSION` for a fixed release,
`INSTALL_DIR` for another folder.

## Use it

See which application folders the server has. This writes nothing:

```powershell
.\darkhunt-inspect.exe server
```

Write the report. It covers the server and every folder from the first command, and must
be written outside those folders:

```powershell
mkdir C:\Reports\app-1
.\darkhunt-inspect.exe server -out C:\Reports\app-1
```

Add a folder with `-root cms=D:\Apps\CMS`. With `-only` just the folders you name are
inspected.

You get two files with the same content: `inventory.html` to read, and
`inventory.cdx.json` for other tools, an OBOM in the open standard CycloneDX 1.7.

Open `inventory.html` first. “Not collected” says what could not be read, and why.
The report holds facts only: no comparison, score or advice. For a full report, start PowerShell as administrator.

## Update it

```powershell
.\darkhunt-inspect.exe update
```

This asks github.com for the newest release, checks its checksum and replaces the program.
On any error the old program stays. `update -check` only tells whether there is a newer one.

It never updates by itself: a report makes no connection at all, and a server without
internet needs none. There, copy a new release by hand as shown above.

## What is never in a report

File contents, configuration values, connection strings, passwords, program arguments,
computer and account names, web addresses and full folder paths. Please still read
the page before you share it.

## Remove it

Delete `darkhunt-inspect.exe`, and `darkhunt-inspect.exe.old` if an update left it. There is nothing
else to clean up.

## Needs

Windows Server 2016 or newer, 64 bit.
