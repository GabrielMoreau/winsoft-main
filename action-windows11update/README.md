# Windows11Update (Action) - Windows 10 or 11 update

**Warning:** This package (script) has been tested on a few computers!
So far, it has worked every time.
It essentially performs the same function as Windows Update and accepts all updates.


To compile the package, simply type `make` in a terminal.
If you’re compiling the package on Debian Linux (this is the easiest method), you’ll need the following packages:

```bash
apt install coreutils grep sed gawk file perl make curl zip pev
```

The script returns several different values as its exit code:

* 0 - Installation successful or no updates
* 1 - Search failed
* 2 - Download failed
* 3 - One or more installations failed
* 99 - Unexpected error
