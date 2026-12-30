# 江湖几度秋

北宋武侠角色扮演游戏 · Windows 64 位开发工程

本仓库供获准的协作者修改剧情、战斗、画面与声音。工程使用 GDScript。这里不含已导出的游戏、编辑器安装包、个人存档和导入缓存。

## 第一次运行

1. 从 [Godot 4.7.2 稳定版](https://godotengine.org/download/archive/4.7.2-stable/) 页面下载 **Windows x86_64 标准版**，解压到单独的工具目录。无需 .NET 版。
2. 通过 Git 克隆本仓库，或在 GitHub 的 **Code → Download ZIP** 下载后完整解压。推荐使用较短的本地路径，例如 `D:\Jianghu`。不要单独下载脚本或移动素材目录。
3. 在 Godot 项目管理器里选择「导入」，打开 [Godot源码/project.godot](Godot源码/project.godot)。首次导入会重建资源缓存，等导入结束再按 **F5**。
4. 想导出游戏时，在编辑器的「编辑器 → 管理导出模板」安装同版本标准模板。选择「项目 → 导出 → Windows Desktop」，使用 Release 模式导出到 `WIn版本`。仓库已设为从本机标准模板目录加载。仅运行工程不用安装模板。

想一起开发，建议克隆后建立各自的分支，按一次修改提交一组代码和配套素材。用 ZIP 拿到的副本不会自动同步。

## 修改角色模型时再看这里

运行版模型已经放在 [art](Godot源码/art)，导入项目即可使用。8 个较大的 .blend 可编辑原件放在[大模型归档](美术工作底稿/大模型归档)。需要修改时，进入该目录双击 Restore-Art.cmd，出现 Verified 后把 Blender-Sources.zip 解压到新目录。校验清单列出了每个文件的原路径和摘要。另有两份小型 .blend 原件直接保留。

## 从哪里修改

| 需求 | 入口 |
| --- | --- |
| 游戏入口、出身、剧情和地点 | [main.gd](Godot源码/main.gd)、[first_day.gd](Godot源码/first_day.gd)、[tales.gd](Godot源码/tales.gd) |
| 任务、门派、人物关系 | [task_roll.gd](Godot源码/task_roll.gd)、[discipline.gd](Godot源码/discipline.gd)、[relations.gd](Godot源码/relations.gd) |
| 行动条、目标、招式与结算 | [battle.gd](Godot源码/battle.gd)、[combat_moves.gd](Godot源码/combat_moves.gd) |
| 角色动作、持械和表演 | [martial_pose.gd](Godot源码/martial_pose.gd)、[duel_actor.gd](Godot源码/duel_actor.gd)、[battle_stage.gd](Godot源码/battle_stage.gd) |
| 动物、气劲和命中特效 | [hill_cat.gd](Godot源码/hill_cat.gd)、[combat_fx.gd](Godot源码/combat_fx.gd)、[art](Godot源码/art) |
| 音效和音乐 | [audio](Godot源码/audio) 与 main.gd 中的 sound_mark、cue、set_score |
| 模型、原画、动作与制作脚本 | [美术工作底稿](美术工作底稿)、[制作与测试](制作与测试)、[开发说明](开发文档/接手与制作.md) |

## 保留范围

- `Godot源码` 是运行工程。保留资源、脚本、.uid、.import 和 addons/effekseer 插件。机器生成的 .godot 缓存已排除。
- `制作与测试` 仅选入可复用的原画、角色源文件、声音采样和制作脚本。测试录像、导出程序与临时文件不在仓库中。
- `美术工作底稿` 包含选取的 Blender 原件、GLB、FBX 动作和来源说明。模型底稿与游戏实际加载的资源分开保存。
- `WIn版本` 仅提供许可说明和默认导出目录。导出后保留游戏 exe、同名 pck 和插件 DLL 的相对位置。
- [引擎许可](WIn版本/引擎许可.txt)及[素材与特效许可](WIn版本/素材与特效许可.txt)请与工程一并保留。底稿可用于本项目协作，未逐项确认的来源请在对外发行或另作他用前复核授权。
