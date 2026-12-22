{% for issue in issues -%}
{{ issue.details.file }}:{{ issue.details.line }}  {{ issue.details.message }}
{% endfor -%}
