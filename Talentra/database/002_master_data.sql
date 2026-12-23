
-- =====================================================
-- TALENTRA: MASTER DATA MODULE
-- PostgreSQL 16
-- =====================================================

BEGIN;

-- -----------------------------------------------------
-- 1. COUNTRY
-- -----------------------------------------------------

CREATE TABLE country (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_code CHAR(2) NOT NULL,
    country_name VARCHAR(150) NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT uq_country_country_code UNIQUE (country_code),
    CONSTRAINT chk_country_name
        CHECK (LENGTH(TRIM(country_name)) > 0)
);


-- -----------------------------------------------------
-- 2. STATE
-- -----------------------------------------------------

CREATE TABLE state (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    country_id BIGINT NOT NULL,
    state_code VARCHAR(20),
    state_name VARCHAR(150) NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT fk_state_country
        FOREIGN KEY (country_id)
        REFERENCES country (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_state_country_name
        UNIQUE (country_id, state_name),

    CONSTRAINT chk_state_name
        CHECK (LENGTH(TRIM(state_name)) > 0)
);

CREATE INDEX idx_state_country_id
    ON state (country_id);


-- -----------------------------------------------------
-- 3. CITY
-- -----------------------------------------------------

CREATE TABLE city (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    state_id BIGINT NOT NULL,
    city_name VARCHAR(150) NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT fk_city_state
        FOREIGN KEY (state_id)
        REFERENCES state (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_city_state_name
        UNIQUE (state_id, city_name),

    CONSTRAINT chk_city_name
        CHECK (LENGTH(TRIM(city_name)) > 0)
);

CREATE INDEX idx_city_state_id
    ON city (state_id);


-- -----------------------------------------------------
-- 4. SKILL
-- -----------------------------------------------------

CREATE TABLE skill (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    skill_code VARCHAR(50) NOT NULL,
    skill_name VARCHAR(150) NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT uq_skill_skill_code UNIQUE (skill_code),

    CONSTRAINT chk_skill_name
        CHECK (LENGTH(TRIM(skill_name)) > 0)
);


-- -----------------------------------------------------
-- 5. SKILL TRANSLATION
-- -----------------------------------------------------

CREATE TABLE skill_translation (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    skill_id BIGINT NOT NULL,
    language_id BIGINT NOT NULL,
    translated_name VARCHAR(150) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT fk_skill_translation_skill
        FOREIGN KEY (skill_id)
        REFERENCES skill (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_skill_translation_language
        FOREIGN KEY (language_id)
        REFERENCES language (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_skill_translation_language
        UNIQUE (skill_id, language_id)
);


-- -----------------------------------------------------
-- 6. REFERENCE CATEGORY
-- -----------------------------------------------------

CREATE TABLE reference_category (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_code VARCHAR(50) NOT NULL,
    category_name VARCHAR(150) NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT uq_reference_category_code
        UNIQUE (category_code)
);


-- -----------------------------------------------------
-- 7. REFERENCE CODE
-- -----------------------------------------------------

CREATE TABLE reference_code (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reference_category_id BIGINT NOT NULL,
    reference_code VARCHAR(50) NOT NULL,
    sort_order INTEGER NOT NULL DEFAULT 0,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT fk_reference_code_category
        FOREIGN KEY (reference_category_id)
        REFERENCES reference_category (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_reference_code_category_code
        UNIQUE (reference_category_id, reference_code)
);

CREATE INDEX idx_reference_code_category_id
    ON reference_code (reference_category_id);


-- -----------------------------------------------------
-- 8. REFERENCE CODE TRANSLATION
-- -----------------------------------------------------

CREATE TABLE reference_code_translation (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    reference_code_id BIGINT NOT NULL,
    language_id BIGINT NOT NULL,
    display_name VARCHAR(150) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT fk_reference_translation_code
        FOREIGN KEY (reference_code_id)
        REFERENCES reference_code (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT fk_reference_translation_language
        FOREIGN KEY (language_id)
        REFERENCES language (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_reference_translation_language
        UNIQUE (reference_code_id, language_id)
);


-- -----------------------------------------------------
-- 9. INITIAL REFERENCE CATEGORIES
-- -----------------------------------------------------

INSERT INTO reference_category (
    category_code,
    category_name,
    created_by,
    updated_by
)
VALUES
    ('EMPLOYMENT_TYPE', 'Employment Type', 'system:seed', 'system:seed'),
    ('WORK_TYPE', 'Work Type', 'system:seed', 'system:seed'),
    ('INDUSTRY', 'Industry', 'system:seed', 'system:seed'),
    ('JOB_ROLE', 'Job Role', 'system:seed', 'system:seed'),
    ('QUALIFICATION', 'Qualification', 'system:seed', 'system:seed')
ON CONFLICT (category_code) DO NOTHING;

COMMIT;
