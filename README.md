# My dotfiles

MacOS dotfiles. 

## Installation
**Beware** that the following installation methods are intended to **modify** and **overwrite** macOS behavior and other of your configurations.
If you are only interested in setting up certain _configs_, checkout [these](https://github.com/IvanEstradaa/.dotfiles?tab=readme-ov-file#setup-certain-config) instructions.

If you later **change** `.dotfiles` directory location/name. **Update** `DOTFILES` environment variable inside `~/.zprofile` .

### Quick Install
**Before continuing**. Note that default path for `.dotfiles` will be under `~/.dotfiles` .
If you want to modify the path, run this command first with your preferred path:
```bash
export DOTFILES=$HOME/.dotfiles
```

```
sudo /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/IvanEstradaa/.dotfiles/HEAD/install.sh)" 
```

> [!IMPORTANT]
> If you haven't installed the Xcode Commmand Line Tools (such as `git`). I recommend you to use this method.


### Manual Install
Clone `.dotfiles` repository into desired directory, default `$HOME` directory. And cd into it.
```bash
git clone https://github.com/IvanEstradaa/.dotfiles.git ~/.dotfiles && cd ~/.dotfiles
```

Once inside `.dotfiles` directory, run the following command to initialize setup:
```
sudo source bootstrap.sh
```

After the previous script is done, execute `macos/setup.sh` script to change looks and behaviors of macOS:
```
sudo source macos/setup.sh
``` 

When macOS setup finishes, a pop-up will appear asking you to reboot your machine in order to make some changes take effect.


## Setup certain config 
If you only want to _setup/update_ a certain config. You can run the following **once inside** `.dotfiles` directory:
```
source bootstrap.sh setup <config_name>
```
Let `config_name` be the name of a directory inside `.dotfiles`: `aerospace`, `tmux/` or `zsh`.
If **not** specified, it will setup **all** available configs inside `.dotfiles`.

> [!NOTE]
> After running _setup_ command. If there was a previous configuration (file or directory), it will be stored inside `~/.dotfiles/old_configs/`
