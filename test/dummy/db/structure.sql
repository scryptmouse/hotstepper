CREATE TABLE IF NOT EXISTS "schema_migrations" ("version" varchar NOT NULL PRIMARY KEY);
CREATE TABLE IF NOT EXISTS "ar_internal_metadata" ("key" varchar NOT NULL PRIMARY KEY, "value" varchar, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL);
CREATE TABLE IF NOT EXISTS "widgets" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "name" text NOT NULL, "content" text NOT NULL, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL);
CREATE TABLE IF NOT EXISTS "whatsits" ("id" integer PRIMARY KEY AUTOINCREMENT NOT NULL, "widget_id" integer NOT NULL, "label" text NOT NULL, "position" integer NOT NULL, "created_at" datetime(6) NOT NULL, "updated_at" datetime(6) NOT NULL, CONSTRAINT "fk_rails_a0774ad8f2"
FOREIGN KEY ("widget_id")
  REFERENCES "widgets" ("id")
);
CREATE INDEX "index_whatsits_on_widget_id" ON "whatsits" ("widget_id") /*application='Dummy'*/;
CREATE VIEW "widget_top_whatsits" AS WITH top_whatsits AS (
    SELECT
        widget_id,
        MIN(position) AS position
    FROM whatsits
    GROUP BY widget_id
)
SELECT
    whatsits.widget_id,
    whatsits.id AS whatsit_id
    FROM whatsits
    INNER JOIN top_whatsits USING (widget_id, position)
/* widget_top_whatsits(widget_id,whatsit_id) */;
CREATE VIEW "widget_tags" AS with tags(name) AS (VALUES ('foo'), ('bar'))
SELECT
    widgets.id AS widget_id,
    tags.name AS tag_name
    FROM widgets
    CROSS JOIN tags
/* widget_tags(widget_id,tag_name) */;
INSERT INTO "schema_migrations" (version) VALUES
('20260308054604'),
('20260308054451'),
('20260308053601'),
('20260308025400');

