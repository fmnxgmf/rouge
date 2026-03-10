#!/usr/bin/env python3
"""
生成基础像素艺术占位图片
为 Rouge 游戏项目生成简单的像素艺术素材
"""

import os
from PIL import Image, ImageDraw

# 确保目录存在
ASSETS_DIR = os.path.dirname(os.path.abspath(__file__))

def create_directory(path):
    """创建目录"""
    full_path = os.path.join(ASSETS_DIR, path)
    os.makedirs(full_path, exist_ok=True)
    return full_path

def save_image(img, path):
    """保存图片"""
    full_path = os.path.join(ASSETS_DIR, path)
    os.makedirs(os.path.dirname(full_path), exist_ok=True)
    img.save(full_path)
    print(f"创建: {path}")

# ============ 玩家素材 ============

def create_player_sprites():
    """创建玩家精灵图"""
    player_dir = create_directory("sprites/player")

    # 玩家颜色
    PLAYER_COLOR = (60, 120, 220)  # 蓝色
    SKIN_COLOR = (255, 220, 180)
    ARMOR_COLOR = (100, 100, 120)

    # 32x32 玩家站立
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 身体
    draw.rectangle([10, 14, 22, 28], fill=ARMOR_COLOR)
    # 头
    draw.rectangle([11, 4, 21, 14], fill=SKIN_COLOR)
    # 眼睛
    draw.rectangle([13, 8, 15, 10], fill=(0, 0, 0))
    draw.rectangle([17, 8, 19, 10], fill=(0, 0, 0))

    img.save(os.path.join(player_dir, "player_idle.png"))
    print("创建: sprites/player/player_idle.png")

    # 玩家行走（2帧）
    for i in range(2):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        offset = 2 if i == 0 else 0

        # 身体（稍微移动）
        draw.rectangle([10, 14 + offset, 22, 28], fill=ARMOR_COLOR)
        # 头
        draw.rectangle([11, 4 + offset, 21, 14 + offset], fill=SKIN_COLOR)
        # 眼睛
        draw.rectangle([13, 8 + offset, 15, 10 + offset], fill=(0, 0, 0))
        draw.rectangle([17, 8 + offset, 19, 10 + offset], fill=(0, 0, 0))
        # 腿（交替）
        if i == 0:
            draw.rectangle([11, 28, 15, 31], fill=ARMOR_COLOR)
            draw.rectangle([17, 28, 21, 31], fill=ARMOR_COLOR)
        else:
            draw.rectangle([12, 28, 14, 31], fill=ARMOR_COLOR)
            draw.rectangle([18, 28, 20, 31], fill=ARMOR_COLOR)

        img.save(os.path.join(player_dir, f"player_walk_{i+1}.png"))
        print(f"创建: sprites/player/player_walk_{i+1}.png")

    # 玩家攻击
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rectangle([12, 14, 24, 28], fill=ARMOR_COLOR)
    draw.rectangle([11, 4, 21, 14], fill=SKIN_COLOR)
    # 武器
    draw.rectangle([24, 16, 30, 18], fill=(150, 150, 150))
    img.save(os.path.join(player_dir, "player_attack.png"))
    print("创建: sprites/player/player_attack.png")

    print("玩家素材创建完成!")

# ============ 敌人素材 ============

def create_enemy_sprites():
    """创建敌人精灵图"""
    enemy_dir = create_directory("sprites/enemies")

    # 史莱姆
    slime_color = (80, 200, 80)
    for i in range(4):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        # 弹跳效果
        y_offset = [0, -2, -3, -2][i]
        h = 20 + [0, -2, -3, -2][i]

        # 身体
        draw.ellipse([6, 12 + y_offset, 26, 30 + y_offset], fill=slime_color)
        # 眼睛
        draw.ellipse([10, 16 + y_offset, 14, 20 + y_offset], fill=(255, 255, 255))
        draw.ellipse([18, 16 + y_offset, 22, 20 + y_offset], fill=(255, 255, 255))
        draw.ellipse([11, 17 + y_offset, 13, 19 + y_offset], fill=(0, 0, 0))
        draw.ellipse([19, 17 + y_offset, 21, 19 + y_offset], fill=(0, 0, 0))

        img.save(os.path.join(enemy_dir, f"slime_{i+1}.png"))
        print(f"创建: sprites/enemies/slime_{i+1}.png")

    # 骷髅
    bone_color = (240, 240, 220)
    for i in range(2):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        offset = 2 if i == 0 else 0

        # 头骨
        draw.ellipse([8, 4 + offset, 24, 18 + offset], fill=bone_color)
        # 眼窝
        draw.ellipse([11, 8 + offset, 15, 12 + offset], fill=(0, 0, 0))
        draw.ellipse([17, 8 + offset, 21, 12 + offset], fill=(0, 0, 0))
        # 鼻子
        draw.polygon([(16, 13 + offset), (14, 16 + offset), (18, 16 + offset)], fill=(0, 0, 0))
        # 身体
        draw.rectangle([13, 18 + offset, 19, 28 + offset], fill=bone_color)
        # 腿
        draw.rectangle([11, 28 + offset, 15, 31], fill=bone_color)
        draw.rectangle([17, 28 + offset, 21, 31], fill=bone_color)

        img.save(os.path.join(enemy_dir, f"skeleton_{i+1}.png"))
        print(f"创建: sprites/enemies/skeleton_{i+1}.png")

    # 蝙蝠
    for i in range(4):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        # 翅膀状态
        wing_up = [True, False, True, False][i]

        # 身体
        draw.ellipse([12, 12, 20, 18], fill=(80, 40, 80))
        # 眼睛
        draw.ellipse([13, 14, 15, 16], fill=(255, 0, 0))
        draw.ellipse([17, 14, 19, 16], fill=(255, 0, 0))

        # 翅膀
        if wing_up:
            draw.polygon([(12, 12), (4, 4), (8, 12)], fill=(60, 30, 60))
            draw.polygon([(20, 12), (28, 4), (24, 12)], fill=(60, 30, 60))
        else:
            draw.polygon([(12, 14), (4, 24), (10, 16)], fill=(60, 30, 60))
            draw.polygon([(20, 14), (28, 24), (22, 16)], fill=(60, 30, 60))

        img.save(os.path.join(enemy_dir, f"bat_{i+1}.png"))
        print(f"创建: sprites/enemies/bat_{i+1}.png")

    print("敌人素材创建完成!")

# ============ 地图瓦片 ============

def create_tile_sprites():
    """创建地图瓦片"""
    tile_dir = create_directory("sprites/tiles")

    # 地板砖
    for i in range(4):
        img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
        draw = ImageDraw.Draw(img)

        # 砖块颜色变化
        colors = [(120, 100, 80), (125, 105, 85), (115, 95, 75), (130, 110, 90)]
        color = colors[i]

        draw.rectangle([0, 0, 31, 31], fill=color)
        # 砖缝
        draw.rectangle([0, 0, 31, 1], fill=(60, 50, 40))
        draw.rectangle([0, 16, 31, 17], fill=(60, 50, 40))
        draw.rectangle([0, 0, 1, 31], fill=(60, 50, 40))
        draw.rectangle([15, 0, 16, 16], fill=(60, 50, 40))
        draw.rectangle([24, 16, 25, 31], fill=(60, 50, 40))

        img.save(os.path.join(tile_dir, f"floor_{i+1}.png"))
        print(f"创建: sprites/tiles/floor_{i+1}.png")

    # 墙
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 石墙
    draw.rectangle([0, 0, 31, 31], fill=(100, 100, 110))
    # 石块纹理
    draw.rectangle([2, 2, 14, 10], fill=(110, 110, 120))
    draw.rectangle([18, 2, 30, 8], fill=(90, 90, 100))
    draw.rectangle([2, 14, 12, 22], fill=(95, 95, 105))
    draw.rectangle([16, 14, 30, 22], fill=(105, 105, 115))
    draw.rectangle([8, 26, 24, 30], fill=(100, 100, 110))

    img.save(os.path.join(tile_dir, "wall.png"))
    print("创建: sprites/tiles/wall.png")

    # 草地
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 31, 31], fill=(50, 120, 50))
    # 草纹理
    for x in range(0, 32, 4):
        for y in range(0, 32, 4):
            if (x + y) % 8 == 0:
                draw.line([x, y, x+2, y-4], fill=(60, 140, 60), width=1)

    img.save(os.path.join(tile_dir, "grass.png"))
    print("创建: sprites/tiles/grass.png")

    # 楼梯/出口
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 31, 31], fill=(80, 60, 40))
    # 台阶
    for i in range(4):
        y = 24 - i * 6
        draw.rectangle([4, y, 28, y+4], fill=(100, 80, 60))

    img.save(os.path.join(tile_dir, "stairs.png"))
    print("创建: sprites/tiles/stairs.png")

    print("地图瓦片创建完成!")

# ============ UI 素材 ============

def create_ui_sprites():
    """创建UI素材"""
    ui_dir = create_directory("sprites/ui")

    # 血条背景
    img = Image.new("RGBA", (100, 16), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 99, 15], fill=(50, 50, 50))
    draw.rectangle([1, 1, 98, 14], fill=(30, 30, 30))
    img.save(os.path.join(ui_dir, "health_bar_bg.png"))
    print("创建: sprites/ui/health_bar_bg.png")

    # 血条填充
    img = Image.new("RGBA", (96, 10), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 95, 9], fill=(200, 50, 50))
    img.save(os.path.join(ui_dir, "health_bar_fill.png"))
    print("创建: sprites/ui/health_bar_fill.png")

    # 金币图标
    img = Image.new("RGBA", (16, 16), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.ellipse([2, 2, 14, 14], fill=(255, 200, 0))
    draw.ellipse([4, 4, 12, 12], fill=(255, 220, 50))
    img.save(os.path.join(ui_dir, "coin.png"))
    print("创建: sprites/ui/coin.png")

    # 按钮背景
    img = Image.new("RGBA", (100, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rectangle([0, 0, 99, 31], fill=(80, 80, 100))
    draw.rectangle([2, 2, 97, 29], fill=(100, 100, 120))
    img.save(os.path.join(ui_dir, "button.png"))
    print("创建: sprites/ui/button.png")

    # 空格图标
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    draw.rectangle([2, 2, 30, 30], fill=(60, 60, 60), outline=(100, 100, 100))
    draw.rectangle([4, 4, 28, 28], fill=(40, 40, 40))
    img.save(os.path.join(ui_dir, "slot.png"))
    print("创建: sprites/ui/slot.png")

    print("UI素材创建完成!")

# ============ 图标 ============

def create_icons():
    """创建图标"""
    icon_dir = create_directory("icons")

    # 任务图标
    img = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    # 清单外形
    draw.rectangle([6, 4, 26, 28], fill=(255, 255, 200), outline=(150, 150, 100))
    # 线条
    for y in range(10, 24, 5):
        draw.line([10, y, 22, y], fill=(150, 150, 100), width=1)
    # 勾选框
    draw.rectangle([8, 6, 12, 10], fill=(100, 200, 100))

    img.save(os.path.join(icon_dir, "task.png"))
    print("创建: icons/task.png")

    print("图标创建完成!")

# ============ 主程序 ============

def main():
    print("=" * 50)
    print("生成像素艺术占位素材")
    print("=" * 50)

    create_player_sprites()
    print()
    create_enemy_sprites()
    print()
    create_tile_sprites()
    print()
    create_ui_sprites()
    print()
    create_icons()

    print()
    print("=" * 50)
    print("所有素材生成完成！")
    print("=" * 50)

if __name__ == "__main__":
    main()
