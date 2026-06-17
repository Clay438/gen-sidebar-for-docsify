

# gen-sidebar-for-docsify

![PowerShell](https://img.shields.io/badge/PowerShell-5.1+-blue.svg)
利用系统自带命令行工具生成 **Docsify 侧边栏文件**（`_sidebar.md`)，减少工作。

将指定目录下的 Markdown 文件结构转换为Docsify侧边栏目录，支持二级分组、扁平模式、自动转义特殊字符(pwsh)。

---

## 功能

- ✅ 扫描一级子目录作为分类
- ✅ **二级分组模式**：按子目录名分组显示（默认）
- ✅ **扁平模式**：忽略子目录结构，直接列出所有 `.md` 文件
- ✅ 自动生成**相对路径链接**，使用正斜杠 ` / `，跨平台兼容
- ✅ 转义 Markdown 特殊字符 `[ ] ( ) ! \`，避免 Docsify 解析错误
- ✅ 输出 **UTF-8 无 BOM** 编码，符合 Docsify 要求
- ✅ 忽略隐藏文件夹（以 `.` 开头）

---

## 前置条件

- **PowerShell 5.1+** (Windows) 或 **zsh** (macOS / Linux)

---

## 用法

```powershell
pwsh ./list_to_md.ps1 [[-RootPath] <path>] [[-FileOut] <filename>] [-Flat]
```

> 在 Windows 上直接运行 `.ps1` 文件，确保执行策略允许：`Set-ExecutionPolicy RemoteSigned -Scope CurrentUser`。

```bash
./list_to_md
```

>在 Mac 上直接运行文件前，执行`chmod u+x list_to_md`

### 参数说明

| 参数       | 类型   | 默认值         | 说明                                                        |
| ---------- | ------ | -------------- | ----------------------------------------------------------- |
| `RootPath` | string | `.` (当前目录) | 扫描的根目录（相对路径会自动转为绝对路径）                  |
| `FileOut`  | string | `_sidebar.md`  | 输出的侧边栏文件名（生成在 `RootPath` 下）                  |
| `Flat`     | switch | 关闭           | 启用扁平时不分子目录，一级目录下所有 `.md` 文件直接作为列表 |

---

## 示例

### 1. 默认生成（二级分组）

#### Windows
```powershell
.\list_to_md.ps1
```

#### macOS

```bash
./list_to_md
```

目录结构：

```yaml
.
├── 指南/
│   ├── 入门/
│   │   ├── 简介.md
│   │   └── 安装.md
│   └── 进阶/
│       └── 配置.md
└── API/
    └── 接口文档.md
```

生成的 `_sidebar.md`：

```markdown
# 指南

## 入门
- [简介](指南/入门/简介.md)
- [安装](指南/入门/安装.md)

## 进阶
- [配置](指南/进阶/配置.md)

# API

- [接口文档](API/接口文档.md)
```

### 2. 指定目录并扁平化

```powershell
.\list_to_md.ps1 -RootPath docs -Flat
```

生成的 `_sidebar.md`：

```markdown
# 指南
- [简介](docs/指南/简介.md)
- [安装](docs/指南/安装.md)
- [配置](docs/指南/进阶/配置.md)

# API
- [接口文档](docs/API/接口文档.md)
```

### 3. 自定义输出文件名

```powershell
.\list_to_md.ps1 -FileOut sidebar_zh.md
```

---

## 输出格式说明

- **一级标题**（`#`）：对应根目录下的子文件夹名称
- **二级标题**（`##`）：对应子文件夹内的目录名称（仅二级分组模式）
- **列表条目**：`- [文件标题](相对路径)`
- 文件标题使用基文件名（不含 `.md` 扩展名），特殊字符已转义(pwsh)

---

## 注意事项

- 脚本运行时会**临时切换**当前工作目录到 `RootPath`，但不会影响执行完毕后的 Shell 状态（使用 `Push-Location` / `Pop-Location`）
- 如果某个一级目录下没有任何 `.md` 文件，该目录条目不会出现在生成文件中
- 生成的文件会**覆盖**已存在的同名文件，请谨慎操作
- **macOS / Linux 用户**：如果直接执行 `./list_to_md.ps1` 遇到权限错误，请先运行 `chmod +x list_to_md.ps1`；或在命令前加 `pwsh` 作为解释器
