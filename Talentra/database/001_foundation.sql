
-- =====================================================
-- TALENTRA: FOUNDATION TABLES
-- Database: PostgreSQL
-- =====================================================

BEGIN;

-- 1. Supported UI languages
CREATE TABLE language (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    language_code VARCHAR(10) NOT NULL,
    language_name VARCHAR(150) NOT NULL,

    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    is_default BOOLEAN NOT NULL DEFAULT FALSE,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT uq_language_language_code
        UNIQUE (language_code),

    CONSTRAINT chk_language_code_not_empty
        CHECK (LENGTH(TRIM(language_code)) > 0),

    CONSTRAINT chk_language_name_not_empty
        CHECK (LENGTH(TRIM(language_name)) > 0)
);

-- Only one active, non-deleted default language
CREATE UNIQUE INDEX uq_language_single_default
    ON language (is_default)
    WHERE is_default = TRUE AND deleted_at IS NULL;


-- 2. UI translations
CREATE TABLE ui_translation (
    id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    translation_key VARCHAR(150) NOT NULL,
    language_id BIGINT NOT NULL,
    translated_text VARCHAR(1000) NOT NULL,

    created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    created_by VARCHAR(150) NOT NULL,
    updated_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_by VARCHAR(150) NOT NULL,
    deleted_at TIMESTAMPTZ,

    CONSTRAINT fk_ui_translation_language
        FOREIGN KEY (language_id)
        REFERENCES language (id)
        ON UPDATE RESTRICT
        ON DELETE RESTRICT,

    CONSTRAINT uq_ui_translation_key_language_id
        UNIQUE (translation_key, language_id),

    CONSTRAINT chk_ui_translation_key_not_empty
        CHECK (LENGTH(TRIM(translation_key)) > 0)
);

CREATE INDEX idx_ui_translation_translation_key
    ON ui_translation (translation_key);

-- Initial default language: English
INSERT INTO language (
    language_code,
    language_name,
    is_active,
    is_default,
    created_by,
    updated_by
)
VALUES (
    'en',
    'English',
    TRUE,
    TRUE,
    'system:seed',
    'system:seed'
)
ON CONFLICT (language_code) DO NOTHING;

COMMIT;
