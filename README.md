一键生成空Latex文档，在云端直接创建私有GitHub仓库，并进行第一次提交。

### 前置准备：安装 GitHub CLI

在你的终端中，你需要先安装并登录 `gh` 工具（如果你还没装的话）：

```bash
# 1. 安装 (以 Ubuntu/Debian 为例)
type -p curl >/dev/null || (sudo apt update && sudo apt install curl -y)
curl -fsSL https://cli.github.com/packages/githubcli-archive-keyring.gpg | sudo dd of=/usr/share/keyrings/githubcli-archive-keyring.gpg \
&& sudo chmod go+r /usr/share/keyrings/githubcli-archive-keyring.gpg \
&& echo "deb [arch=$(dpkg --print-architecture) signed-by=/usr/share/keyrings/githubcli-archive-keyring.gpg] https://cli.github.com/packages stable main" | sudo tee /etc/apt/sources.list.d/github-cli.list > /dev/null \
&& sudo apt update \
&& sudo apt install gh -y

# 2. 登录 (按提示操作，选 GitHub.com -> SSH -> Paste an authentication token 或 Browser login)
gh auth login
```

### 自动化脚本 (`latex-git-start.sh`)

你可以把 `./latex-git-start.sh` 的代码保存，放在你的 `~/bin` 或者任何 `$PATH` 路径下。

### 如何使用这个脚本

1. **创建脚本文件**：
```bash
nano ~/latex-git-start.sh
# 把上面的代码粘贴进去，然后按 Ctrl+O 保存，Ctrl+X 退出
```

2. **赋予执行权限**：
```bash
chmod +x ~/latex-git-start.sh
```

3. **设置别名（可选）**：
为了让你在任何地方输入一个简单的命令就能调用，建议在你的 `~/.bashrc` 或 `~/.zshrc` 里加一行 alias：
```bash
# 编辑配置文件
nano ~/.bashrc

# 在最后一行添加：
alias gstart="your-path/latex-git-start.sh"
```

然后执行 `source ~/.bashrc` 或者 `source ~/.zshrc` 生效。

4. **实际操作**：
以后你在终端里写作业或项目时：
```bash
mkdir homework-1
cd homework-1
# ... 写了一些代码 ...

# 直接运行
gstart

# 或直接初始化指定文件夹（支持相对路径或绝对路径）
gstart ../homework-2
```

它就会自动帮你把一切都搞定，你直接去 GitHub 网页就能看到代码了。
