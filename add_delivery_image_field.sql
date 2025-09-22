-- Migration: Add delivery_image field to sales_orders table
-- This field will store the path/URL of the delivery photo captured by riders

ALTER TABLE `sales_orders` 
ADD COLUMN `delivery_image` VARCHAR(500) DEFAULT NULL 
COMMENT 'Path/URL of the delivery photo captured by rider' 
AFTER `received_by`;

-- Add index for better query performance when searching by delivery_image
CREATE INDEX `idx_sales_orders_delivery_image` ON `sales_orders` (`delivery_image`);
