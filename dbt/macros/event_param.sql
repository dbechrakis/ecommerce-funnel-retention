{# One value out of the repeated event_params field of a GA4 event. #}
{% macro event_param(key, type='int') -%}
(select value.{{ type }}_value from unnest(event_params) where key = '{{ key }}')
{%- endmacro %}
