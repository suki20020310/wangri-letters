# 构建指南与环境踩坑备忘（给二次开发者）

本项目在 **Windows + Flutter stable + JDK 17 + Android SDK 36** 下构建通过。

## 1. 依赖与插件版本说明

本项目锁定的依赖中包含了近年发布的大版本更新（如 `share_plus` 13.x、`file_picker` 13.x），**它们的 API 与旧教程不同**：

- **分享文件（`share_plus` >= 12）**：旧版 `Share.shareXFiles(...)` 已移除，请使用：
  `SharePlus.instance.share(ShareParams(files: [...], subject: ..., text: ...))`
- **选择文件（`file_picker` >= 13）**：旧版 `FilePicker.platform.pickFiles(..., withData: true)` 已变更，请使用：
  `final res = await FilePicker.pickFiles(type: ..., allowedExtensions: ...);` 返回 `List<PlatformFile>`（返回空列表而非 null 表示未选择），读取字节用 `await res.first.xFile.readAsBytes()`。
- **相机拍照**：`AndroidManifest.xml` 已声明 `CAMERA` 权限，`image_picker` 会在调用 `ImageSource.camera` 时自动处理运行时权限申请。

## 2. 国内网络环境 Maven 镜像配置

如果直连 `maven.google.com` 超时导致 Gradle 配置阶段卡死，请检查 `app/android/settings.gradle.kts`（`pluginManagement.repositories`）与 `app/android/build.gradle.kts`（`allprojects.repositories`）：

- 将 `google()` 替换为 `maven("https://maven.aliyun.com/repository/google")`；
- 并优先配置 `maven("https://maven.aliyun.com/repository/central")` 与 `maven("https://maven.aliyun.com/repository/gradle-plugin")`。
- 如果 Gradle wrapper 下载慢，可将 `gradle-wrapper.properties` 的 `distributionUrl` 换为对应版本的国内镜像地址。

## 3. Windows 下编译常见报错与对策

### A. Kotlin 增量缓存报错：`Could not close incremental caches`
在 Windows 上多个编译 worker 并发写 Kotlin 增量缓存文件，或中断旧构建进程残留锁文件时易出现。
本项目已在 `app/android/gradle.properties` 配置：
```properties
kotlin.incremental=false
org.gradle.workers.max=2
```
如仍遇到，先关闭所有残留 `java.exe`（Gradle daemon）并删除 `app/build` 目录再重编。

### B. Lint 崩溃：`NoSuchMethodError: java.lang.Object java.util.List.removeLast()`
新版 AGP 的部分 lint 规则依赖 Java 21 的 `SequencedCollection` API，在 JDK 17 上运行 lint 时会崩溃（与业务代码无关）。
- 最彻底方案：使用 **JDK 21** 运行 Gradle。
- 临时跳过方案：项目根 `app/android/build.gradle.kts` 已禁用 `lintVital*` 任务（纯静态代码审查，不影响 APK 功能与打包）。

## 4. 签名与版本升级注意

- 每次发布新版本给用户覆盖安装前，**务必递增 `pubspec.yaml` 中的 version 号（`+` 后的 `versionCode` 递增）**。
- 必须一直使用**同一个签名 keystore** 打包，安卓才允许「覆盖安装并保留本地数据库」。一旦更换签名，老用户将被迫先卸载旧版（导致信件清空）。
