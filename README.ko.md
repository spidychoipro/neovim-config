# Neovim 설정

[![Neovim](https://img.shields.io/badge/Neovim-0.12.2-57A143?logo=neovim&logoColor=white)](https://neovim.io/)
[![Plugin manager](https://img.shields.io/badge/plugin%20manager-lazy.nvim-2f81f7)](https://github.com/folke/lazy.nvim)
[![Healthcheck](https://img.shields.io/badge/healthcheck-passing-brightgreen)](./docs/troubleshooting.md#health-checks)
[![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20Linux-blue)](./README.md#requirements)
[![License](https://img.shields.io/badge/license-not%20specified-lightgrey)](./README.md#license)

[English README](./README.md) · [설치](./docs/installation.md) · [사용법](./docs/usage.md) · [커스터마이징](./docs/customization.md) · [단축키](./docs/keymaps.md) · [구조](./docs/architecture.md) · [문제 해결](./docs/troubleshooting.md)

빠르고 예측 가능한 IDE 스타일 Neovim 설정입니다. Python, Lua, Bash, PowerShell, C, C++ 개발을 중심으로 LSP, inline diagnostics, 외부 터미널 실행, Windows 친화적인 작업 흐름을 제공합니다.

이 설정은 Neovim을 편집의 중심으로 사용하되, 프로그램 실행은 실제 외부 터미널에서 처리하도록 설계되었습니다.

## 주요 기능

| 영역 | 내용 |
| --- | --- |
| 언어 도구 | Python, Lua, Bash, PowerShell, C, C++ LSP |
| 진단 표시 | E/W/I/H sign과 `tiny-inline-diagnostic.nvim` inline 메시지 |
| 실행 흐름 | `<leader>r`로 현재 파일을 외부 터미널에서 실행 |
| Windows 지원 | PowerShell 7 또는 기본 Windows PowerShell, Windows Terminal, Mason 경로, `.ps1` 종료 처리 |
| 탐색 | Telescope, Neo-tree, Trouble, Gitsigns, which-key, `flash.nvim` |
| 편집 보조 | yank 알림과 `yanky.nvim` 기반의 쉬운 yank 기록 |
| 디버깅/작업 | `nvim-dap`, `dap-ui`, `overseer.nvim` |
| 세션 | `auto-session` 자동 저장, 수동 복구 |
| 최신 API | Neovim 0.12 기준 Tree-sitter, LSP, diagnostic, `vim.uv` 사용 |
| 로컬 커스터마이징 | git에 올라가지 않는 `lua/user.lua` override 지원 |

## 미리보기

![Clean startup dashboard](assets/startup.png)

![Python LSP diagnostics](assets/lsp-python.png)

![External run workflow](assets/external-run.png)

![Which-key leader popup](assets/which-key.png)

![Telescope file search](assets/telescope.png)

## 요구 사항

| 도구 | 용도 | 설치 |
| --- | --- | --- |
| Neovim | 편집기 | `winget install Neovim.Neovim` |
| Git | 플러그인 설치, bash/grep 도구 | `winget install Git.Git` |
| PowerShell 7 (또는 Windows PowerShell) | 외부 실행기, 플러그인 지원 | `winget install Microsoft.PowerShell` |
| Windows Terminal | 외부 실행기 터미널 | `winget install Microsoft.WindowsTerminal` |
| ripgrep | Telescope `live_grep` 검색 | `winget install BurntSushi.ripgrep.MSVC` |
| `fd` | Telescope `find_files` 가속 | `winget install sharkdp.fd` |
| LLVM / `clangd` | C/C++ LSP, 컴파일, 포맷 | `winget install LLVM.LLVM` |
| `make` | Tree-sitter 파서 컴파일 | `winget install ezwinports.make` |
| Zig | Zig LSP 및 빌드 지원 | `winget install zig.zig` |
| 7-Zip | 파일 압축 지원 | `winget install 7zip.7zip` |
| Node.js / npm | LSP 서버 런타임 | [nodejs.org](https://nodejs.org/) |
| Python | Python LSP, formatter, debugger | [python.org](https://www.python.org/) |

한 방에 설치 (관리자 PowerShell):

```powershell
winget install Git.Git Microsoft.PowerShell Microsoft.WindowsTerminal BurntSushi.ripgrep.MSVC sharkdp.fd ezwinports.make LLVM.LLVM 7zip.7zip zig.zig
```

Node.js와 Python은 위 공식 사이트에서 설치하는 것을 권장합니다.

## 빠른 설치

### Windows

```powershell
Rename-Item "$env:LOCALAPPDATA\nvim" "$env:LOCALAPPDATA\nvim.backup" -ErrorAction SilentlyContinue
git clone https://github.com/spidychoipro/neovim-config "$env:LOCALAPPDATA\nvim"
nvim
```

### Linux

```bash
mv ~/.config/nvim ~/.config/nvim.backup 2>/dev/null || true
git clone https://github.com/spidychoipro/neovim-config ~/.config/nvim
sudo pacman -S tree-sitter-cli   # or: npm install -g tree-sitter-cli
nvim
```

#### Linux 시스템 요구사항

| 도구 | 용도 | 설치 |
| --- | --- | --- |
| `rg` (ripgrep) | Telescope `live_grep` | `sudo pacman -S ripgrep` |
| `fd` | Telescope `find_files` 속도 향상 | `sudo pacman -S fd` |
| Git | 플러그인 설치 | `sudo pacman -S git` |
| Node.js / npm | LSP 서버 런타임 | `sudo pacman -S nodejs npm` |
| Python / pipx | Python LSP, 포매터, 디버거 | `sudo pacman -S python python-pipx` |
| `wl-copy` / `xclip` / `xsel` | 시스템 클립보드 (`"+y`, `<C-S-v>`) | `sudo pacman -S wl-clipboard` (Wayland) 또는 `xclip` (X11) |
| `make` + C 컴파일러 | Tree-sitter 파서 / LuaSnip jsregexp 컴파일 (선택) | `sudo pacman -S base-devel` |

클립보드 도구가 없어도 설정은 정상적으로 뜨지만 unnamed 레지스터를 쓰고 `<C-S-v>` 시스템 붙여넣기 매핑은 비활성화됩니다. `make`/컴파일러가 없으면 파서 컴파일을 건너뜁니다.

나머지는 `mason-tool-installer`가 자동 설치합니다(`lua/plugins/lsp-config.lua`에 정의됨): `lua-language-server`, `basedpyright`, `bash-language-server`, `clangd`, `clang-format`, `debugpy`, `codelldb`, `black`, `isort`, `stylua`, `shellcheck`, `shfmt`, `tree-sitter-cli`. Mason의 `bin/`은 `PATH`에 자동으로 추가되므로 포매터/린터(`:Format`은 conform.nvim, lint는 nvim-lint)도 함께 동작합니다.

LSP/도구가 누락된 경우(예: 자동완성이나 진단이 안 되는 경우) Neovim 안에서 설치를 강제하세요:

```vim
:MasonToolsInstallSync
```

> ⚠️ `ensure_installed` 목록에 `wget`을 추가하지 마세요. `wget`은 Mason 패키지가 아닙니다(시스템 도구). 추가하면 `Cannot find package "wget"` 오류로 설치가 중단됩니다.

> ⚠️ PATH 구분자 로직은 `lua/utils/mason.lua`의 `path_sep()`/`prepend_to_path()`로 중앙화되어 `lsp-config.lua`, `vim-options.lua`, `treesitter.lua`가 함께 사용합니다. 리눅스에선 `:`, 윈도우에선 `;`을 자동으로 선택합니다. 원래 `lsp-config.lua`는 `;`(Windows 구분자)을 하드코딩해 리눅스의 `conform.nvim`/`nvim-lint`가 도구를 찾지 못하고 조용히 실패했습니다 — 도구는 설치됐는데 "missing"으로 표시되는 증상입니다.

### WSL (Bash 또는 Zsh)

WSL에서는 터미널 응답 필터를 `init.lua`보다 먼저 불러와야 합니다. 설정을 복제한 다음 현재 셸 설정에 시작 래퍼를 설치하세요.

```bash
mv ~/.config/nvim ~/.config/nvim.backup 2>/dev/null || true
git clone https://github.com/spidychoipro/neovim-config ~/.config/nvim

if [ -n "${ZSH_VERSION:-}" ]; then
  rc_file="${ZDOTDIR:-$HOME}/.zshrc"
else
  rc_file="$HOME/.bashrc"
fi

if ! grep -Fq '# Neovim WSL DA1 startup filter' "$rc_file" 2>/dev/null; then
  cat >> "$rc_file" <<'EOF'

# Neovim WSL DA1 startup filter
nvim() {
  command nvim \
    --cmd 'lua dofile(vim.fn.stdpath("config") .. "/lua/utils/wsl-terminal.lua")' \
    "$@"
}
EOF
fi

exec "$SHELL" -l
```

새 셸 프롬프트가 나타나면 `nvim`을 실행하세요. Windows와 일반 Linux에서는 이 래퍼가 필요하지 않습니다.

첫 실행 시 `lazy.nvim`이 자동으로 bootstrap됩니다. 자세한 내용은 [docs/installation.md](./docs/installation.md)를 참고하세요.

## 자주 쓰는 단축키

| 단축키 | 동작 |
| --- | --- |
| `<leader>r` | 현재 파일 외부 터미널 실행 |
| `<leader>f` | 현재 파일 포맷 |
| `<C-p>` | 파일 검색 |
| `<leader>/` | 프로젝트 텍스트 검색 |
| `<C-n>` | 파일 탐색기 열기 |
| `<leader>hh` | 대시보드로 돌아가기 |
| `<leader>j` | Flash로 빠르게 이동 |
| `<leader>p` | yank 기록 열기 |
| `<leader>xx` | Trouble 진단 목록 |
| `<leader>ll` | inline diagnostics 토글 |
| `<leader>ld` | 다음 파일까지 inline diagnostics 끄기 |
| `<leader>uk` | screenkey 토글 |
| `<leader>uo` | 다음 파일까지 screenkey 끄기 |

전체 단축키는 [docs/keymaps.md](./docs/keymaps.md)에 정리되어 있습니다.

## 문서

| 문서 | 내용 |
| --- | --- |
| [Installation](./docs/installation.md) | 설치, 백업, 플랫폼별 준비 |
| [Usage](./docs/usage.md) | 일상적인 사용 흐름 |
| [Customization](./docs/customization.md) | 공유 설정 파일을 직접 고치지 않는 로컬 설정 |
| [Keymaps](./docs/keymaps.md) | 전체 단축키 |
| [Architecture](./docs/architecture.md) | 디렉터리 구조와 모듈 역할 |
| [Troubleshooting](./docs/troubleshooting.md) | healthcheck와 문제 해결 |
| [Contributing](./CONTRIBUTING.md) | 변경 시 지켜야 할 기준 |

## 커스터마이징

개인 장비별 설정은 `lua/user.lua`에 둘 수 있습니다. 이 파일은 git에서 무시되므로 공유 저장소의 기본 설정을 바꾸지 않고도 자기 환경에 맞게 조정할 수 있습니다.

시작 예시는 [examples/user.lua](./examples/user.lua)에 있고, 자세한 설명은 [docs/customization.md](./docs/customization.md)에 있습니다.

## 저장소 구조

```text
.
|-- init.lua                  # lazy.nvim bootstrap
|-- lua/
|   |-- config/               # 기본값과 로컬 설정 loader
|   |-- vim-options.lua       # 기본 옵션과 공통 단축키
|   |-- plugins/              # 플러그인 설정
|   |-- utils/                # 실행기와 virtualenv helper
|   `-- overseer/template/    # 작업 템플릿
|-- assets/                   # README 이미지
|-- docs/                     # 문서
|-- examples/                 # 복사해서 쓰는 로컬 설정 예시
|-- lazy-lock.json            # 플러그인 잠금 파일
`-- pyrightconfig.json        # Python workspace 제외 설정
```

## Healthcheck

업데이트 후에는 아래 명령으로 상태를 확인하세요.

```vim
:checkhealth
:checkhealth vim.deprecated vim.lsp nvim-treesitter screenkey lazy
```

현재 로컬 검증 기준으로 설정 소유 deprecated API 경고는 없습니다.

## 라이선스

현재 저장소에는 `LICENSE` 파일이 포함되어 있지 않습니다. 라이선스가 추가되기 전까지 권리는 저장소 소유자에게 있습니다.
