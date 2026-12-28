# Security policy

## Report a vulnerability

**Please don't open a public issue.** Write to **security@darkhunt.ai** with:

- what is wrong, and how to repeat it
- the output of `darkhunt-inspect version`, and the system it ran on
- what somebody could do with it

Don't attach a report of a real server. A small made-up example is best.
We acknowledge reports within 48 hours and tell you when a fix is out.

## What belongs here

- the program `darkhunt-inspect`, its install scripts and its update
- a report that contains something it should not, such as a password
- a release whose checksum or signature is wrong

A vulnerability in a package that a report lists on your server is not one of Darkhunt Inspect.
Please tell the makers of that package.

## Supported versions

Fixes go into the newest [release](https://github.com/darkhunt-security/darkhunt-inspect-installer/releases/latest).
Older versions get none, so please update first.
