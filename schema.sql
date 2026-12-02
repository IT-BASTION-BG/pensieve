CREATE DATABASE IF NOT EXISTS ideas_hub
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE ideas_hub;

-- 1. Потребители и настройки на личния субдомейн (username.domain.bg)
CREATE TABLE users (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(32) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100) NULL,
    bio VARCHAR(500) NULL,
    avatar_path VARCHAR(255) NULL,
    banner_path VARCHAR(255) NULL,
    contact_discord VARCHAR(100) NULL,
    contact_telegram VARCHAR(100) NULL,
    contact_github VARCHAR(255) NULL,
    contact_email VARCHAR(255) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY uq_users_username (username),
    UNIQUE KEY uq_users_email (email)
) ENGINE=InnoDB;

-- 2. Основни категории
CREATE TABLE categories (
    id SMALLINT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(80) NOT NULL,
    slug VARCHAR(80) NOT NULL,
    sort_order TINYINT UNSIGNED NOT NULL DEFAULT 0,
    UNIQUE KEY uq_categories_slug (slug)
) ENGINE=InnoDB;

-- 3. Проекти / Идеи / Обяви
CREATE TABLE projects (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    user_id INT UNSIGNED NOT NULL,
    category_id SMALLINT UNSIGNED NOT NULL,
    title VARCHAR(160) NOT NULL,
    slug VARCHAR(180) NOT NULL,
    summary VARCHAR(300) NOT NULL,
    problem_statement TEXT NOT NULL,      -- Каква е идеята / проблемът
    current_progress TEXT NULL,           -- Какво вече е направено (код, схема, ТЗ)
    whats_missing TEXT NULL,              -- Какво липсва / какво се търси
    status ENUM('idea', 'prototype', 'mvp', 'ready') NOT NULL DEFAULT 'idea',
    deal_type ENUM('fixed_price', 'negotiable', 'partner_revshare', 'open_gift') NOT NULL DEFAULT 'negotiable',
    price DECIMAL(10, 2) NULL,
    currency CHAR(3) NOT NULL DEFAULT 'EUR',
    cover_image_path VARCHAR(255) NULL,
    demo_url VARCHAR(255) NULL,
    repo_url VARCHAR(255) NULL,
    is_published BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT fk_projects_user FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    CONSTRAINT fk_projects_category FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,
    UNIQUE KEY uq_user_project_slug (user_id, slug),
    INDEX idx_projects_published_created (is_published, created_at),
    INDEX idx_projects_category (category_id),
    INDEX idx_projects_status (status),
    INDEX idx_projects_deal_type (deal_type)
) ENGINE=InnoDB;

-- 4. Тагове (технологии, протоколи, хардуер)
CREATE TABLE tags (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    slug VARCHAR(50) NOT NULL,
    UNIQUE KEY uq_tags_slug (slug)
) ENGINE=InnoDB;

-- 5. Свързваща таблица проекти <-> тагове
CREATE TABLE project_tags (
    project_id INT UNSIGNED NOT NULL,
    tag_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (project_id, tag_id),
    CONSTRAINT fk_project_tags_project FOREIGN KEY (project_id) REFERENCES projects(id) ON DELETE CASCADE,
    CONSTRAINT fk_project_tags_tag FOREIGN KEY (tag_id) REFERENCES tags(id) ON DELETE CASCADE,
    INDEX idx_project_tags_tag (tag_id)
) ENGINE=InnoDB;

-- Начални категории за старт
INSERT INTO categories (name, slug, sort_order) VALUES
('Web & SaaS', 'web-saas', 1),
('Системни & CLI инструменти', 'system-cli', 2),
('IoT & Електроника', 'iot-hardware', 3),
('Бизнес планове & Case Studies', 'business-plans', 4),
('Автоматизация & Ботове', 'automation-bots', 5);
