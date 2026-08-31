SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

CREATE DATABASE incentivo DEFAULT CHARACTER SET = 'utf8mb4';

CREATE TABLE IF NOT EXISTS users (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150)        NOT NULL,
    email           VARCHAR(150)        NOT NULL,
    password_hash   VARCHAR(255)        NOT NULL,
    role            ENUM('admin', 'seller') NOT NULL DEFAULT 'seller',
    created_at      DATETIME            NOT NULL DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS products (
    id                  INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name                VARCHAR(150)    NOT NULL,
    sku                 VARCHAR(50)     NOT NULL,
    points_per_unit     INT UNSIGNED    NOT NULL,
    active              TINYINT(1)      NOT NULL DEFAULT 1,
    created_at          DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uq_products_sku (sku)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS campaigns (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name            VARCHAR(150)    NOT NULL,
    budget_total    INT UNSIGNED    NOT NULL,
    budget_used     INT UNSIGNED    NOT NULL DEFAULT 0,
    starts_at       DATETIME        NOT NULL,
    ends_at         DATETIME        NOT NULL,
    status          ENUM('active', 'closed') NOT NULL DEFAULT 'active',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT chk_campaigns_budget CHECK (budget_used <= budget_total)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS sales (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    external_id     VARCHAR(100)    NOT NULL,
    campaign_id     INT UNSIGNED    NOT NULL,
    seller_id       INT UNSIGNED    NOT NULL,
    product_id      INT UNSIGNED    NOT NULL,
    quantity        INT UNSIGNED    NOT NULL,
    unit_value      DECIMAL(10,2)   NOT NULL,
    status          ENUM('approved', 'canceled') NOT NULL DEFAULT 'approved',
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    UNIQUE KEY uq_sales_external_id (external_id),

    KEY idx_sales_campaign (campaign_id),
    KEY idx_sales_seller (seller_id),
    KEY idx_sales_product (product_id),

    CONSTRAINT fk_sales_campaign FOREIGN KEY (campaign_id) REFERENCES campaigns(id),
    CONSTRAINT fk_sales_seller   FOREIGN KEY (seller_id)   REFERENCES users(id),
    CONSTRAINT fk_sales_product  FOREIGN KEY (product_id)  REFERENCES products(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS wallet_entries (
    id              INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    seller_id       INT UNSIGNED    NOT NULL,
    campaign_id     INT UNSIGNED    NOT NULL,
    sale_id         INT UNSIGNED    NOT NULL,
    type            ENUM('credit', 'debit') NOT NULL,
    points          INT UNSIGNED    NOT NULL,
    description     VARCHAR(255)    NULL,
    created_at      DATETIME        NOT NULL DEFAULT CURRENT_TIMESTAMP,

    KEY idx_wallet_seller (seller_id),
    KEY idx_wallet_campaign (campaign_id),
    KEY idx_wallet_sale (sale_id),

    CONSTRAINT fk_wallet_seller   FOREIGN KEY (seller_id)   REFERENCES users(id),
    CONSTRAINT fk_wallet_campaign FOREIGN KEY (campaign_id) REFERENCES campaigns(id),
    CONSTRAINT fk_wallet_sale     FOREIGN KEY (sale_id)     REFERENCES sales(id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

SET FOREIGN_KEY_CHECKS = 1;