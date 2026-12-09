{{/* vim: set filetype=mustache: */}}

{{/*
Expand the name of the chart.
*/}}
{{- define "desktop.chartName" -}}
{{- .Chart.Name | trunc 63 | trimSuffix "-" }}
{{- end }}

{{/*
Create a default fully qualified app name.
We truncate at 63 chars because some Kubernetes name fields are limited to this (by the DNS naming spec).
If release name contains chart name it will be used as a full name.
It uses the prefix from the values or, if not present, it generates a unique one on the fly
*/}}
{{- define "desktop.fullname" -}}
{{- $prefix := .Values.prefix | default (uuidv4) -}}
{{- if contains .Chart.Name .Release.Name }}
{{- printf "%s-%s" $prefix .Release.Name | trunc 63 | trimSuffix "-" }}
{{- else }}
{{- printf "%s-%s-%s" $prefix .Chart.Name .Release.Name | trunc 63 | trimSuffix "-" }}
{{- end }}
{{- end }}

{{/*
Create chart name and version as used by the chart label.
*/}}
{{- define "desktop.chart" -}}
{{- printf "%s-%s" .Chart.Name .Chart.Version | replace "+" "_" | trunc 63 | trimSuffix "-" }}
{{- end }}


{{/*
Common labels
*/}}
{{- define "desktop.labels" -}}
helm.sh/chart: {{ include "desktop.chart" . }}
{{ include "desktop.selectorLabels" . }}
{{- if .Chart.AppVersion }}
app.kubernetes.io/app-version: {{ .Chart.AppVersion | quote }}
{{- end }}
{{- if .Chart.Version }}
app.kubernetes.io/version: {{ .Chart.Version | quote }}
{{- end }}
app.kubernetes.io/managed-by: {{ .Release.Service }}
{{- end }}

{{/*
Selector labels
*/}}
{{- define "desktop.selectorLabels" -}}
app.kubernetes.io/name: {{ include "desktop.chartName" . }}
app.kubernetes.io/instance: {{ .Release.Name }}
{{- end }}

{{/*
Create the name of the service account to use
*/}}
{{- define "desktop.serviceAccountName" -}}
{{- if .Values.serviceAccount.create }}
{{- default (include "desktop.fullname" .) .Values.serviceAccount.name }}
{{- else }}
{{- default "default" .Values.serviceAccount.name }}
{{- end }}
{{- end }}


{{/*
Print the name for the Guacamole connection.
*/}}
{{- define "desktop.connectionName" -}}
DATE-TIME---{{ include "desktop.fullname" . -}}
{{- end }}

{{/* Print a random string (useful for generate passwords). */}}
{{- define "utils.randomString" -}}
{{- randAlphaNum 20 -}}
{{- end }}

{{/*
Print the name of the folder containing the executions.
*/}}
{{- define "desktop.executions.mountpath" -}}
/home/ds/executions
{{- end }}

{{/* Obtain the url of the platform's public image library. */}}
{{- define "platform.public-library-url" -}}
harbor.eucaim.cancerimage.eu/fedcomp
{{- end -}}

{{/* Obtain url of the platform's guacamole service, where the connection is created 
     (if requested by the annotation, i.e. included platform.annotations.desktop_connection). */}}
{{- define "platform.guacamole-url" -}}
https://fedcomp.eucaim.cancerimage.eu/guacamole/
{{- end -}}

{{/* Generate the "container-password" key for the release secret with:
      - the previous password if it's an upgrade
      - a random password if it's a new install
     The container-password key is only required if the template platform.annotations.desktop_connection is included.
     It is expected to be defined .secretname in the scope passed to this template. 
     The returned value will be encoded in base 64, so the secret must be defined with "data" property (and not "stringData"). */}}
{{- define "platform.container-password" -}}
{{- $previous := lookup "v1" "Secret" .Release.Namespace .secretname -}}
{{- if $previous }}
container-password: "{{ index $previous.data "container-password" }}"
{{- else }}
container-password: "{{ randAlphaNum 20 | b64enc }}"
{{- end }}
{{- end }}

{{- define "platform.annotations.tool_info" -}}
chaimeleon.eu/toolName: "{{ .Chart.Name }}"
chaimeleon.eu/toolVersion: "{{ .Chart.Version }}"
{{- end }}


{{- define "platform.annotations.desktop_connection" -}}
chaimeleon.eu/createGuacamoleConnection: "true"
{{- end }}


{{/* Generate annotations for a deployment with graphical desktop and access to datasets. */}}
{{- define "platform.annotations" -}}
{{ include "platform.annotations.tool_info" . }}
{{/* Enable the creation of a connection in Guacamole in order to access to the remote desktop: */}}
{{ include "platform.annotations.desktop_connection" . }}
{{- end }}
