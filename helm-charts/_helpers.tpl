{{/*
Expand the name of the chart.
*/}}
{{- define "iiq.name" -}}
{{- default .Chart.Name .Values.nameOverride | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
*/}}
{{- define "iiq.fullname" -}}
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
{{- define "iiq.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Common labels
*/}}
{{- define "iiq.labels" -}}
helm.sh/chart: {{ include "iiq.chart" . }}
{{ include "iiq.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/version: {{ .Chart.AppVersion | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels for IIQ
*/}}
{{- define "iiq.selectorLabels" -}}
app.kubernetes.io/name: {{ include "iiq.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: identityiq
{{- end }}

{{/*
Selector labels for MySQL
*/}}
{{- define "mysql.selectorLabels" -}}
app.kubernetes.io/name: {{ include "iiq.name" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
app.kubernetes.io/component: mysql
{{- end }}

{{/*
MySQL service name
*/}}
{{- define "mysql.serviceName" -}}
{{- printf "%s-mysql" (include "iiq.fullname" .) }}
{{- end }}

{{/*
IIQ service name
*/}}
{{- define "iiq.serviceName" -}}
{{- printf "%s-iiq" (include "iiq.fullname" .) }}
{{- end }}
