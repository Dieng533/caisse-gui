@echo off
echo 🧹 Nettoyage des fichiers inutiles...
echo.

REM Supprimer le fichier goup_backend s'il existe
if exist "goup_backend" (
    echo 📁 Suppression de goup_backend...
    del /f /q "goup_backend"
    if exist "goup_backend" (
        echo ❌ Impossible de supprimer goup_backend
    ) else (
        echo ✅ goup_backend supprimé avec succès
    )
) else (
    echo ✅ goup_backend n'existe pas
)

echo.
echo 🎯 Structure finale:
echo   - goup-backend/ (dossier principal utilisé par Render)
echo   - goup_app/ (application Flutter)
echo.
echo ✅ Nettoyage terminé !
pause
