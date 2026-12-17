-- Replace PROJECT.DATASET with the portfolio GA4 export dataset.
WITH views AS (
 SELECT user_pseudo_id,
   (SELECT value.int_value FROM UNNEST(event_params) WHERE key='ga_session_id' LIMIT 1) AS sid,
   (SELECT value.string_value FROM UNNEST(event_params) WHERE key='page_location' LIMIT 1) AS url,
   event_timestamp AS ts, PARSE_DATE('%Y%m%d',event_date) AS day
 FROM `PROJECT.DATASET.events_*`
 WHERE event_name='page_view' AND user_pseudo_id IS NOT NULL
 AND _TABLE_SUFFIX BETWEEN FORMAT_DATE('%Y%m%d', DATE_SUB(CURRENT_DATE(), INTERVAL 28 DAY))
 AND FORMAT_DATE('%Y%m%d', DATE_SUB(CURRENT_DATE(), INTERVAL 1 DAY))
), visits AS (
 SELECT user_pseudo_id,sid,MIN(day) AS day,
 MIN(IF(REGEXP_CONTAINS(url,r'/(strategic-marketing|social|campaign|listings/pipeline|listings/service|listings/store|presentation|dashboard)(\.html)?/?([?#]|$)'),ts,NULL)) AS first_project,
 MAX(IF(REGEXP_CONTAINS(url,r'/resume(\.html)?/?([?#]|$)'),ts,NULL)) AS last_resume
 FROM views WHERE sid IS NOT NULL GROUP BY user_pseudo_id,sid
)
SELECT day,COUNT(*) AS sessions,COUNTIF(first_project IS NOT NULL) AS projects,
 COUNTIF(last_resume>first_project) AS resume_after
FROM visits GROUP BY day ORDER BY day;
