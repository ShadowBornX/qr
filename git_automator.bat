@echo off
setlocal enabledelayedexpansion

:: ==========================================
:: MANUAL / ASISTENTE DE GIT AUTOMATIZADO
:: ==========================================

echo ========================================
echo   ASISTENTE DE CONFIGURACION GIT
echo ========================================
echo.

:: 1. Solicitar URL del Repositorio
echo 1. Por favor, pega el LINK del repositorio de GitHub:
echo    (Ejemplo: https://github.com/usuario/mi-proyecto.git)
set /p REPO_URL=">> "

:: Limpiar espacios en blanco (basic trim)
for /f "tokens=* delims= " %%a in ("%REPO_URL%") do set REPO_URL=%%a

if "%REPO_URL%"=="" (
    echo [X] Error: No ingresaste ninguna URL.
    exit /b 1
)

echo.
echo 2. Para evitar errores de permisos, ingresa tu usuario de GitHub:
echo    (Ejemplo: eng-sys)
set /p GITHUB_USER=">> "

:: Limpiar la URL para insertar el usuario si es HTTPS
set CLEAN_URL=%REPO_URL:https://=%
set FINAL_URL=https://%GITHUB_USER%@%CLEAN_URL%

echo.
echo [OK] URL Configurada: %FINAL_URL%
echo.

:: 3. Inicializar repositorio si no existe
if not exist ".git" (
    echo [folder] Inicializando repositorio Git local...
    git init
    git branch -M main
) else (
    echo [folder] Repositorio Git local detectado.
)

:: 4. Configurar Remote
echo [link] Configurando origen remoto...
git remote | findstr "^origin$" >nul
if %errorlevel% equ 0 (
    git remote set-url origin "%FINAL_URL%"
) else (
    git remote add origin "%FINAL_URL%"
)

:: 5. Preparar Archivos
echo.
echo [package] Agregando archivos...
git add .

:: Mostrar estado
git status --short

:: 6. Commit
echo.
echo [memo] Ingresa un mensaje para el commit (Enter para usar 'Actualizacion automatica'):
set /p COMMIT_MSG=">> "

if "%COMMIT_MSG%"=="" set COMMIT_MSG=Actualizacion automatica

git commit -m "%COMMIT_MSG%"

:: 7. Push
echo.
echo [rocket] Subiendo cambios a GitHub (Push)...
git push -u origin main

if %errorlevel% equ 0 (
    echo.
    echo [check] !EXITO! El repositorio ha sido actualizado.
    
    :: Intentar abrir en navegador
    echo [world] Abriendo repositorio en el navegador...
    start "" "%REPO_URL%"
) else (
    echo.
    echo [X] Ocurrio un error al subir los cambios. Por favor revisa los mensajes anteriores.
)

echo.
echo Presiona Enter para salir...
pause >nul
