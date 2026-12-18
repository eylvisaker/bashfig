Bashfig
=======

A colorful configuration for bash and vim, intended for dark background. I created this
because I find the default color scheme to somewhat difficult to read, especially on
Ubuntu on Windows Subsystem for Linux (dark blue directories on a black background?!)

Features
--------

* A high contrast configuration for a dark background.
* Case-insensitive tab completion
* When working with git, status of your working branch is shown.

To install:
````
git checkout https://github.com/eylvisaker/bashfig
cd ~/bashfig
./install.sh
source ~/.bashrc
````

The installer copies the settings to `~/.bashfig/bashrc` and `~/.bashfig/vimrc` and appends a
small marked block to `~/.bashrc` and `~/.vimrc` that sources them; your existing settings are
left in place. Running `./install.sh` again reinstalls cleanly (it uninstalls first), and it
also migrates older versions of bashfig that overwrote `~/.bashrc`.

To uninstall:
````
cd ~/bashfig
./uninstall.sh
rm -rf ~/bashfig
cd ~
````

Tips
----

If the terminal prompt looks weird because it's not handling UTF-8 characters correctly, to fix it, try this command
````
dpkg-reconfigure locales
````


