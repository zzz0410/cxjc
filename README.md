# 采芯检测协同管理系统

本项目是基于微信群实际协同流程整理出的第一版正式系统，采用前后端分离架构。

## 目录结构

```text
cxjc/
  backend/                Spring Boot 后端
  frontend/               Vue 前端
  database/               MySQL 建表和初始化数据脚本
  系统架构设计.md
  prototype.html
```

## 第一版功能范围

- 登录
- JWT 鉴权
- BCrypt 密码加密，兼容旧明文密码自动升级
- 按角色控制接口权限
- 订单列表、查询、新建、编辑、删除
- 订单详情弹窗
- 入库登记
- 检测结果录入
- 发货登记
- 费用登记
- 客户指令拆解
- 异常登记和闭环数据
- 沟通记录
- 文件档案元数据
- 文件上传 / 下载
- 文件预览
- 本地存储 / MinIO 存储切换
- 订单 Excel / PDF / CSV 导出
- 操作日志
- 登录日志
- 字典配置
- 角色权限配置
- 审计日志查询
- 健康检查接口

## 后端启动

后端默认连接 MySQL 数据库 `cxjc`。启动前请先确认已经执行：

```text
database/schema.sql
database/data.sql
```

```powershell
cd backend
mvn -s maven-settings.xml spring-boot:run
```

接口地址：

```text
http://localhost:8080/api
```

健康检查：

```text
http://localhost:8080/actuator/health
```

## MySQL 配置

数据库：

```sql
CREATE DATABASE cxjc DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

然后执行：

```text
database/schema.sql
database/data.sql
```

MySQL 连接配置在：

```text
backend/src/main/resources/application.yml
```

默认连接信息：

```text
Host: localhost
Port: 3306
Database: cxjc
Username: root
Password: root
```

如果你的 MySQL 密码不是 `root`，修改：

```yaml
spring:
  datasource:
    password: 你的MySQL密码
```

## 前端启动

```powershell
cd frontend
npm.cmd install
npm.cmd run dev
```

访问：

```text
http://localhost:5173
```

测试账号：

```text
service / 123456
admin / admin123
huatong / 123456
inspection / 123456
```

## 正式上线

上线部署说明见：

```text
上线部署说明.md
```

生产环境建议使用 `prod` 配置，并通过环境变量传入数据库密码和 JWT 密钥：

```powershell
$env:SPRING_PROFILES_ACTIVE="prod"
$env:MYSQL_HOST="localhost"
$env:MYSQL_DATABASE="cxjc"
$env:MYSQL_USERNAME="root"
$env:MYSQL_PASSWORD="你的数据库密码"
$env:CXJC_JWT_SECRET="至少32位随机字符串"
```

一键构建脚本：

```powershell
scripts\build-prod.ps1
```

Docker Compose 配置：

```text
deploy/docker-compose.yml
```

备份脚本：

```powershell
scripts\backup-mysql.ps1
scripts\backup-uploads.ps1
scripts\restore-mysql.ps1 -SqlFile "备份文件路径"
```
