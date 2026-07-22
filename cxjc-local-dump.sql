-- MySQL dump 10.13  Distrib 8.0.41, for Win64 (x86_64)
--
-- Host: localhost    Database: cxjc
-- ------------------------------------------------------
-- Server version	8.0.41

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `cxjc`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `cxjc` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;

USE `cxjc`;

--
-- Table structure for table `biz_communication`
--

DROP TABLE IF EXISTS `biz_communication`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_communication` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `source_role` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_communication_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=21 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_communication`
--

LOCK TABLES `biz_communication` WRITE;
/*!40000 ALTER TABLE `biz_communication` DISABLE KEYS */;
INSERT INTO `biz_communication` VALUES (1,3,'我方客服','客户要求两个批次各抽检 1 包，检测完成后先发报告，确认后再发货，订单已标记“等通知发货”。','service','2026-07-06 06:20:00'),(2,3,'我方客服','首批已到仓 2 件，已补充外箱图和标签图，剩余 5 件待客户补货。','service','2026-07-06 06:20:00'),(3,3,'深圳检测','2234 批次 PASS；2241 批次外观待复核，显微镜图已上传，请我方客服同步客户。','service','2026-07-06 06:20:00'),(4,4,'我方客服','客户确认直接 UPS 发出，无需检测。','service','2026-07-05 09:45:00'),(5,4,'我方客服','UPS 单号已归档，订单发货完成。','service','2026-07-05 09:45:00'),(6,5,'我方客服','客户通知先暂存，不要发货，已锁定发货状态。','service','2026-07-04 05:10:00'),(7,6,'我方客服','检测完以后，取两片样品带回来，样品标注好型号、数量。这个验下。','service','2026-07-08 01:25:00'),(8,6,'华通物流','刚才 SF 打来说那个号码过不了机，是否再换个 SF 二维码？','service','2026-07-08 01:25:00'),(9,6,'我方客服','换吧，换了以后新的号码给我下。','service','2026-07-08 01:25:00'),(10,6,'华通物流','X26061367 已换顺丰运单号，并上传新标签照片。','service','2026-07-08 01:25:00'),(11,7,'我方客服','一共 999pcs，减掉 240pcs，就是剩下 759pcs，把从 250 片里面剪下 10 片和这个装一起寄走。','service','2026-07-07 08:41:00'),(12,7,'我方客服','先把分好的那 250 片剪 10 片下来，然后再发走。','service','2026-07-07 08:41:00'),(13,7,'华通物流','X26071039-1 出货图，X26071039-2 出货图。','service','2026-07-07 08:41:00'),(14,8,'我方客服','X26071044 凯新达，香港外观、X-RAY、开盖、英文，申请编号 7506。','service','2026-07-07 10:34:00'),(15,8,'我方客服','这个两片还没验，需要尽快验完。','service','2026-07-07 10:34:00'),(16,9,'我方客服','换袋抽真空，原袋随货。','service','2026-07-07 10:24:00'),(17,10,'我方客服','发货资料包已下发：标签、Invoice & Packing List、COC。需要打印完整 INV/BPL 3 份、COC 1 份，核对型号和 date。','service','2026-07-08 08:00:00'),(18,10,'华通物流','反馈标签不对、少一行，已按文件修正并回传照片。','service','2026-07-08 08:00:00'),(19,10,'我方客服','以文件为准安排发出，二维码下单不要填写发货描述。','service','2026-07-08 08:00:00'),(20,10,'我方客服','FedEx 收件资料公司名字段有限制，超长内容拆到地址栏或备注，避免两个公司名同时填写。','service','2026-07-08 08:00:00');
/*!40000 ALTER TABLE `biz_communication` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_exception_task`
--

DROP TABLE IF EXISTS `biz_exception_task`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_exception_task` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `exception_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `level` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '一般',
  `description` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `status` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '待确认',
  `owner` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `solution` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `closed_at` timestamp NULL DEFAULT NULL,
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_exception_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_exception_task`
--

LOCK TABLES `biz_exception_task` WRITE;
/*!40000 ALTER TABLE `biz_exception_task` DISABLE KEYS */;
INSERT INTO `biz_exception_task` VALUES (1,3,'检测异常','一般','2241 批次外观待复核，等待客户判断是否继续发货。','待确认','我方客服','',NULL,'service','2026-07-06 06:20:00'),(2,3,'数量不符','一般','首批只到 2/7 件，剩余 5 件需要继续追踪。','待确认','我方客服','',NULL,'service','2026-07-06 06:20:00'),(3,5,'库龄预警','一般','库龄 23 天，已触发滞仓预警。','待确认','我方客服','',NULL,'service','2026-07-04 05:10:00'),(4,6,'二维码不过机','一般','顺丰二维码过不了机，已要求华通换新顺丰码。','待确认','我方客服','',NULL,'service','2026-07-08 01:25:00'),(5,6,'额外费用待确认','一般','SF 增加入仓服务费 HK$300，需要登记费用并确认是否可收。','待确认','我方客服','',NULL,'service','2026-07-08 01:25:00'),(6,6,'检测异常','一般','两片样品是否已取需确认，需要尽快验完并闭环。','待确认','我方客服','',NULL,'service','2026-07-08 01:25:00'),(7,7,'检测异常','一般','分货数量需要人工复核，避免 250/759/999 口径不一致。','待确认','我方客服','',NULL,'service','2026-07-07 08:41:00'),(8,8,'检测异常','一般','两片样品未验完，需要当天闭环。','待确认','我方客服','',NULL,'service','2026-07-07 10:34:00'),(9,10,'包装 / 标签异常','一般','标签内容不对且少一行，必须修正并回传照片后才能出货。','待确认','我方客服','',NULL,'service','2026-07-08 08:00:00'),(10,10,'重复 / 误发风险','一般','客户是否自己下单需要确认，避免重复发货或填错寄件方。','待确认','我方客服','',NULL,'service','2026-07-08 08:00:00'),(11,10,'收件资料限制','一般','收件公司名字段有限制，不能同时填写两个公司名；需要确认地址拆分方式。','待确认','我方客服','',NULL,'service','2026-07-08 08:00:00'),(12,10,'签收单缺失','一般','签收单/派送回执需要确认是否已有，缺失时需追补。','待确认','我方客服','',NULL,'service','2026-07-08 08:00:00');
/*!40000 ALTER TABLE `biz_exception_task` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_fee`
--

DROP TABLE IF EXISTS `biz_fee`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_fee` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `fee_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `currency` varchar(16) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'CNY',
  `confirmed` tinyint NOT NULL DEFAULT '0',
  `remark` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_fee_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=41 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_fee`
--

LOCK TABLES `biz_fee` WRITE;
/*!40000 ALTER TABLE `biz_fee` DISABLE KEYS */;
INSERT INTO `biz_fee` VALUES (1,3,'检测费',3200.00,'HKD',1,'页面原型导入费用','service','2026-07-06 06:20:00'),(2,3,'物流费',380.00,'HKD',1,'页面原型导入费用','service','2026-07-06 06:20:00'),(3,3,'仓储费',420.00,'HKD',1,'页面原型导入费用','service','2026-07-06 06:20:00'),(4,3,'滞仓费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-06 06:20:00'),(5,3,'其他服务费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-06 06:20:00'),(6,4,'检测费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-05 09:45:00'),(7,4,'物流费',260.00,'HKD',1,'页面原型导入费用','service','2026-07-05 09:45:00'),(8,4,'仓储费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-05 09:45:00'),(9,4,'滞仓费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-05 09:45:00'),(10,4,'其他服务费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-05 09:45:00'),(11,5,'检测费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-04 05:10:00'),(12,5,'物流费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-04 05:10:00'),(13,5,'仓储费',520.00,'HKD',1,'页面原型导入费用','service','2026-07-04 05:10:00'),(14,5,'滞仓费',80.00,'HKD',1,'页面原型导入费用','service','2026-07-04 05:10:00'),(15,5,'其他服务费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-04 05:10:00'),(16,6,'检测费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 01:25:00'),(17,6,'物流费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 01:25:00'),(18,6,'仓储费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 01:25:00'),(19,6,'滞仓费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 01:25:00'),(20,6,'其他服务费',300.00,'HKD',1,'页面原型导入费用','service','2026-07-08 01:25:00'),(21,7,'检测费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 08:41:00'),(22,7,'物流费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 08:41:00'),(23,7,'仓储费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 08:41:00'),(24,7,'滞仓费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 08:41:00'),(25,7,'其他服务费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 08:41:00'),(26,8,'检测费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:34:00'),(27,8,'物流费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:34:00'),(28,8,'仓储费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:34:00'),(29,8,'滞仓费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:34:00'),(30,8,'其他服务费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:34:00'),(31,9,'检测费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:24:00'),(32,9,'物流费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:24:00'),(33,9,'仓储费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:24:00'),(34,9,'滞仓费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:24:00'),(35,9,'其他服务费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-07 10:24:00'),(36,10,'检测费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 08:00:00'),(37,10,'物流费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 08:00:00'),(38,10,'仓储费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 08:00:00'),(39,10,'滞仓费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 08:00:00'),(40,10,'其他服务费',0.00,'HKD',1,'页面原型导入费用','service','2026-07-08 08:00:00');
/*!40000 ALTER TABLE `biz_fee` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_file`
--

DROP TABLE IF EXISTS `biz_file`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_file` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `biz_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `file_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `original_name` varchar(255) COLLATE utf8mb4_unicode_ci NOT NULL,
  `storage_path` varchar(500) COLLATE utf8mb4_unicode_ci NOT NULL,
  `storage_provider` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT 'local',
  `file_size` bigint NOT NULL DEFAULT '0',
  `content_type` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uploaded_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `uploaded_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  KEY `idx_file_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=19 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_file`
--

LOCK TABLES `biz_file` WRITE;
/*!40000 ALTER TABLE `biz_file` DISABLE KEYS */;
INSERT INTO `biz_file` VALUES (1,3,'入库','入库','开箱照片-首批2件.jpg','prototype/HT-260629-018/开箱照片-首批2件.jpg','prototype',0,'image/jpeg','service','2026-07-06 06:20:00',0),(2,3,'入库','入库','标签照片-2241.jpg','prototype/HT-260629-018/标签照片-2241.jpg','prototype',0,'image/jpeg','service','2026-07-06 06:20:00',0),(3,3,'检测','检测','2241-显微镜复核图.jpg','prototype/HT-260629-018/2241-显微镜复核图.jpg','prototype',0,'image/jpeg','service','2026-07-06 06:20:00',0),(4,4,'入库','入库','启明电子-入库单.pdf','prototype/HT-260629-021/启明电子-入库单.pdf','prototype',0,'application/pdf','service','2026-07-05 09:45:00',0),(5,4,'发货','发货','UPS面单-1Z-900-CX21.pdf','prototype/HT-260629-021/UPS面单-1Z-900-CX21.pdf','prototype',0,'application/pdf','service','2026-07-05 09:45:00',0),(6,5,'入库','入库','宏芯国际-外箱图.jpg','prototype/HT-260628-009/宏芯国际-外箱图.jpg','prototype',0,'image/jpeg','service','2026-07-04 05:10:00',0),(7,5,'入库','入库','宏芯国际-入库单.pdf','prototype/HT-260628-009/宏芯国际-入库单.pdf','prototype',0,'application/pdf','service','2026-07-04 05:10:00',0),(8,6,'入库','入库','X26061367-本地到货照片.jpg','prototype/X26061367/X26061367-本地到货照片.jpg','prototype',0,'image/jpeg','service','2026-07-08 01:25:00',0),(9,6,'发货','发货','X26061367-新顺丰标签照片.jpg','prototype/X26061367/X26061367-新顺丰标签照片.jpg','prototype',0,'image/jpeg','service','2026-07-08 01:25:00',0),(10,7,'发货','发货','X26071039-1-出货图.jpg','prototype/X26071039/X26071039-1-出货图.jpg','prototype',0,'image/jpeg','service','2026-07-07 08:41:00',0),(11,7,'发货','发货','X26071039-2-出货图.jpg','prototype/X26071039/X26071039-2-出货图.jpg','prototype',0,'image/jpeg','service','2026-07-07 08:41:00',0),(12,7,'发货','发货','X26071039-顺丰寄付.pdf','prototype/X26071039/X26071039-顺丰寄付.pdf','prototype',0,'application/pdf','service','2026-07-07 08:41:00',0),(13,8,'入库','入库','X26071044-到货外箱图.jpg','prototype/X26071044/X26071044-到货外箱图.jpg','prototype',0,'image/jpeg','service','2026-07-07 10:34:00',0),(14,9,'入库','入库','X26071048-外箱图.jpg','prototype/X26071048/X26071048-外箱图.jpg','prototype',0,'image/jpeg','service','2026-07-07 10:24:00',0),(15,10,'单据','单据','X26071005-标签.xls','prototype/X26071005/X26071005-标签.xls','prototype',0,'application/vnd.ms-excel','service','2026-07-08 08:00:00',0),(16,10,'单据','单据','X26071005-Invoice & List.xls','prototype/X26071005/X26071005-Invoice & List.xls','prototype',0,'application/vnd.ms-excel','service','2026-07-08 08:00:00',0),(17,10,'单据','单据','X26071005-COC.pdf','prototype/X26071005/X26071005-COC.pdf','prototype',0,'application/pdf','service','2026-07-08 08:00:00',0),(18,10,'发货','发货','X26071005-FedEx-Waybill.pdf','prototype/X26071005/X26071005-FedEx-Waybill.pdf','prototype',0,'application/pdf','service','2026-07-08 08:00:00',0);
/*!40000 ALTER TABLE `biz_file` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_inbound`
--

DROP TABLE IF EXISTS `biz_inbound`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_inbound` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `expected_quantity` int NOT NULL DEFAULT '0',
  `received_quantity` int NOT NULL DEFAULT '0',
  `difference_note` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `warehouse_slot` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inbound_time` timestamp NULL DEFAULT NULL,
  `remark` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_inbound_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_inbound`
--

LOCK TABLES `biz_inbound` WRITE;
/*!40000 ALTER TABLE `biz_inbound` DISABLE KEYS */;
INSERT INTO `biz_inbound` VALUES (1,3,7,2,'系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。','HK-A3-12','2026-07-06 06:20:00','系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。','service','2026-07-06 06:20:00'),(2,4,3,3,'实收与订单一致。','HK-B1-06','2026-07-05 09:45:00','实收与订单一致。','service','2026-07-05 09:45:00'),(3,5,5,5,'实收与订单一致。','HK-C2-09','2026-07-04 05:10:00','实收与订单一致。','service','2026-07-04 05:10:00'),(4,6,4000,4000,'华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。','HK-SF-待发','2026-07-08 01:25:00','华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。','service','2026-07-08 01:25:00'),(5,7,999,999,'客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。','HK-A-分货','2026-07-07 08:41:00','客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。','service','2026-07-07 08:41:00'),(6,8,3000,3000,'实收到货，客户要求香港外观、X-RAY、开盖、英文报告。','HK-检测待办','2026-07-07 10:34:00','实收到货，客户要求香港外观、X-RAY、开盖、英文报告。','service','2026-07-07 10:34:00'),(7,9,10000,10000,'客户要求换袋抽真空，原袋随货。','HK-包装处理','2026-07-07 10:24:00','客户要求换袋抽真空，原袋随货。','service','2026-07-07 10:24:00'),(8,10,1,1,'客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。','HK-文件待核','2026-07-08 08:00:00','客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。','service','2026-07-08 08:00:00');
/*!40000 ALTER TABLE `biz_inbound` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_inspection`
--

DROP TABLE IF EXISTS `biz_inspection`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_inspection` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `batch_no` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `inspection_items` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sample_quantity` int NOT NULL DEFAULT '0',
  `appearance_result` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `authenticity_result` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `xray_result` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `decap_result` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `report_language` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `conclusion` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_inspection_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=11 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_inspection`
--

LOCK TABLES `biz_inspection` WRITE;
/*!40000 ALTER TABLE `biz_inspection` DISABLE KEYS */;
INSERT INTO `biz_inspection` VALUES (1,3,'2234','抽检 1 包',0,'PASS','PASS','','','中文 + 英文','标签与外观正常。','inspection','2026-07-06 06:20:00'),(2,3,'2241','抽检 1 包',0,'待复核','PASS','','','中文 + 英文','标签印刷偏浅，等待客户确认。','inspection','2026-07-06 06:20:00'),(3,4,'2310','不检测',0,'-','-','','','无需报告','普通代发订单。','inspection','2026-07-05 09:45:00'),(4,5,'2407','不检测',0,'-','-','','','无需报告','客户要求暂存，等待发货通知。','inspection','2026-07-04 05:10:00'),(5,6,'X26061367','抽两片样品寄回深，样品标注型号和数量',0,'PASS','PASS','','','中文','两片样品需确认是否已取，需要尽快验完。','inspection','2026-07-08 01:25:00'),(6,7,'X26071039-1','240/250 片',0,'PASS','-','','','无需报告','先把分好的 250 片剪 10 片下来，然后再发走。','inspection','2026-07-07 08:41:00'),(7,7,'X26071039-2','759 片',0,'PASS','-','','','无需报告','减掉 240pcs 后剩余发出。','inspection','2026-07-07 08:41:00'),(8,8,'X26071044','申请编号 7506',0,'待确认','待确认','','','英文','香港外观、X-RAY、开盖、英文，申请编号 7506。','inspection','2026-07-07 10:34:00'),(9,9,'X26071048','不抽检',0,'PASS','-','','','中文','换袋抽真空，原袋随货。','inspection','2026-07-07 10:24:00'),(10,10,'X26071005','不检测',0,'待确认','-','','','无需报告','发货前需校验标签、品牌、INV/BPL、COC 和打印份数。','inspection','2026-07-08 08:00:00');
/*!40000 ALTER TABLE `biz_inspection` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_instruction`
--

DROP TABLE IF EXISTS `biz_instruction`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_instruction` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `instruction_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `executor_role` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `content` varchar(1000) COLLATE utf8mb4_unicode_ci NOT NULL,
  `acceptance_criteria` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `status` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '待处理',
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_instruction_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_instruction`
--

LOCK TABLES `biz_instruction` WRITE;
/*!40000 ALTER TABLE `biz_instruction` DISABLE KEYS */;
INSERT INTO `biz_instruction` VALUES (1,3,'检测要求','我方客服','检测完成后先发报告，客户确认后再发货。','按客户要求执行并回传结果','已记录','service','2026-07-06 06:20:00'),(2,3,'客户指令','我方客服','异常批次需同步客户确认，不可直接出货。','按客户要求执行并回传结果','已记录','service','2026-07-06 06:20:00'),(3,3,'检测要求','我方客服','发货前必须补齐显微镜图和检测报告。','按客户要求执行并回传结果','待处理','service','2026-07-06 06:20:00'),(4,4,'客户指令','我方客服','普通代发订单，按客户确认渠道发出。','按客户要求执行并回传结果','已记录','service','2026-07-05 09:45:00'),(5,4,'发货方式','我方客服','发货后回传 UPS 面单和出货图。','按客户要求执行并回传结果','已记录','service','2026-07-05 09:45:00'),(6,5,'发货方式','我方客服','客户通知前暂存，不要发货。','按客户要求执行并回传结果','已记录','service','2026-07-04 05:10:00'),(7,5,'客户指令','我方客服','库龄超过 20 天需提醒客服确认是否继续仓储。','按客户要求执行并回传结果','已记录','service','2026-07-04 05:10:00'),(8,6,'检测要求','我方客服','检测后取两片样品寄回深圳，样品需标注型号和数量。','按客户要求执行并回传结果','已记录','service','2026-07-08 01:25:00'),(9,6,'单据资料','我方客服','需要打印一份入仓单 + INVOICE，使用指定收件资料。','按客户要求执行并回传结果','待处理','service','2026-07-08 01:25:00'),(10,6,'发货方式','我方客服','二维码过不了机后改换顺丰码，新号码必须回传。','按客户要求执行并回传结果','待处理','service','2026-07-08 01:25:00'),(11,7,'分货留库','我方客服','分货：250pcs 与 759pcs 分开发。','按客户要求执行并回传结果','已记录','service','2026-07-07 08:41:00'),(12,7,'分货留库','我方客服','先从 250 片中剪 10 片，再与另一批一起寄走。','按客户要求执行并回传结果','已记录','service','2026-07-07 08:41:00'),(13,7,'发货方式','我方客服','每个拆分包裹必须分别回传顺丰单号和出货图。','按客户要求执行并回传结果','待处理','service','2026-07-07 08:41:00'),(14,8,'检测要求','我方客服','检测项目：香港外观、X-RAY、开盖。','按客户要求执行并回传结果','已记录','service','2026-07-07 10:34:00'),(15,8,'检测要求','我方客服','报告语言：英文。','按客户要求执行并回传结果','已记录','service','2026-07-07 10:34:00'),(16,8,'检测要求','我方客服','申请编号：7506；检测任务需要尽快验完。','按客户要求执行并回传结果','待处理','service','2026-07-07 10:34:00'),(17,9,'包装要求','我方客服','包装要求：换袋抽真空，原袋随货。','按客户要求执行并回传结果','已记录','service','2026-07-07 10:24:00'),(18,9,'包装要求','我方客服','处理完成后回传包装前后照片。','按客户要求执行并回传结果','已记录','service','2026-07-07 10:24:00'),(19,10,'标签校验','我方客服','小标签贴内盘，大标签贴外箱；发货前回传标签照片。','按客户要求执行并回传结果','已记录','service','2026-07-08 08:00:00'),(20,10,'单据资料','我方客服','打印完整 INV/BPL 3 份、COC 1 份，按文件为准安排发货。','按客户要求执行并回传结果','已记录','service','2026-07-08 08:00:00'),(21,10,'发货方式','我方客服','二维码下单不要填写发货描述，避免仓库/快递误按描述发错。','按客户要求执行并回传结果','已记录','service','2026-07-08 08:00:00'),(22,10,'收件资料','我方客服','FedEx 寄件信息需核对公司名、地址、联系人、电话和账号；字段有限制时拆分填写。','按客户要求执行并回传结果','已记录','service','2026-07-08 08:00:00');
/*!40000 ALTER TABLE `biz_instruction` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_operation_log`
--

DROP TABLE IF EXISTS `biz_operation_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_operation_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint DEFAULT NULL,
  `action` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `content` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `operator` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=14 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_operation_log`
--

LOCK TABLES `biz_operation_log` WRITE;
/*!40000 ALTER TABLE `biz_operation_log` DISABLE KEYS */;
INSERT INTO `biz_operation_log` VALUES (1,1,'导出订单单据','order-CXJC20260714001.csv','service','2026-07-14 10:29:44'),(2,1,'导出Excel单据','order-CXJC20260714001.xlsx','admin','2026-07-15 02:57:52'),(3,1,'导出PDF单据','order-CXJC20260714001.pdf','admin','2026-07-15 02:57:52'),(4,3,'导入页面原型数据','从 prototype.html 导入订单 HT-260629-018','system','2026-07-06 06:20:00'),(5,4,'导入页面原型数据','从 prototype.html 导入订单 HT-260629-021','system','2026-07-05 09:45:00'),(6,5,'导入页面原型数据','从 prototype.html 导入订单 HT-260628-009','system','2026-07-04 05:10:00'),(7,6,'导入页面原型数据','从 prototype.html 导入订单 X26061367','system','2026-07-08 01:25:00'),(8,7,'导入页面原型数据','从 prototype.html 导入订单 X26071039','system','2026-07-07 08:41:00'),(9,8,'导入页面原型数据','从 prototype.html 导入订单 X26071044','system','2026-07-07 10:34:00'),(10,9,'导入页面原型数据','从 prototype.html 导入订单 X26071048','system','2026-07-07 10:24:00'),(11,10,'导入页面原型数据','从 prototype.html 导入订单 X26071005','system','2026-07-08 08:00:00'),(12,11,'新建订单','CXJC1784086101387','service','2026-07-15 03:28:21'),(13,11,'删除订单','软删除订单','service','2026-07-15 03:28:25');
/*!40000 ALTER TABLE `biz_operation_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_order`
--

DROP TABLE IF EXISTS `biz_order`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_order` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `warehouse_no` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `order_no` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `customer_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `chip_model` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `batch_no` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `service_type` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `expected_quantity` int NOT NULL DEFAULT '0',
  `received_quantity` int NOT NULL DEFAULT '0',
  `status` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '已录入',
  `shipping_locked` tinyint NOT NULL DEFAULT '0',
  `risk_level` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL DEFAULT '正常',
  `report_language` varchar(32) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `warehouse_slot` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `storage_days` int NOT NULL DEFAULT '0',
  `remark` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `updated_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `deleted` tinyint NOT NULL DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `warehouse_no` (`warehouse_no`),
  UNIQUE KEY `order_no` (`order_no`),
  KEY `idx_order_status` (`status`),
  KEY `idx_order_keyword` (`warehouse_no`,`order_no`,`customer_name`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_order`
--

LOCK TABLES `biz_order` WRITE;
/*!40000 ALTER TABLE `biz_order` DISABLE KEYS */;
INSERT INTO `biz_order` VALUES (1,'CX-HK-20260714-001','CXJC20260714001','华通客户A','STM32F103C8T6','B2407-A','外观+真伪+X-RAY',1000,1000,'待发货',1,'正常','中文','HK-A01',2,'客户要求等通知发货，检测报告完成后统一归档。','service','service','2026-07-14 09:42:46','2026-07-14 09:42:46',0),(2,'CX-HK-20260714-002','CXJC20260714002','华通客户B','ADUM1201ARZ','B2407-B','入库+分货+发货',500,480,'异常处理中',0,'高风险','英文','HK-B03',5,'实收数量少 20pcs，需客户确认后再安排发货。','service','service','2026-07-14 09:42:46','2026-07-14 09:42:46',0),(3,'HT-260629-018','CX-20260629-018','星河芯片贸易','H9HCNNNCPMMLXR','2234','代检 + 代发',7,2,'检测中',1,'到货差异 / 锁发货 / 检测异常 / 群聊异常','中文 + 英文','HK-A3-12',17,'系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。','service','service','2026-07-06 06:20:00','2026-07-06 06:20:00',0),(4,'HT-260629-021','CX-20260629-021','启明电子','K4A8G085WC','2310','代发',3,3,'已发货',0,'正常','无需报告','HK-B1-06',4,'实收与订单一致。','service','service','2026-07-05 09:45:00','2026-07-05 09:45:00',0),(5,'HT-260628-009','CX-20260628-009','宏芯国际','MT41K512M16','2407','代存',5,5,'已入库',1,'锁发货 / 滞仓 / 群聊异常','无需报告','HK-C2-09',23,'实收与订单一致。','service','service','2026-07-04 05:10:00','2026-07-04 05:10:00',0),(6,'X26061367','CX-20260701-367','恒晟辉','STM6904TWEDS6F','X26061367','代检 + 顺丰寄付',4000,4000,'检测完成',0,'群聊异常','中文','HK-SF-待发',2,'华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。','service','service','2026-07-08 01:25:00','2026-07-08 01:25:00',0),(7,'X26071039','CX-20260710-039','伯润万达','MT53E1G32D2FW-046 IT:C','X26071039-1','代收 + 分货 + 顺丰寄付',999,999,'已发货',0,'群聊异常','无需报告','HK-A-分货',1,'客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。','service','service','2026-07-07 08:41:00','2026-07-07 08:41:00',0),(8,'X26071044','CX-20260710-044','凯新达','MT60B1G16HD-64B:H','X26071044','代检',3000,3000,'检测中',1,'锁发货 / 检测异常 / 群聊异常','英文','HK-检测待办',1,'实收到货，客户要求香港外观、X-RAY、开盖、英文报告。','service','service','2026-07-07 10:34:00','2026-07-07 10:34:00',0),(9,'X26071048','CX-20260710-048','美创讯科','NT5AD512M16C4-HR','X26071048','代收 + 包装处理',10000,10000,'已入库',1,'锁发货','中文','HK-包装处理',1,'客户要求换袋抽真空，原袋随货。','service','service','2026-07-07 10:24:00','2026-07-07 10:24:00',0),(10,'X26071005','CX-20260710-005','标签资料包客户','标签 / INV / BPL / COC','X26071005','代发 + 单据资料包',1,1,'已入库',1,'锁发货 / 检测异常 / 群聊异常','无需报告','HK-文件待核',0,'客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。','service','service','2026-07-08 08:00:00','2026-07-08 08:00:00',0),(11,'CX-HK-1784086101388','CXJC1784086101387','未填写客户','','','',0,0,'已录入',0,'正常','','',0,'','service','service','2026-07-15 03:28:21','2026-07-15 03:28:26',1);
/*!40000 ALTER TABLE `biz_order` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `biz_shipping`
--

DROP TABLE IF EXISTS `biz_shipping`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `biz_shipping` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `order_id` bigint NOT NULL,
  `shipping_method` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `carrier` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `tracking_no` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `courier_account` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receiver_company` varchar(128) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receiver_name` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receiver_phone` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `receiver_address` varchar(500) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `freight_amount` decimal(12,2) NOT NULL DEFAULT '0.00',
  `shipping_time` timestamp NULL DEFAULT NULL,
  `remark` varchar(1000) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_by` varchar(64) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_shipping_order` (`order_id`)
) ENGINE=InnoDB AUTO_INCREMENT=9 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `biz_shipping`
--

LOCK TABLES `biz_shipping` WRITE;
/*!40000 ALTER TABLE `biz_shipping` DISABLE KEYS */;
INSERT INTO `biz_shipping` VALUES (1,3,'顺丰','顺丰',NULL,'','','','','',0.00,NULL,'系统应到 7 件，首批到仓 2 件，剩余 5 件待客户补发。','service','2026-07-06 06:20:00'),(2,4,'UPS','UPS','1Z-900-CX21','','','','','',260.00,'2026-07-05 09:45:00','实收与订单一致。','service','2026-07-05 09:45:00'),(3,5,'等通知','等通知',NULL,'','','','','',0.00,NULL,'实收与订单一致。','service','2026-07-04 05:10:00'),(4,6,'顺丰寄付','顺丰','已换新顺丰运单号','','','','','',0.00,'2026-07-08 01:25:00','华通反馈本地到货，后续出现顺丰二维码过不了机，需要换顺丰码。','service','2026-07-08 01:25:00'),(5,7,'顺丰寄付','顺丰','SF0210424898109 / SF0210424870616','','','','','',0.00,'2026-07-07 08:41:00','客户要求分货，250pcs 与 759pcs 分开发，先抽 10 片后再发。','service','2026-07-07 08:41:00'),(6,8,'等通知','等通知',NULL,'','','','','',0.00,NULL,'实收到货，客户要求香港外观、X-RAY、开盖、英文报告。','service','2026-07-07 10:34:00'),(7,9,'等通知','等通知',NULL,'','','','','',0.00,NULL,'客户要求换袋抽真空，原袋随货。','service','2026-07-07 10:24:00'),(8,10,'按文件安排','待确认',NULL,'','','','','',0.00,NULL,'客户要求麻烦今天帮忙发，需要贴标签，小标签贴在内盘，大标签贴在外箱；若型号或 date 信息不同请及时告知修改。','service','2026-07-08 08:00:00');
/*!40000 ALTER TABLE `biz_shipping` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_dict`
--

DROP TABLE IF EXISTS `sys_dict`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_dict` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `dict_type` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dict_label` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `dict_value` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `enabled` tinyint NOT NULL DEFAULT '1',
  `remark` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `deleted` tinyint NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_dict_type` (`dict_type`,`deleted`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_dict`
--

LOCK TABLES `sys_dict` WRITE;
/*!40000 ALTER TABLE `sys_dict` DISABLE KEYS */;
INSERT INTO `sys_dict` VALUES (1,'order_status','已录入','已录入',1,1,'订单状态',0,'2026-07-15 02:52:20'),(2,'order_status','已入库','已入库',2,1,'订单状态',0,'2026-07-15 02:52:20'),(3,'order_status','检测完成','检测完成',3,1,'订单状态',0,'2026-07-15 02:52:20'),(4,'risk_level','正常','正常',1,1,'风险等级',0,'2026-07-15 02:52:20'),(5,'risk_level','高风险','高风险',2,1,'风险等级',0,'2026-07-15 02:52:20');
/*!40000 ALTER TABLE `sys_dict` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_login_log`
--

DROP TABLE IF EXISTS `sys_login_log`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_login_log` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `success` tinyint NOT NULL DEFAULT '0',
  `message` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `login_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `idx_login_username` (`username`),
  KEY `idx_login_at` (`login_at`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_login_log`
--

LOCK TABLES `sys_login_log` WRITE;
/*!40000 ALTER TABLE `sys_login_log` DISABLE KEYS */;
INSERT INTO `sys_login_log` VALUES (1,'service',1,'登录成功','2026-07-14 10:29:18'),(2,'service',1,'登录成功','2026-07-14 10:29:44'),(3,'service',1,'登录成功','2026-07-14 10:40:08'),(4,'inspection',1,'登录成功','2026-07-14 10:40:30'),(5,'service',1,'登录成功','2026-07-15 02:08:10'),(6,'admin',1,'登录成功','2026-07-15 02:57:49'),(7,'service',1,'登录成功','2026-07-15 04:00:08'),(8,'service',1,'登录成功','2026-07-20 03:11:31'),(9,'service',1,'登录成功','2026-07-20 11:21:48'),(10,'service',1,'登录成功','2026-07-21 02:39:54'),(11,'service',1,'登录成功','2026-07-21 02:40:50');
/*!40000 ALTER TABLE `sys_login_log` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_permission`
--

DROP TABLE IF EXISTS `sys_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_permission` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `permission_code` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `permission_name` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `module_name` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remark` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `permission_code` (`permission_code`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_permission`
--

LOCK TABLES `sys_permission` WRITE;
/*!40000 ALTER TABLE `sys_permission` DISABLE KEYS */;
INSERT INTO `sys_permission` VALUES (1,'order:view','查看订单','订单管理',NULL,1,'2026-07-15 02:52:20'),(2,'order:write','新增编辑删除订单','订单管理',NULL,2,'2026-07-15 02:52:20'),(3,'inspection:write','录入检测结果','检测管理',NULL,3,'2026-07-15 02:52:20'),(4,'file:upload','上传文件','文件档案',NULL,4,'2026-07-15 02:52:20'),(5,'file:download','下载预览文件','文件档案',NULL,5,'2026-07-15 02:52:20'),(6,'system:manage','系统配置管理','系统管理',NULL,6,'2026-07-15 02:52:20'),(7,'audit:view','查看审计日志','审计日志',NULL,7,'2026-07-15 02:52:20');
/*!40000 ALTER TABLE `sys_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role`
--

DROP TABLE IF EXISTS `sys_role`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role_code` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role_name` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `remark` varchar(255) COLLATE utf8mb4_unicode_ci DEFAULT NULL,
  `sort_order` int NOT NULL DEFAULT '0',
  `enabled` tinyint NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `role_code` (`role_code`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role`
--

LOCK TABLES `sys_role` WRITE;
/*!40000 ALTER TABLE `sys_role` DISABLE KEYS */;
INSERT INTO `sys_role` VALUES (1,'ADMIN','系统管理员','系统配置、角色权限、审计日志管理',1,1,'2026-07-15 02:52:20'),(2,'SERVICE','我方客服','订单全流程操作角色',2,1,'2026-07-15 02:52:20'),(3,'HUATONG','香港华通物流','订单、文件、物流信息查看角色',3,1,'2026-07-15 02:52:20'),(4,'INSPECTION','深圳采芯检测','检测结果录入和检测文件上传角色',4,1,'2026-07-15 02:52:20');
/*!40000 ALTER TABLE `sys_role` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_role_permission`
--

DROP TABLE IF EXISTS `sys_role_permission`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_role_permission` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `role_code` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `permission_code` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uk_role_permission` (`role_code`,`permission_code`),
  KEY `idx_role_permission_role` (`role_code`)
) ENGINE=InnoDB AUTO_INCREMENT=33 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_role_permission`
--

LOCK TABLES `sys_role_permission` WRITE;
/*!40000 ALTER TABLE `sys_role_permission` DISABLE KEYS */;
INSERT INTO `sys_role_permission` VALUES (1,'ADMIN','audit:view','2026-07-15 02:52:20'),(2,'ADMIN','file:download','2026-07-15 02:52:20'),(3,'ADMIN','file:upload','2026-07-15 02:52:20'),(4,'ADMIN','inspection:write','2026-07-15 02:52:20'),(5,'ADMIN','order:view','2026-07-15 02:52:20'),(6,'ADMIN','order:write','2026-07-15 02:52:20'),(7,'ADMIN','system:manage','2026-07-15 02:52:20'),(8,'SERVICE','order:view','2026-07-15 02:52:20'),(9,'SERVICE','order:write','2026-07-15 02:52:20'),(10,'SERVICE','file:upload','2026-07-15 02:52:20'),(11,'SERVICE','file:download','2026-07-15 02:52:20'),(12,'SERVICE','audit:view','2026-07-15 02:52:20'),(13,'HUATONG','order:view','2026-07-15 02:52:20'),(14,'HUATONG','file:download','2026-07-15 02:52:20'),(15,'INSPECTION','order:view','2026-07-15 02:52:20'),(16,'INSPECTION','inspection:write','2026-07-15 02:52:20'),(17,'INSPECTION','file:upload','2026-07-15 02:52:20'),(18,'INSPECTION','file:download','2026-07-15 02:52:20');
/*!40000 ALTER TABLE `sys_role_permission` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `sys_user`
--

DROP TABLE IF EXISTS `sys_user`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `sys_user` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `username` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `password` varchar(128) COLLATE utf8mb4_unicode_ci NOT NULL,
  `real_name` varchar(64) COLLATE utf8mb4_unicode_ci NOT NULL,
  `role_code` varchar(32) COLLATE utf8mb4_unicode_ci NOT NULL,
  `enabled` tinyint NOT NULL DEFAULT '1',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `last_login_at` timestamp NULL DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=5 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `sys_user`
--

LOCK TABLES `sys_user` WRITE;
/*!40000 ALTER TABLE `sys_user` DISABLE KEYS */;
INSERT INTO `sys_user` VALUES (1,'admin','$2a$10$WWnGOAMDyIxu3KURMfQYi.HHdo/rU6NlCyZhALaN1IrgOQNvqE9YK','系统管理员','ADMIN',1,'2026-07-14 09:42:46','2026-07-15 02:57:49'),(2,'service','$2a$10$5jgd8neQXInD7xbViRYc/u6Dv1ZYAxdnenXyxVEyqjNBjkUbLnCNG','我方客服','SERVICE',1,'2026-07-14 09:42:46','2026-07-21 02:40:50'),(3,'huatong','123456','香港华通物流','HUATONG',1,'2026-07-14 09:42:46',NULL),(4,'inspection','$2a$10$DQceTUOuzpvxmvBF7VP7ge2DlbxYe/S3qc.JDwcYeT4TMDGMDyiTe','深圳采芯检测','INSPECTION',1,'2026-07-14 09:42:46','2026-07-14 10:40:30');
/*!40000 ALTER TABLE `sys_user` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-07-21 17:16:49
