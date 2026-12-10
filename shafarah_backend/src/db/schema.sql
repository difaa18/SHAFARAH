CREATE TABLE IF NOT EXISTS users (
 id CHAR(36) PRIMARY KEY, name VARCHAR(120) NOT NULL, email VARCHAR(190) NOT NULL UNIQUE,
 phone VARCHAR(30) NULL, password_hash VARCHAR(255) NOT NULL, created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

CREATE TABLE IF NOT EXISTS refresh_tokens (
 id CHAR(36) PRIMARY KEY, user_id CHAR(36) NOT NULL, token_hash CHAR(64) NOT NULL UNIQUE,
 expires_at DATETIME NOT NULL, revoked_at DATETIME NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_refresh_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_refresh_user(user_id), INDEX idx_refresh_exp(expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS password_resets (
 id CHAR(36) PRIMARY KEY, user_id CHAR(36) NOT NULL, token_hash CHAR(64) NOT NULL UNIQUE,
 expires_at DATETIME NOT NULL, used_at DATETIME NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_reset_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_reset_exp(expires_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS journeys (
 id CHAR(36) PRIMARY KEY, owner_id CHAR(36) NOT NULL, title VARCHAR(120) NOT NULL,
 destination VARCHAR(180) NOT NULL DEFAULT 'Makkah - Madinah', starts_on DATE NULL, ends_on DATE NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_journey_owner FOREIGN KEY(owner_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_journey_owner(owner_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS journey_members (
 id CHAR(36) PRIMARY KEY, journey_id CHAR(36) NOT NULL, user_id CHAR(36) NULL,
 invited_contact VARCHAR(190) NOT NULL, invite_code CHAR(48) NOT NULL UNIQUE,
 status ENUM('pending','active','rejected') NOT NULL DEFAULT 'pending',
 expires_at DATETIME NOT NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_member_journey FOREIGN KEY(journey_id) REFERENCES journeys(id) ON DELETE CASCADE,
 CONSTRAINT fk_member_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE SET NULL,
 UNIQUE KEY uq_journey_user(journey_id,user_id), INDEX idx_member_user(user_id), INDEX idx_member_invite(invite_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS itinerary_items (
 id CHAR(36) PRIMARY KEY, journey_id CHAR(36) NOT NULL, user_id CHAR(36) NOT NULL,
 title VARCHAR(160) NOT NULL, place VARCHAR(220) NOT NULL, starts_at DATETIME NOT NULL,
 notes TEXT NULL, status ENUM('planned','done','cancelled') NOT NULL DEFAULT 'planned',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_itinerary_journey FOREIGN KEY(journey_id) REFERENCES journeys(id) ON DELETE CASCADE,
 CONSTRAINT fk_itinerary_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_itinerary_owner_date(user_id,starts_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS train_schedules (
 id CHAR(36) PRIMARY KEY, operator_name VARCHAR(120) NOT NULL, origin_city VARCHAR(80) NOT NULL,
 destination_city VARCHAR(80) NOT NULL, departure_at DATETIME NOT NULL, arrival_at DATETIME NOT NULL,
 price_sar DECIMAL(15,2) NOT NULL, is_active BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK(price_sar >= 0), CHECK(arrival_at > departure_at), INDEX idx_train_route_date(origin_city,destination_city,departure_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS hotels (
 id CHAR(36) PRIMARY KEY, name VARCHAR(180) NOT NULL, city ENUM('Makkah','Madinah') NOT NULL,
 address VARCHAR(255) NOT NULL, latitude DECIMAL(10,7) NOT NULL, longitude DECIMAL(10,7) NOT NULL,
 price_per_night_sar DECIMAL(15,2) NOT NULL, rating DECIMAL(2,1) NOT NULL DEFAULT 0,
 active BOOLEAN NOT NULL DEFAULT TRUE,
 CHECK(latitude BETWEEN -90 AND 90), CHECK(longitude BETWEEN -180 AND 180),
 CHECK(price_per_night_sar >= 0), CHECK(rating BETWEEN 0 AND 5),
 INDEX idx_hotels_city(city), INDEX idx_hotels_price(price_per_night_sar)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS crowd_reports (
 id CHAR(36) PRIMARY KEY, user_id CHAR(36) NOT NULL,
 area ENUM('Mataf','Sa’i') NOT NULL, level ENUM('lengang','sedang','ramai') NOT NULL,
 note VARCHAR(500) NULL, reported_at DATETIME NOT NULL, expires_at DATETIME NOT NULL,
 CONSTRAINT fk_crowd_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 CHECK(expires_at > reported_at), INDEX idx_crowd_active(area,expires_at), INDEX idx_crowd_user_time(user_id,reported_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS budgets (
 id CHAR(36) PRIMARY KEY, journey_id CHAR(36) NOT NULL, user_id CHAR(36) NOT NULL,
 category ENUM('transportasi','akomodasi','makan','oleh-oleh','lain-lain') NOT NULL,
 amount DECIMAL(15,2) NOT NULL DEFAULT 0, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_budget_journey FOREIGN KEY(journey_id) REFERENCES journeys(id) ON DELETE CASCADE,
 CONSTRAINT fk_budget_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 UNIQUE KEY uq_budget_category(journey_id,category), CHECK(amount >= 0), INDEX idx_budget_owner(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS expenses (
 id CHAR(36) PRIMARY KEY, journey_id CHAR(36) NOT NULL, user_id CHAR(36) NOT NULL,
 title VARCHAR(160) NOT NULL, category ENUM('transportasi','akomodasi','makan','oleh-oleh','lain-lain') NOT NULL,
 amount DECIMAL(15,2) NOT NULL, expense_date DATE NOT NULL, note VARCHAR(500) NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 CONSTRAINT fk_expense_journey FOREIGN KEY(journey_id) REFERENCES journeys(id) ON DELETE CASCADE,
 CONSTRAINT fk_expense_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 CHECK(amount > 0), INDEX idx_expense_owner_date(user_id,expense_date), INDEX idx_expense_category(journey_id,category)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS exchange_rates (
 id CHAR(36) PRIMARY KEY, base_currency CHAR(3) NOT NULL, quote_currency CHAR(3) NOT NULL,
 rate DECIMAL(15,4) NOT NULL, updated_by CHAR(36) NULL, effective_at DATETIME NOT NULL,
 CHECK(rate > 0), INDEX idx_fx_latest(base_currency,quote_currency,effective_at)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS travel_documents (
 id CHAR(36) PRIMARY KEY, journey_id CHAR(36) NOT NULL, user_id CHAR(36) NOT NULL,
 title VARCHAR(140) NOT NULL, status ENUM('pending','ready','expired') NOT NULL DEFAULT 'pending',
 file_name VARCHAR(255) NULL, created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 CONSTRAINT fk_doc_journey FOREIGN KEY(journey_id) REFERENCES journeys(id) ON DELETE CASCADE,
 CONSTRAINT fk_doc_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 INDEX idx_doc_owner(user_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS manasik_steps (
 id CHAR(36) PRIMARY KEY, title VARCHAR(160) NOT NULL, description TEXT NOT NULL,
 step_order INT NOT NULL, active BOOLEAN NOT NULL DEFAULT TRUE,
 UNIQUE KEY uq_manasik_order(step_order)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS user_manasik_progress (
 user_id CHAR(36) NOT NULL, step_id CHAR(36) NOT NULL, completed_at DATETIME NULL,
 PRIMARY KEY(user_id,step_id),
 CONSTRAINT fk_progress_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 CONSTRAINT fk_progress_step FOREIGN KEY(step_id) REFERENCES manasik_steps(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Posisi terkini saja; tidak menyimpan riwayat rute.
CREATE TABLE IF NOT EXISTS live_locations (
 user_id CHAR(36) PRIMARY KEY, journey_id CHAR(36) NOT NULL,
 latitude DECIMAL(10,7) NOT NULL, longitude DECIMAL(10,7) NOT NULL,
 accuracy_m DECIMAL(8,2) NULL, updated_at DATETIME NOT NULL,
 CONSTRAINT fk_location_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 CONSTRAINT fk_location_journey FOREIGN KEY(journey_id) REFERENCES journeys(id) ON DELETE CASCADE,
 CHECK(latitude BETWEEN -90 AND 90), CHECK(longitude BETWEEN -180 AND 180),
 INDEX idx_location_journey(journey_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE EVENT IF NOT EXISTS ev_delete_expired_crowd_reports
ON SCHEDULE EVERY 5 MINUTE DO DELETE FROM crowd_reports WHERE expires_at <= UTC_TIMESTAMP();
CREATE EVENT IF NOT EXISTS ev_delete_expired_password_resets
ON SCHEDULE EVERY 10 MINUTE DO DELETE FROM password_resets WHERE expires_at <= UTC_TIMESTAMP() OR used_at IS NOT NULL;
CREATE EVENT IF NOT EXISTS ev_delete_expired_refresh_tokens
ON SCHEDULE EVERY 1 HOUR DO DELETE FROM refresh_tokens WHERE expires_at <= UTC_TIMESTAMP() OR revoked_at IS NOT NULL;

CREATE TABLE IF NOT EXISTS location_consents (
 user_id CHAR(36) NOT NULL, journey_id CHAR(36) NOT NULL,
 accepted_at DATETIME NOT NULL, revoked_at DATETIME NULL,
 PRIMARY KEY(user_id,journey_id),
 CONSTRAINT fk_consent_user FOREIGN KEY(user_id) REFERENCES users(id) ON DELETE CASCADE,
 CONSTRAINT fk_consent_journey FOREIGN KEY(journey_id) REFERENCES journeys(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
