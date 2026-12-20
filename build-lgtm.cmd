@echo off

SET release_tag=latest
if not "%~1"=="" (
	SET release_tag=%1
)

echo Building the Grafana OTEL-LGTM image with release %release_tag%...

if defined CONTAINER_RUNTIME_OVERRIDE (
	if /I "%CONTAINER_RUNTIME_OVERRIDE%"=="podman" goto override_podman
	if /I "%CONTAINER_RUNTIME_OVERRIDE%"=="docker" goto override_docker
	if /I "%CONTAINER_RUNTIME_OVERRIDE%"=="wslc" goto override_wslc
	if /I "%CONTAINER_RUNTIME_OVERRIDE%"=="container" goto override_container
	echo Invalid runtime: %CONTAINER_RUNTIME_OVERRIDE% ^(must be docker, podman, or wslc^)
	exit /b 1
)

WHERE /Q podman
if not ERRORLEVEL 1 (
	goto use_podman
)

WHERE /Q docker
if not ERRORLEVEL 1 (
	goto use_docker
)

WHERE /Q wslc
if not ERRORLEVEL 1 (
	goto use_wslc
)

:no_executable_found
echo Please install Podman, Docker, or WSL containers (wslc)
goto:EOF

:override_podman
WHERE /Q podman
if not ERRORLEVEL 1 goto use_podman
goto override_missing

:override_docker
WHERE /Q docker
if not ERRORLEVEL 1 goto use_docker
goto override_missing

:override_wslc
WHERE /Q wslc
if not ERRORLEVEL 1 goto use_wslc
goto override_missing

:override_container
echo Invalid runtime: container. On Windows, use 'wslc' instead (container.exe is a wslc alias).
exit /b 1

:override_missing
echo Runtime '%CONTAINER_RUNTIME_OVERRIDE%' specified in CONTAINER_RUNTIME_OVERRIDE was not found on PATH.
exit /b 1

:use_podman
podman buildx build -f docker/Dockerfile docker --tag grafana/otel-lgtm:%release_tag% --build-arg LGTM_VERSION=%release_tag%
goto:EOF

:use_docker
docker buildx build -f docker/Dockerfile docker --tag grafana/otel-lgtm:%release_tag% --build-arg LGTM_VERSION=%release_tag%
goto:EOF

:use_wslc
wslc build -f docker/Dockerfile docker --tag grafana/otel-lgtm:%release_tag% --build-arg LGTM_VERSION=%release_tag%
goto:EOF
