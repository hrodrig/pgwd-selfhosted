{{/*
Expand the name of the chart.
*/}}
{{- define "pgwd.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "pgwd.fullname" -}}
{{- if .Values.fullnameOverride }}
{{- .Values.fullnameOverride | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- $name := default .Chart.Name .Values.nameOverride }}
{{- if contains $name .Release.Name }}
{{- .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s" .Release.Name $name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "pgwd.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "pgwd.labels" -}}
helm.sh/chart: {{ include "pgwd.chart" . }}
{{ include "pgwd.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "pgwd.selectorLabels" -}}
app.kubernetes.io/name: {{ include "pgwd.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Image
*/}}
{{- define "pgwd.image" -}}
{{- /* GHCR tags are v-prefixed (e.g. v1.0.0); keep image.tag and Chart appVersion in sync when bumping. */ -}}
{{- $tag := .Values.image.tag | default .Chart.AppVersion }}
{{- printf "%s:%s" .Values.image.repository $tag }}
{{- end }}

{{/*
HTTP health probe path (must match pgwd config: HTTPBasePath + HTTPHealthPath).
*/}}
{{- define "pgwd.healthPath" -}}
{{- if .Values.http.probePath }}
{{- .Values.http.probePath }}
{{- else }}
{{- $base := trimSuffix "/" .Values.http.basePath }}
{{- $h := trimPrefix "/" .Values.http.healthPath }}
{{- printf "%s/%s" $base $h }}
{{- end }}
{{- end }}

{{/*
Chart-managed Secret name for the /metrics Bearer token.
*/}}
{{- define "pgwd.metricsSecretName" -}}
{{- printf "%s-metrics" (include "pgwd.fullname" .) | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
True when http.listen is loopback (anonymous /metrics allowed by pgwd 1.3+).
*/}}
{{- define "pgwd.listenIsLoopback" -}}
{{- $listen := trim . | lower -}}
{{- $host := $listen -}}
{{- if hasPrefix "[" $listen -}}
{{- $host = trimPrefix "[" (index (splitList "]" $listen) 0) -}}
{{- else if contains ":" $listen -}}
{{- $parts := splitList ":" $listen -}}
{{- if eq (len $parts) 2 -}}
{{- $host = index $parts 0 -}}
{{- end -}}
{{- end -}}
{{- if or (eq $host "127.0.0.1") (eq $host "localhost") (eq $host "::1") -}}
true
{{- end -}}
{{- end }}

{{/*
True when env already supplies metrics token or basic auth (non-empty or secretKeyRef).
*/}}
{{- define "pgwd.envMetricsAuth" -}}
{{- $state := dict "ok" false -}}
{{- if hasKey .Values.env "PGWD_HTTP_METRICS_TOKEN" -}}
{{- $v := index .Values.env "PGWD_HTTP_METRICS_TOKEN" -}}
{{- if kindIs "map" $v -}}
{{- $_ := set $state "ok" true -}}
{{- else if ne (trim (toString $v)) "" -}}
{{- $_ := set $state "ok" true -}}
{{- end -}}
{{- end -}}
{{- if and (hasKey .Values.env "PGWD_HTTP_METRICS_BASIC_USER") (hasKey .Values.env "PGWD_HTTP_METRICS_BASIC_PASSWORD") -}}
{{- $u := index .Values.env "PGWD_HTTP_METRICS_BASIC_USER" -}}
{{- $p := index .Values.env "PGWD_HTTP_METRICS_BASIC_PASSWORD" -}}
{{- $uOk := or (kindIs "map" $u) (ne (trim (toString $u)) "") -}}
{{- $pOk := or (kindIs "map" $p) (ne (trim (toString $p)) "") -}}
{{- if and $uOk $pOk -}}
{{- $_ := set $state "ok" true -}}
{{- end -}}
{{- end -}}
{{- if $state.ok -}}
true
{{- end -}}
{{- end }}

{{/*
Create a chart Secret for PGWD_HTTP_METRICS_TOKEN in env mode when needed.
*/}}
{{- define "pgwd.createMetricsSecret" -}}
{{- $state := dict "create" false -}}
{{- if and .Values.http.enabled (not .Values.config.enabled) (not (include "pgwd.envMetricsAuth" .)) -}}
{{- if .Values.secrets.metricsToken -}}
{{- $_ := set $state "create" true -}}
{{- else if not (include "pgwd.listenIsLoopback" .Values.http.listen) -}}
{{- $_ := set $state "create" true -}}
{{- end -}}
{{- end -}}
{{- if $state.create -}}
true
{{- end -}}
{{- end }}

{{/*
Plain metrics token: operator value, existing Secret, or a generated token.
lookup is empty during helm template / helm lint.
*/}}
{{- define "pgwd.metricsTokenPlain" -}}
{{- if .Values.secrets.metricsToken -}}
{{- .Values.secrets.metricsToken -}}
{{- else -}}
{{- $existing := lookup "v1" "Secret" .Release.Namespace (include "pgwd.metricsSecretName" .) -}}
{{- if and $existing (kindIs "map" $existing.data) (hasKey $existing.data "token") -}}
{{- index $existing.data "token" | b64dec -}}
{{- else -}}
{{- randAlphaNum 32 -}}
{{- end -}}
{{- end -}}
{{- end }}
