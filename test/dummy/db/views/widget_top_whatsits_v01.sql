WITH top_whatsits AS (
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
    INNER JOIN top_whatsits USING (widget_id, position);
