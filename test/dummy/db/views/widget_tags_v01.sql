with tags(name) AS (VALUES ('foo'), ('bar'))
SELECT
    widgets.id AS widget_id,
    tags.name AS tag_name
    FROM widgets
    CROSS JOIN tags
;
