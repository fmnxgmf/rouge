#!/usr/bin/env python3
"""
自动下载游戏素材脚本
运行: python download_assets.py
"""

import os
import urllib.request
import zipfile
import shutil

ASSETS_DIR = os.path.dirname(os.path.abspath(__file__))

# 下载链接清单
DOWNLOADS = [
    {
        "name": "Dungeon Tileset",
        "url": "https://opengameart.org/sites/default/files/dungeon_0.zip",
        "extract_to": "tilesets/",
    },
    {
        "name": "Character Sprites",
        "url": "https://opengameart.org/sites/default/files/Universal-LPC-Spritesheet-Character-Generator_0.zip",
        "extract_to": "sprites/player/",
    },
    {
        "name": "Monster Sprites",
        "url": "https://opengameart.org/sites/default/files/Skeleton_0.zip",
        "extract_to": "sprites/enemies/",
    },
    {
        "name": "UI Elements",
        "url": "https://opengameart.org/sites/default/files/GUI_Basic_0.zip",
        "extract_to": "sprites/ui/",
    },
    {
        "name": "Sound Effects",
        "url": "https://opengameart.org/sites/default/files/512-sound-effects-8-bit-style_0.zip",
        "extract_to": "audio/sfx/",
    },
]

def download_file(url: str, dest: str) -> bool:
    """下载文件"""
    try:
        print(f"下载: {url}")
        urllib.request.urlretrieve(url, dest)
        return True
    except Exception as e:
        print(f"下载失败: {e}")
        return False

def extract_zip(zip_path: str, extract_to: str) -> bool:
    """解压ZIP文件"""
    try:
        target_dir = os.path.join(ASSETS_DIR, extract_to)
        os.makedirs(target_dir, exist_ok=True)

        print(f"解压: {zip_path} -> {target_dir}")
        with zipfile.ZipFile(zip_path, 'r') as zip_ref:
            zip_ref.extractall(target_dir)
        return True
    except Exception as e:
        print(f"解压失败: {e}")
        return False

def main():
    print("=" * 50)
    print("游戏素材自动下载脚本")
    print("=" * 50)

    temp_dir = os.path.join(ASSETS_DIR, "_temp")
    os.makedirs(temp_dir, exist_ok=True)

    for item in DOWNLOADS:
        print(f"\n准备下载: {item['name']}")
        zip_path = os.path.join(temp_dir, f"{item['name']}.zip")

        if download_file(item['url'], zip_path):
            extract_zip(zip_path, item['extract_to'])
            print(f"完成: {item['name']}")

    # 清理临时文件
    shutil.rmtree(temp_dir)

    print("\n" + "=" * 50)
    print("下载完成！请检查 assets 目录")
    print("=" * 50)

if __name__ == "__main__":
    main()
