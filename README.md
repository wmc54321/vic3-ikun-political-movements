# IKUN「你干嘛～哎哟～」政治运动造反音效

《维多利亚3》音效模组：当政治运动进入叛乱状态、地图上出现革命运动标记时，将原版愤怒人群音效替换成 IKUN“你干嘛～哎哟～”音效。

[Steam 创意工坊](https://steamcommunity.com/sharedfiles/filedetails/?id=3766978348)
·
[GitHub Releases](https://github.com/wmc54321/vic3-ikun-political-movements/releases)
·
[问题反馈](https://github.com/wmc54321/vic3-ikun-political-movements/issues)

## 支持版本

- Victoria 3 1.13.*
- 模组版本 0.1.0

> [!WARNING]
> 本模组覆盖当前版本的完整 `Interface.bank`。Victoria 3 只要更新该
> bank，本模组就很可能失效、恢复原版声音，或覆盖新版界面音效。
> **游戏更新后请先停用并等待对应版本更新，不要把“能够启动”视为兼容。**

## 安装

### 开发仓库

将 `mod/ikun_political_movement_sound` 和 `mod/ikun_political_movement_sound.mod` 一起复制到：

`Documents/Paradox Interactive/Victoria 3/mod/`

随后在启动器播放集内启用本模组。

### 发布包

推荐通过
[Steam 创意工坊](https://steamcommunity.com/sharedfiles/filedetails/?id=3766978348)
订阅。手动安装可从
[GitHub Releases](https://github.com/wmc54321/vic3-ikun-political-movements/releases)
下载，或运行 `tools/build_release.ps1` 生成：

`release/ikun_political_movement_sound-v0.1.0.zip`

## 实现说明

原版触发点位于 `game/gui/map_markers.gui`：

```text
trigger_when = "[PoliticalMovement.IsInsurrectionary]"
soundeffect = "event:/SFX/DLC/1.3_ip1/UI/item_revolutionary_movt"
```

Victoria 3 的界面音效封装在 FMOD bank 中，不能像音乐一样直接引用 `.ogg`。本模组因此通过 `mod/ikun_political_movement_sound/sound/banks/Interface.bank` 覆盖原版 bank，但保持原有事件 GUID 和 GUI 文件不变，只替换目标事件使用的采样：

- `item_revolutionary_movement_base.wav`：保持完整音量的 IKUN 主体音效。
- 四条 `item_revolutionary_movement_angry_crowd*.wav`：替换为逐级降低音量、错峰进入并轻微变速的 IKUN 辅助层。单个造反保持清晰，多个造反同时触发时会形成更厚重的叠加效果。

## 兼容性

- 不覆盖 GUI、事件或玩法脚本。
- 会覆盖完整的 `Interface.bank`，因此与其他替换 Victoria 3 界面音效 bank 的模组冲突，加载顺序靠后的模组生效。
- 游戏更新若修改 `Interface.bank`，需要基于新版本原版 bank 重新制作；不要长期沿用旧 bank。
- 音效变化不影响存档，可以随时启用或停用。

## 源音频

原始文件保存在 `source_audio/ikun.ogg`，用于生成层级的 PCM 文件保存在 `source_audio/ikun.wav`。辅助层由 `tools/generate_audio_layers.py` 生成。游戏实际读取的是模组根目录下的 `sound/banks/Interface.bank`。

开发者请先阅读 `docs/agent-handoff.md` 和 `docs/implementation-map.md`。

发布与版权信息见 `docs/publishing.md`、`docs/workshop-description.md` 和
`NOTICE.md`。
