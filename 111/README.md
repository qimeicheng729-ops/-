# 111

[查看 111 版本与全部分卷](https://github.com/qimeicheng729-ops/-/releases/tag/111) · [完整文件清单](files.csv) · [下载和还原工具](restore-111.command) · [SHA-256 校验清单](SHA256SUMS)

原目录共 **4,366 个文件**，约 **111.25 GiB**。压缩归档由 **161 个分卷**组成，下载量约 **77.67 GiB**。分卷保存在本仓库的 111 版本中，下载仓库源码不会包含这些分卷。

## 按目录查找文件

点击目录名可查阅文件路径和大小。清单按原文件夹整理，已排除 macOS 的 .DS_Store 文件。

| 目录 | 文件数 | 原始大小 |
|---|---:|---:|
| [根目录](catalog/01.md) | 4 | 6.36 GiB |
| [任务](catalog/02.md) | 188 | 624.88 MiB |
| [文枢/3DM品牌](catalog/03.md) | 198 | 207.21 MiB |
| [文枢/商务物料延展](catalog/04.md) | 1017 | 67.46 GiB |
| [文枢/商城APP- UI界面](catalog/05.md) | 325 | 6.82 GiB |
| [文枢/商城抽奖商品抠图](catalog/06.md) | 18 | 27.53 MiB |
| [文枢/商城运营活动](catalog/07.md) | 971 | 5.48 GiB |
| [文枢/淘宝店铺主图和详情](catalog/08.md) | 71 | 1.05 GiB |
| [文枢/游戏发行](catalog/09.md) | 954 | 20.64 GiB |
| [文枢/热点游戏物料-加价格](catalog/10.md) | 620 | 2.60 GiB |

## 下载和还原

在 macOS 或 Linux 上，建议准备至少 **200 GiB** 的可用空间。工具用 Bash、curl、tar 和 shasum 或 sha256sum 运行，保留所有已校验的分卷。单个分卷无法独立解压。

1. 打开 [restore-111.command](restore-111.command)，用右上角的 Download raw file 下载脚本。
2. 在脚本所在目录打开终端，执行以下命令。

```bash
bash restore-111.command
```

默认工作目录是 `~/Downloads/111-restore`。工具将分卷下载至 `parts/`，核对校验清单及每卷的 SHA-256，完成后将文件解压至 `111/`。如果目标文件夹已存在，工具会停止。网络中断后可重新运行同一命令。

### 使用其他磁盘

将下面的示例路径换成磁盘上可写的工作目录。

```bash
bash restore-111.command "/Volumes/Archive/111-restore"
```

### 分开下载和解压

```bash
bash restore-111.command --download-only
bash restore-111.command --restore-only
```

也可以从 [111 版本](https://github.com/qimeicheng729-ops/-/releases/tag/111) 手动下载 `SHA256SUMS` 和从 `111.tar.gz.part0001` 到 `111.tar.gz.part0161` 的全部分卷，放入工作目录的 `parts/` 后执行还原命令。
