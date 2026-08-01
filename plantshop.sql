-- MySQL dump 10.13  Distrib 8.0.41, for Win64 (x86_64)
--
-- Host: localhost    Database: plantshop
-- ------------------------------------------------------
-- Server version	9.2.0

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `cart_items`
--

DROP TABLE IF EXISTS `cart_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `cart_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `cart_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL DEFAULT '1',
  PRIMARY KEY (`id`),
  UNIQUE KEY `unique_cart_product` (`cart_id`,`product_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `cart_items_ibfk_1` FOREIGN KEY (`cart_id`) REFERENCES `carts` (`id`) ON DELETE CASCADE,
  CONSTRAINT `cart_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=27 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `cart_items`
--

LOCK TABLES `cart_items` WRITE;
/*!40000 ALTER TABLE `cart_items` DISABLE KEYS */;
/*!40000 ALTER TABLE `cart_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `carts`
--

DROP TABLE IF EXISTS `carts`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `carts` (
  `id` int NOT NULL AUTO_INCREMENT,
  `session_id` varchar(64) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `session_id` (`session_id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `carts`
--

LOCK TABLES `carts` WRITE;
/*!40000 ALTER TABLE `carts` DISABLE KEYS */;
INSERT INTO `carts` VALUES (1,'c1cbcbc8-8fb6-4e3f-8d0e-00fd216dd46a','2026-08-01 06:42:49'),(2,'ee19f555-c8c0-450c-8aae-6e2246bce10e','2026-08-01 06:42:49');
/*!40000 ALTER TABLE `carts` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `order_items`
--

DROP TABLE IF EXISTS `order_items`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `order_items` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `product_id` int NOT NULL,
  `quantity` int NOT NULL,
  `price_at_purchase` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `order_id` (`order_id`),
  KEY `product_id` (`product_id`),
  CONSTRAINT `order_items_ibfk_1` FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`) ON DELETE CASCADE,
  CONSTRAINT `order_items_ibfk_2` FOREIGN KEY (`product_id`) REFERENCES `products` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=25 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `order_items`
--

LOCK TABLES `order_items` WRITE;
/*!40000 ALTER TABLE `order_items` DISABLE KEYS */;
INSERT INTO `order_items` VALUES (1,1,1,1,27.00),(2,1,2,1,15.00),(3,1,3,1,22.00),(4,1,4,1,19.00),(5,1,9,8,20.00),(6,1,7,3,55.00),(7,1,12,2,18.00),(8,1,14,2,9.00),(9,1,11,2,17.00),(10,1,5,14,16.00),(11,1,6,5,14.00),(12,1,10,4,34.00),(13,1,13,6,31.00),(14,2,1,1,27.00),(15,2,2,7,15.00),(16,2,3,5,22.00),(17,2,4,4,19.00),(18,2,7,28,55.00),(19,2,9,5,20.00),(20,2,11,4,17.00),(21,2,14,4,9.00),(22,3,23,3,699.00),(23,3,24,3,399.00),(24,3,25,4,1299.00);
/*!40000 ALTER TABLE `order_items` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `orders`
--

DROP TABLE IF EXISTS `orders`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `orders` (
  `id` int NOT NULL AUTO_INCREMENT,
  `session_id` varchar(64) NOT NULL,
  `total` decimal(10,2) NOT NULL,
  `status` varchar(32) DEFAULT 'pending',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `orders`
--

LOCK TABLES `orders` WRITE;
/*!40000 ALTER TABLE `orders` DISABLE KEYS */;
INSERT INTO `orders` VALUES (1,'ee19f555-c8c0-450c-8aae-6e2246bce10e',1112.00,'pending','2026-08-01 06:51:09'),(2,'ee19f555-c8c0-450c-8aae-6e2246bce10e',2062.00,'completed','2026-08-01 07:19:54'),(3,'ee19f555-c8c0-450c-8aae-6e2246bce10e',8490.00,'completed','2026-08-01 07:37:13');
/*!40000 ALTER TABLE `orders` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `products`
--

DROP TABLE IF EXISTS `products`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `products` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `light` varchar(255) DEFAULT NULL,
  `price` decimal(10,2) NOT NULL,
  `emoji` varchar(10) DEFAULT NULL,
  `stock` int DEFAULT '100',
  `image_url` varchar(512) DEFAULT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=30 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `products`
--

LOCK TABLES `products` WRITE;
/*!40000 ALTER TABLE `products` DISABLE KEYS */;
INSERT INTO `products` VALUES (1,'Rubber Plant','Bright, indirect',27.00,'?',100,'https://images.unsplash.com/photo-1501004318641-b39e6451bec6'),(2,'Spider Plant','Low to bright',15.00,'??',100,'https://images.unsplash.com/photo-1497250681960-ef046c08a56e'),(3,'Peace Lily','Medium, indirect',22.00,'?',100,'https://images.unsplash.com/photo-1525498128493-380d1990a112'),(4,'Boston Fern','Medium, indirect',19.00,'?',100,'https://images.unsplash.com/photo-1485955900006-10f4d324d411'),(5,'Aloe Vera','Bright, direct',16.00,'?',100,'https://images.unsplash.com/photo-1512428813834-c702c7702b78'),(6,'English Ivy','Low to medium',14.00,'?',100,'https://images.unsplash.com/photo-1509423350716-97f2360af6e4'),(7,'Bird of Paradise','Bright, indirect',55.00,'?',100,'https://images.unsplash.com/photo-1598880940080-ff9a29891b85'),(8,'Chinese Money Plant','Bright, indirect',21.00,'?',100,'https://images.unsplash.com/photo-1597055181300-3f5e0c8d5f8e'),(9,'Philodendron Brasil','Medium, indirect',20.00,'?',100,'https://images.unsplash.com/photo-1593691509543-c55fb32e5cee'),(10,'Areca Palm','Bright, indirect',34.00,'?',100,'https://images.unsplash.com/photo-1600411833116-3f5d6b3c7b7f'),(11,'String of Pearls','Bright, indirect',17.00,'?',100,'https://images.unsplash.com/photo-1614594975525-e45190c55d0b'),(12,'Jade Plant','Bright, direct',18.00,'?',100,'https://images.unsplash.com/photo-1616486338812-3dadae4b4ace'),(13,'Dracaena Marginata','Medium, indirect',31.00,'?',100,'https://images.unsplash.com/photo-1618220179428-22790b461013'),(14,'Air Plant Tillandsia','Bright, indirect',9.00,'??',100,'https://images.unsplash.com/photo-1596727147705-61a532a659bd'),(15,'Classic Bulb','5W',99.00,'?',120,'https://images.unsplash.com/photo-1593482892290-f54927ae1bb6'),(16,'LED Bulb','9W',149.00,'?',95,'https://images.unsplash.com/photo-1604762524889-3e2fcc145683'),(17,'Smart Bulb','12W',499.00,'?',40,'https://images.unsplash.com/photo-1545241047-6083a3684587'),(18,'Tube Light','20W',299.00,'✨',60,'https://images.unsplash.com/photo-1498814117408-e396f5507073'),(19,'Flood Light','30W',799.00,'?',25,'https://images.unsplash.com/photo-1534274988757-a28bf1c57c17'),(20,'Ceiling Panel Light','18W',649.00,'?',35,'https://images.unsplash.com/photo-1519336056116-5c73a6a5b7d6'),(21,'Desk Lamp','10W',899.00,'?️',18,'https://images.unsplash.com/photo-1545241047-6083a3684587'),(22,'Outdoor Wall Light','15W',1199.00,'?',20,'https://images.unsplash.com/photo-1591958911259-bee2173bdccc'),(23,'Garden Light','8W',699.00,'?',30,'https://images.unsplash.com/photo-1517196084897-498e0abd7c2d'),(24,'String Fairy Lights','6W',399.00,'?',80,'https://images.unsplash.com/photo-1463320726281-696a485928c7'),(25,'Emergency Light','7W',1299.00,'?',22,'https://images.unsplash.com/photo-1416879595882-3373a0480b5b'),(26,'Rechargeable Lantern','9W',1599.00,'?️',15,'https://images.unsplash.com/photo-1459156212016-c812468e2115'),(27,'COB Spot Light','12W',549.00,'?',45,'https://images.unsplash.com/photo-1483794344563-d27a8d18014e'),(28,'LED Strip Light','24W',999.00,'?',28,'https://images.unsplash.com/photo-1466692476868-aef1dfb1e735'),(29,'Night Lamp','3W',249.00,'?',100,'https://images.unsplash.com/photo-1509223197845-458d87318791');
/*!40000 ALTER TABLE `products` ENABLE KEYS */;
UNLOCK TABLES;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-08-01 13:13:04
