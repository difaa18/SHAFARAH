-- Additive migration: safe for an existing SHAFARAH database.
-- Run once against database `shafarah`; it does not drop or rewrite existing data.
USE shafarah;
CREATE TABLE IF NOT EXISTS user_budgets (
  id BIGINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL UNIQUE,
  total_amount BIGINT UNSIGNED NOT NULL DEFAULT 0,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  CONSTRAINT fk_user_budgets_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
);
