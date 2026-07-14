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
- 操作日志

## 后端启动

默认使用本地 H2 文件数据库，便于开发调试。

```powershell
cd backend
mvn spring-boot:run
```

接口地址：

```text
http://localhost:8080/api
```

H2 控制台：

```text
http://localhost:8080/h2-console
```

连接信息：

```text
JDBC URL: jdbc:h2:file:./data/cxjc;MODE=MySQL;DATABASE_TO_UPPER=false
User: sa
Password: 空
```

## MySQL 部署

正式环境建议使用 MySQL。先创建数据库：

```sql
CREATE DATABASE cxjc DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
```

然后执行：

```text
database/schema.sql
database/data.sql
```

启动后端时使用 mysql profile：

```powershell
cd backend
mvn spring-boot:run -Dspring-boot.run.profiles=mysql
```

MySQL 连接配置在：

```text
backend/src/main/resources/application.yml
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

## 后续需要补强的生产能力

- Spring Security + JWT 的正式鉴权和接口权限控制
- 文件真实上传、下载、预览，存储切换到 MinIO 或 OSS
- Excel / PDF 单据导出
- 字典配置、角色权限配置页面
- 操作日志审计详情
- 数据备份和生产部署脚本
