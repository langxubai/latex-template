#!/bin/bash

# 颜色定义，为了好看
GREEN='\033[0;32m'
RED='\033[0;31m'
NC='\033[0m' # No Color

usage() {
    echo "用法: $(basename "$0") [目标文件夹]"
    echo "不提供目标文件夹时，初始化当前目录。"
}

if [ "$#" -gt 1 ]; then
    echo -e "${RED}错误: 最多只能指定一个目标文件夹。${NC}"
    usage
    exit 1
fi

if [ "${1:-}" = "-h" ] || [ "${1:-}" = "--help" ]; then
    usage
    exit 0
fi

TARGET_DIR="${1:-.}"
if [ ! -d "$TARGET_DIR" ]; then
    echo -e "${RED}错误: 目标文件夹不存在或不是目录: $TARGET_DIR${NC}"
    exit 1
fi

if ! cd -- "$TARGET_DIR"; then
    echo -e "${RED}错误: 无法进入目标文件夹: $TARGET_DIR${NC}"
    exit 1
fi

# 1. 检查必备依赖: git 和 gh (GitHub CLI)
if ! command -v git &> /dev/null; then
    echo -e "${RED}错误: 未安装 git，请先安装。${NC}"
    exit 1
fi

if ! command -v gh &> /dev/null; then
    echo -e "${RED}错误: 未安装 GitHub CLI (gh)，请先安装。\n(参考: https://cli.github.com/ 或 'brew install gh')\n安装后请运行 'gh auth login' 登录。${NC}"
    exit 1
fi

# 2. 获取目标文件夹名称作为仓库名
REPO_NAME=$(basename "$PWD")

# 检查名字是否带空格并提示用户
if [[ "$REPO_NAME" == *" "* ]]; then
    echo -e "${RED}警告: 当前文件夹名称包含空格 ('$REPO_NAME')。${NC}"
    echo -e "GitHub 会自动将空格替换为连字符 (-)。"
    read -p "是否继续？(y/N): " choice
    case "$choice" in 
        y|Y|yes|Yes ) 
            echo -e "${GREEN}==> 继续执行...${NC}"
            ;;
        * ) 
            echo -e "${RED}操作已取消。请重命名文件夹后重试。${NC}"
            exit 1
            ;;
    esac
fi

echo -e "${GREEN}==> 开始初始化项目: $REPO_NAME${NC}"

# 3. 检查是否已经是 git 仓库 (包括父文件夹或子文件夹)
if git rev-parse --is-inside-work-tree >/dev/null 2>&1; then
    echo -e "${RED}错误: 当前目录或其父文件夹已经处于一个 Git 仓库中。${NC}"
    exit 1
fi

# 寻找内部是否已经包含其他的 Git 仓库，深度为 3 层
if find . -mindepth 1 -maxdepth 3 -name ".git" -type d | grep -q ".*\.git"; then
    echo -e "${RED}错误: 当前目录内部（子文件夹中）已经存在 Git 仓库。请解决嵌套仓库的问题。${NC}"
    exit 1
fi

# 4. 初始化 git
git init
# 这里的 -b main 是为了确保主分支叫 main 而不是 master
git checkout -b main 2>/dev/null || git symbolic-ref HEAD refs/heads/main

# 4.1. 创建 .gitignore (如果不存在)
# 针对 LaTeX, Python, OS 垃圾文件做了优化
if [ ! -f ".gitignore" ]; then
    echo -e "${GREEN}==> 创建 .gitignore 文件...${NC}"
    cat <<EOF > .gitignore
# OS files
.DS_Store
Thumbs.db

# LaTeX
*.aux
*.log
*.out
*.toc
*.fls
*.fdb_latexmk
*.synctex.gz
*.pdf
*.bbl
*.blg
*.bcf
*.xml
*-blx.bib
*.run.xml

# Python
__pycache__/
*.py[cod]
venv/
.env

#Integation
.overleaf/

# Editor
.vscode/
.idea/
EOF
else
    echo -e "${GREEN}==> .gitignore 已存在，跳过创建。${NC}"
fi

# 4.2. 创建 latex-physics.sty (如果不存在)
# 针对 LaTeX 物理宏包做了优化
if [ ! -f "latex-physics.sty" ]; then
    echo -e "${GREEN}==> 创建 latex-physics.sty 文件...${NC}"
    cat <<EOF > latex-physics.sty
\NeedsTeXFormat{LaTeX2e}
\ProvidesPackage{latex-physics}[2026/03/12 v1.0 Custom Physics Macros and Environments]

% 语言选项:
%   \usepackage[english]{latex-physics}  % 默认英文
%   \usepackage[chinese]{latex-physics}  % 中文定理名并加载 ctex
\RequirePackage{iftex}
\newif\ifLP@chinese
\LP@chinesefalse

\DeclareOption{english}{\LP@chinesefalse}
\DeclareOption{chinese}{\LP@chinesetrue}
\DeclareOption{cn}{\LP@chinesetrue}
\DeclareOption{zh}{\LP@chinesetrue}
\DeclareOption*{%
  \PackageWarning{latex-physics}{Unknown option '\CurrentOption'}%
}
\ExecuteOptions{english}
\ProcessOptions\relax

% 编码支持
\ifPDFTeX
  \RequirePackage[utf8]{inputenc}
  \RequirePackage[T1]{fontenc}
\fi
\ifLP@chinese
  \RequirePackage[UTF8,fontset=fandol]{ctex}
\fi

% 引入依赖
\RequirePackage{amsmath}
\RequirePackage{amssymb}
\RequirePackage{bbm}
\RequirePackage{mathtools}
\RequirePackage{physics}
\RequirePackage{braket}
\RequirePackage{graphicx}
\RequirePackage{xcolor}
\RequirePackage{amsthm}
\RequirePackage[colorlinks=true, linkcolor=blue, citecolor=red]{hyperref}

% 定义定理环境
\ifLP@chinese
  \theoremstyle{plain}
  \newtheorem{theorem}{定理}[section]
  \newtheorem{lemma}[theorem]{引理}
  \newtheorem{proposition}[theorem]{命题}
  \newtheorem{corollary}[theorem]{推论}

  \theoremstyle{definition}
  \newtheorem{definition}{定义}[section]
  \newtheorem{example}{例}[section]

  \theoremstyle{remark}
  \newtheorem{remark}{注}
\else
  \theoremstyle{plain}
  \newtheorem{theorem}{Theorem}[section]
  \newtheorem{lemma}[theorem]{Lemma}
  \newtheorem{proposition}[theorem]{Proposition}
  \newtheorem{corollary}[theorem]{Corollary}

  \theoremstyle{definition}
  \newtheorem{definition}{Definition}[section]
  \newtheorem{example}{Example}[section]

  \theoremstyle{remark}
  \newtheorem{remark}{Remark}
\fi

% 自定义命令
\providecommand{\mH}{\mathcal{H}}
\providecommand{\eff}{\mathrm{eff}}
\providecommand{\dd}{}
\renewcommand{\dd}{\mathrm{d}}

\endinput % 标记宏包文件结束
EOF
else
    echo -e "${GREEN}==> latex-physics.sty 已存在，跳过创建。${NC}"
fi

# 4.3. 创建 references.bib (如果不存在)
if [ ! -f "references.bib" ]; then
    echo -e "${GREEN}==> 创建 references.bib 文件...${NC}"
    cat <<EOF > references.bib
@article{einstein1905,
  title={Zur Elektrodynamik bewegter K{\"o}rper},
  author={Einstein, Albert},
  journal={Annalen der Physik},
  volume={322},
  number={10},
  pages={891--921},
  year={1905},
  publisher={Wiley Online Library}
}
EOF
else
    echo -e "${GREEN}==> references.bib 已存在，跳过创建。${NC}"
fi

# 4.4. 创建 main.tex (如果不存在)
if [ ! -f "main.tex" ]; then
    echo -e "${GREEN}==> 创建 main.tex 文件...${NC}"
    cat <<EOF > main.tex
\documentclass[12pt, a4paper]{article}
\usepackage{latex-physics}

\usepackage[style=numeric, sorting=none]{biblatex}
\addbibresource{references.bib}

\title{Document Title}
\author{Author Name}
\date{\today}

\begin{document}

\maketitle

\begin{abstract}
This is a basic LaTeX project initialized by the script. 
% You can use citations like \cite{einstein1905}.
\end{abstract}

\section{Introduction}
Start writing here. 

% \printbibliography

\end{document}
EOF
else
    echo -e "${GREEN}==> main.tex 已存在，跳过创建。${NC}"
fi

# 关于Latex make 和对应 VS code 配置文件已被注释
# # 4.5. 创建 .latexmkrc (可选，用于自动化编译配置)
# if [ ! -f ".latexmkrc" ]; then
#     echo -e "${GREEN}==> 创建 .latexmkrc 文件...${NC}"
#     cat <<EOF > .latexmkrc
# \$pdf_mode = 1;       # 1 表示使用 pdflatex 编译，4 可用 xelatex
# \$bibtex_use = 2;     # 告诉 latexmk 自动处理文献编译
# \$out_dir = 'build'; # 将生成的中间文件统一输出到 build 目录中
# EOF
# else
#     echo -e "${GREEN}==> .latexmkrc 已存在，跳过创建。${NC}"
# fi

# # 4.6. 创建 .vscode/settings.json (用于 VSCode LaTeX Workshop)
# if [ ! -d ".vscode" ]; then
#     mkdir .vscode
# fi
# if [ ! -f ".vscode/settings.json" ]; then
#     echo -e "${GREEN}==> 创建 .vscode/settings.json 文件...${NC}"
#     cat <<EOF > .vscode/settings.json
# {
#     "latex-workshop.latex.outDir": "%DIR%/build",
#     "latex-workshop.latex.recipe.default": "latexmk (pdflatex)"
# }
# EOF
# else
#     echo -e "${GREEN}==> .vscode/settings.json 已存在，跳过创建。${NC}"
# fi

# 5. 使用 GitHub CLI 创建远程仓库并关联
# --private 表示创建私有仓库，如果想公开请改为 --public
# --source=. 表示使用当前目录作为源码
# --remote=origin 自动关联远程地址
echo -e "${GREEN}==> 正在 GitHub 上创建私有仓库 '$REPO_NAME'...${NC}"
gh repo create "$REPO_NAME" --private --source=. --remote=origin

if [ $? -ne 0 ]; then
    echo -e "${RED}创建远程仓库失败 (可能名字冲突?)，请检查错误信息。${NC}"
    exit 1
fi

# 6. 首次提交并推送
echo -e "${GREEN}==> 正在进行首次提交...${NC}"
git add .
git commit -m "Initial commit via script"
git push -u origin main

echo -e "${GREEN}==> 大功告成！${NC}"
echo -e "仓库地址: https://github.com/$(gh api user -q .login)/$REPO_NAME"
