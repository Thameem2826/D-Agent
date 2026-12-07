
-- ============================================
-- DAGENT DATABASE SCHEMA
-- Project: AI-Powered Emergency Delivery Transfer
-- Database: dagent_db
-- Total Tables: 6
-- ============================================

-- TABLE 1: users

CREATE TABLE `users` (
  `id` int NOT NULL AUTO_INCREMENT,
  `full_name` varchar(100) NOT NULL,
  `email` varchar(150) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `role` enum('admin','partner') NOT NULL DEFAULT 'partner',
  `phone` varchar(20) DEFAULT NULL,
  `status` enum('active','inactive') NOT NULL DEFAULT 'active',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- TABLE 2: partners

CREATE TABLE `partners` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `vehicle_type` varchar(60) DEFAULT 'Two Wheeler',
  `vehicle_number` varchar(30) DEFAULT NULL,
  `availability` enum('available','busy','unavailable') NOT NULL DEFAULT 'available',
  `reliability_score` decimal(5,2) NOT NULL DEFAULT '80.00',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `user_id` (`user_id`),
  CONSTRAINT `fk_partner_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- TABLE 3: orders

CREATE TABLE `orders` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_code` varchar(30) NOT NULL,
  `customer_name` varchar(100) NOT NULL,
  `pickup_location` varchar(255) NOT NULL,
  `delivery_location` varchar(255) NOT NULL,
  `description` text,
  `assigned_partner_id` int DEFAULT NULL,
  `status` enum('Pending','Assigned','In Transit','Delivered','Cancelled') NOT NULL DEFAULT 'Pending',
  `created_by` int NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `order_code` (`order_code`),
  KEY `fk_order_partner` (`assigned_partner_id`),
  KEY `fk_order_creator` (`created_by`),
  CONSTRAINT `fk_order_creator`
    FOREIGN KEY (`created_by`) REFERENCES `users` (`id`),
  CONSTRAINT `fk_order_partner`
    FOREIGN KEY (`assigned_partner_id`) REFERENCES `partners` (`id`)
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- TABLE 4: emergency_requests

CREATE TABLE `emergency_requests` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `requesting_partner_id` int NOT NULL,
  `reason` varchar(255) NOT NULL,
  `status` enum('Pending','Partner Assigned','Approved','Rejected','Handover Complete','Completed') NOT NULL DEFAULT 'Pending',
  `replacement_partner_id` int DEFAULT NULL,
  `otp_hash` varchar(255) DEFAULT NULL,
  `otp_expires_at` datetime DEFAULT NULL,
  `otp_verified` tinyint(1) NOT NULL DEFAULT '0',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_emergency_order` (`order_id`),
  KEY `fk_emergency_requester` (`requesting_partner_id`),
  KEY `fk_emergency_replacement` (`replacement_partner_id`),
  CONSTRAINT `fk_emergency_order`
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`id`),
  CONSTRAINT `fk_emergency_replacement`
    FOREIGN KEY (`replacement_partner_id`) REFERENCES `partners` (`id`),
  CONSTRAINT `fk_emergency_requester`
    FOREIGN KEY (`requesting_partner_id`) REFERENCES `partners` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- TABLE 5: payments

CREATE TABLE `payments` (
  `id` int NOT NULL AUTO_INCREMENT,
  `emergency_id` int NOT NULL,
  `original_partner_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `replacement_partner_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `total_amount` decimal(10,2) NOT NULL DEFAULT '0.00',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `emergency_id` (`emergency_id`),
  CONSTRAINT `fk_payment_emergency`
    FOREIGN KEY (`emergency_id`) REFERENCES `emergency_requests` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- TABLE 6: activity_logs

CREATE TABLE `activity_logs` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `action` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `fk_log_user` (`user_id`),
  CONSTRAINT `fk_log_user`
    FOREIGN KEY (`user_id`) REFERENCES `users` (`id`)
    ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;


-- END OF DAGENT DATABASE SCHEMA
