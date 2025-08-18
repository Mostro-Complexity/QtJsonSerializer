# QtJsonSerializer 交叉编译指南

## 概述

本项目支持交叉编译到 ARM64 (aarch64) 架构。当前系统为 x86_64，目标架构为 ARM64。

## 前置要求

1. **安装交叉编译工具链**：
   ```bash
   # 华为海思海思交叉编译工具链
   # 确保 aarch64-himix100-linux-gcc 和 aarch64-himix100-linux-g++ 在 PATH 中
   which aarch64-himix100-linux-gcc
   which aarch64-himix100-linux-g++
   ```

2. **安装构建系统**（推荐 Ninja）：
   ```bash
   # 安装 Ninja（推荐，更快）
   sudo apt-get install ninja-build
   
   # 或者使用 Make（默认）
   # make 通常已预装
   ```

2. **确保 Qt5 库已为 ARM64 编译**：
   - 当前 Qt5 库位置：`/home/sdk-2.0.3.0/mpp/sample/thirdparty/qt/qt-everywhere-src-5.15.6/install/`
   - 架构：ARM64 (aarch64)

## 使用方法

```bash
# 配置 CMake
cmake -G Ninja -B build \
      -DCMAKE_BUILD_TYPE=Release \
      -DCMAKE_TOOLCHAIN_FILE=toolchain-aarch64.cmake \

# 构建
cmake --build build
```
