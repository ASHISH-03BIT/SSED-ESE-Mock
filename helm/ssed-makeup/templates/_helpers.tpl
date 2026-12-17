{{- define "ssed-makeup.name" -}}
{{- .Chart.Name -}}
{{- end -}}
{{- define "ssed-makeup.labels" -}}
app.kubernetes.io/name: {{ include "ssed-makeup.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end -}}
