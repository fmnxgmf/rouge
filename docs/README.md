# Rouge - Godot 4.6 2D Roguelike 游戏

## 项目简介

这是一个使用 Godot 4.6 引擎开发的 2D 回合制 Roguelike 游戏。游戏采用程序化生成地牢、永久死亡机制和回合制战斗系统。

## 核心特性

- **程序化生成**：每次游戏都会生成不同的地牢布局
- **回合制战斗**：策略性的回合制战斗系统
- **永久死亡**：角色死亡后需要重新开始
- **物品系统**：收集和使用各种物品
- **敌人AI**：多样化的敌人行为模式

## 技术栈

- **引擎**：Godot 4.6
- **语言**：GDScript
- **渲染**：2D Forward+

## 开发环境要求

- Godot 4.6 或更高版本
- 支持的操作系统：Windows / macOS / Linux

## 快速开始

1. 使用 Godot 4.6 打开项目
2. 运行主场景 `scenes/main/main.tscn`
3. 开始游戏开发

## 项目结构

```
rouge/
├── addons/          # 插件（包含 godot_mcp AI 辅助开发插件）
├── scenes/          # 场景文件
│   ├── main/        # 主场景
│   ├── player/      # 玩家
│   ├── enemies/     # 敌人
│   ├── items/       # 物品
│   ├── rooms/       # 房间
│   └── ui/          # 用户界面
├── scripts/         # 脚本文件
│   ├── autoload/    # 自动加载单例
│   ├── systems/     # 游戏系统
│   ├── entities/    # 实体类
│   └── data/        # 数据类
├── resources/       # 资源数据
├── assets/          # 美术资源
└── docs/            # 项目文档
```

## 文档

- [架构设计](ARCHITECTURE.md) - 系统架构和设计模式
- [开发指南](DEVELOPMENT.md) - 编码规范和最佳实践
- [系统详解](SYSTEMS.md) - 各系统实现细节
- [API 文档](API.md) - 核心 API 参考

## 开发状态

项目当前处于初始化阶段，基础框架已搭建完成。

## 许可证

待定
