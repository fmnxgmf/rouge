#!/usr/bin/env python3
"""
下载 Kenney 1-bit 素材包
"""
import os
import urllib.request
import zipfile

# 尝试多个下载链接
urls = [
    # Kenney 官方下载链接（需要从网页获取）
    "https://kenney.nl/wp-content/uploads/2023/08/kenney-1bit-pack.zip",
    # 备用链接
    "https://github.com/nicemicro/0x72/raw/master/tiles.png",
]

assets_dir = os.path.dirname(os.path.abspath(__file__))
zip_path = os.path.join(assets_dir, "kenney_1bit.zip")

print("尝试下载 Kenney 1-bit Pack...")

# 尝试使用 urllib
try:
    # 设置 User-Agent
    headers = {
        'User-Agent': 'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36'
    }

    req = urllib.request.Request(urls[0], headers=headers)
    response = urllib.request.urlopen(req, timeout=30)

    with open(zip_path, 'wb') as f:
        f.write(response.read())

    print(f"下载完成: {zip_path}")

    # 检查文件大小
    size = os.path.getsize(zip_path)
    print(f"文件大小: {size} bytes")

    if size > 10000:  # 大于 10KB 才是有效文件
        print("解压中...")
        extract_dir = os.path.join(assets_dir, "kenney_1bit")
        with zipfile.ZipFile(zip_path, 'r') as zip_ref:
            zip_ref.extractall(extract_dir)
        print(f"解压完成到: {extract_dir}")
    else:
        print("下载的文件可能无效")

except Exception as e:
    print(f"下载失败: {e}")
    print("\n请手动下载:")
    print("1. 访问 https://kenney.nl/assets/1-bit-pack")
    print("2. 点击下载按钮")
    print("3. 将下载的 zip 文件放到 assets 目录")
